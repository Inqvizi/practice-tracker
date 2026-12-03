import '../../../core/data/mock_data.dart';
import '../../../core/models/practice_entry.dart';
import '../../../core/services/local_storage_service.dart';

/// Contract defining CRUD operations and real-time watching for student practice diary entries.
abstract interface class EntriesRepository {
  /// Returns all persisted practice entries.
  Future<List<PracticeEntry>> getEntries();

  /// Emits practice entries whenever underlying storage updates.
  Stream<List<PracticeEntry>> watchEntries();

  /// Adds a new [PracticeEntry] and returns the stored instance.
  Future<PracticeEntry> addEntry(PracticeEntry entry);

  /// Updates an existing [PracticeEntry] and returns the updated instance.
  Future<PracticeEntry> updateEntry(PracticeEntry entry);

  /// Deletes the entry with matching [id].
  Future<void> deleteEntry(String id);
}

/// Local [EntriesRepository] implementation backed by [LocalStorageService].
/// Seeds initial demo entries from [MockData.initialEntries] when storage is empty.
class LocalEntriesRepository implements EntriesRepository {
  final LocalStorageService _storage;

  LocalEntriesRepository(this._storage);

  @override
  Future<List<PracticeEntry>> getEntries() async {
    final stored = await _storage.loadEntries();
    if (stored != null) {
      return stored;
    }
    final seeded = List<PracticeEntry>.from(MockData.initialEntries);
    await _storage.saveEntries(seeded);
    return seeded;
  }

  @override
  Stream<List<PracticeEntry>> watchEntries() =>
      Stream<List<PracticeEntry>>.fromFuture(getEntries());

  @override
  Future<PracticeEntry> addEntry(PracticeEntry entry) async {
    final current = List<PracticeEntry>.from(await getEntries());
    final resolvedEntry = entry.id.isEmpty
        ? entry.copyWith(id: 'entry-${DateTime.now().millisecondsSinceEpoch}')
        : entry;
    current.insert(0, resolvedEntry);
    await _storage.saveEntries(current);
    return resolvedEntry;
  }

  @override
  Future<PracticeEntry> updateEntry(PracticeEntry entry) async {
    final current = List<PracticeEntry>.from(await getEntries());
    final index = current.indexWhere((e) => e.id == entry.id);
    if (index >= 0) {
      current[index] = entry;
    } else {
      current.insert(0, entry);
    }
    await _storage.saveEntries(current);
    return entry;
  }

  @override
  Future<void> deleteEntry(String id) async {
    final current = List<PracticeEntry>.from(await getEntries());
    current.removeWhere((e) => e.id == id);
    await _storage.saveEntries(current);
  }
}
