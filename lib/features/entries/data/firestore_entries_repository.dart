import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/models/practice_entry.dart';
import '../../../core/services/local_storage_service.dart';
import 'entries_repository.dart';

/// Cloud Firestore [EntriesRepository] syncing entries under `users/{uid}/entries`
/// with [LocalStorageService] fallback caching for offline resilience.
class FirestoreEntriesRepository implements EntriesRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final LocalStorageService localCache;

  FirestoreEntriesRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    required this.localCache,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>>? _entriesCollection() {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) return null;
    return _firestore.collection('users').doc(uid).collection('entries');
  }

  @override
  Future<List<PracticeEntry>> getEntries() async {
    final col = _entriesCollection();
    if (col == null) {
      return (await localCache.loadEntries()) ?? const [];
    }

    try {
      final snapshot = await col.orderBy('date', descending: true).get();
      final entries = snapshot.docs
          .map((doc) => PracticeEntry.fromFirestore(doc.data(), doc.id))
          .toList();
      await localCache.saveEntries(entries);
      return entries;
    } catch (_) {
      return (await localCache.loadEntries()) ?? const [];
    }
  }

  @override
  Stream<List<PracticeEntry>> watchEntries() {
    final col = _entriesCollection();
    if (col == null) {
      return Stream.value(const []);
    }
    return col
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => PracticeEntry.fromFirestore(doc.data(), doc.id))
              .toList(),
        );
  }

  @override
  Future<PracticeEntry> addEntry(PracticeEntry entry) async {
    final col = _entriesCollection();
    if (col == null) {
      throw StateError('Cannot add Firestore entry when user is signed out.');
    }

    final docRef = (entry.id.isEmpty || entry.id.startsWith('entry-'))
        ? col.doc()
        : col.doc(entry.id);
    final resolved = entry.copyWith(id: docRef.id);
    await docRef.set(resolved.toFirestore());

    final cached = List<PracticeEntry>.from(
      (await localCache.loadEntries()) ?? const [],
    );
    cached.removeWhere((e) => e.id == resolved.id);
    cached.insert(0, resolved);
    await localCache.saveEntries(cached);

    return resolved;
  }

  @override
  Future<PracticeEntry> updateEntry(PracticeEntry entry) async {
    final col = _entriesCollection();
    if (col == null) {
      throw StateError('Cannot update Firestore entry when user is signed out.');
    }

    await col.doc(entry.id).set(entry.toFirestore(), SetOptions(merge: true));

    final cached = List<PracticeEntry>.from(
      (await localCache.loadEntries()) ?? const [],
    );
    final idx = cached.indexWhere((e) => e.id == entry.id);
    if (idx >= 0) {
      cached[idx] = entry;
    } else {
      cached.insert(0, entry);
    }
    await localCache.saveEntries(cached);

    return entry;
  }

  @override
  Future<void> deleteEntry(String id) async {
    final col = _entriesCollection();
    if (col == null) {
      throw StateError('Cannot delete Firestore entry when user is signed out.');
    }

    await col.doc(id).delete();

    final cached = List<PracticeEntry>.from(
      (await localCache.loadEntries()) ?? const [],
    );
    cached.removeWhere((e) => e.id == id);
    await localCache.saveEntries(cached);
  }
}
