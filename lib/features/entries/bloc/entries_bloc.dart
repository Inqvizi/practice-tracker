import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/local_storage_service.dart';
import '../data/entries_repository.dart';
import 'entries_event.dart';
import 'entries_state.dart';

/// BLoC managing CRUD operations, filtering, sorting, and view layout state
/// for student practice diary entries.
class EntriesBloc extends Bloc<EntriesEvent, EntriesState> {
  final EntriesRepository _repository;
  final LocalStorageService _storage;

  EntriesBloc(this._repository, this._storage) : super(const EntriesState()) {
    on<EntriesLoadRequested>(_onLoadRequested);
    on<EntryAdded>(_onEntryAdded);
    on<EntryUpdated>(_onEntryUpdated);
    on<EntryDeleted>(_onEntryDeleted);
    on<EntriesSearchChanged>(_onSearchChanged);
    on<EntriesStatusFilterChanged>(_onStatusFilterChanged);
    on<EntriesSkillFilterChanged>(_onSkillFilterChanged);
    on<EntriesDateRangeChanged>(_onDateRangeChanged);
    on<EntriesSortOrderChanged>(_onSortOrderChanged);
    on<EntriesViewModeChanged>(_onViewModeChanged);
    on<EntriesFiltersCleared>(_onFiltersCleared);
    on<EntriesMessageCleared>(_onMessageCleared);
  }

  Future<void> _onLoadRequested(
    EntriesLoadRequested event,
    Emitter<EntriesState> emit,
  ) async {
    emit(state.copyWith(status: EntriesStatus.loading, clearMessages: true));
    try {
      final entries = await _repository.getEntries();
      final savedViewMode = await _storage.loadEntriesViewMode();
      final savedSortOrder = await _storage.loadEntriesSortOrder();

      emit(
        state.copyWith(
          status: EntriesStatus.loaded,
          entries: entries,
          viewMode: EntriesViewMode.fromName(savedViewMode),
          sortOrder: EntriesSortOrder.fromName(savedSortOrder),
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: EntriesStatus.failure,
          errorMessage: 'Failed to load practice entries.',
        ),
      );
    }
  }

  Future<void> _onEntryAdded(
    EntryAdded event,
    Emitter<EntriesState> emit,
  ) async {
    try {
      await _repository.addEntry(event.entry);
      final updated = await _repository.getEntries();
      emit(
        state.copyWith(
          status: EntriesStatus.loaded,
          entries: updated,
          actionMessage: 'Practice entry saved successfully.',
        ),
      );
    } catch (_) {
      emit(state.copyWith(errorMessage: 'Failed to save practice entry.'));
    }
  }

  Future<void> _onEntryUpdated(
    EntryUpdated event,
    Emitter<EntriesState> emit,
  ) async {
    try {
      await _repository.updateEntry(event.entry);
      final updated = await _repository.getEntries();
      emit(
        state.copyWith(
          status: EntriesStatus.loaded,
          entries: updated,
          actionMessage: 'Practice entry updated successfully.',
        ),
      );
    } catch (_) {
      emit(state.copyWith(errorMessage: 'Failed to update practice entry.'));
    }
  }

  Future<void> _onEntryDeleted(
    EntryDeleted event,
    Emitter<EntriesState> emit,
  ) async {
    final target = state.findById(event.id);
    try {
      await _repository.deleteEntry(event.id);
      final updated = await _repository.getEntries();
      emit(
        state.copyWith(
          status: EntriesStatus.loaded,
          entries: updated,
          actionMessage:
              target != null ? 'Deleted "${target.title}"' : 'Entry deleted.',
        ),
      );
    } catch (_) {
      emit(state.copyWith(errorMessage: 'Failed to delete practice entry.'));
    }
  }

  void _onSearchChanged(
    EntriesSearchChanged event,
    Emitter<EntriesState> emit,
  ) {
    emit(state.copyWith(searchQuery: event.query, clearMessages: true));
  }

  void _onStatusFilterChanged(
    EntriesStatusFilterChanged event,
    Emitter<EntriesState> emit,
  ) {
    emit(state.copyWith(statusFilter: event.status, clearMessages: true));
  }

  void _onSkillFilterChanged(
    EntriesSkillFilterChanged event,
    Emitter<EntriesState> emit,
  ) {
    emit(
      state.copyWith(
        selectedSkill: event.skill,
        clearSelectedSkill: event.skill == null,
        clearMessages: true,
      ),
    );
  }

  void _onDateRangeChanged(
    EntriesDateRangeChanged event,
    Emitter<EntriesState> emit,
  ) {
    emit(
      state.copyWith(
        dateRange: event.dateRange,
        clearDateRange: event.dateRange == null,
        clearMessages: true,
      ),
    );
  }

  Future<void> _onSortOrderChanged(
    EntriesSortOrderChanged event,
    Emitter<EntriesState> emit,
  ) async {
    emit(state.copyWith(sortOrder: event.sortOrder, clearMessages: true));
    await _storage.saveEntriesSortOrder(event.sortOrder.name);
  }

  Future<void> _onViewModeChanged(
    EntriesViewModeChanged event,
    Emitter<EntriesState> emit,
  ) async {
    emit(state.copyWith(viewMode: event.viewMode, clearMessages: true));
    await _storage.saveEntriesViewMode(event.viewMode.name);
  }

  void _onFiltersCleared(
    EntriesFiltersCleared event,
    Emitter<EntriesState> emit,
  ) {
    emit(
      state.copyWith(
        searchQuery: '',
        statusFilter: 'All',
        clearSelectedSkill: true,
        clearDateRange: true,
        clearMessages: true,
      ),
    );
  }

  void _onMessageCleared(
    EntriesMessageCleared event,
    Emitter<EntriesState> emit,
  ) {
    emit(state.copyWith(clearMessages: true));
  }
}
