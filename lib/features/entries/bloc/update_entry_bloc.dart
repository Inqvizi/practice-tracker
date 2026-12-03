import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/entries_repository.dart';
import 'update_entry_event.dart';
import 'update_entry_state.dart';

/// Dedicated BLoC handling updates to existing [PracticeEntry] records via [EntriesRepository].
class UpdateEntryBloc extends Bloc<UpdateEntryEvent, UpdateEntryState> {
  final EntriesRepository _repository;

  UpdateEntryBloc(this._repository) : super(const UpdateEntryInitial()) {
    on<UpdateEntrySubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    UpdateEntrySubmitted event,
    Emitter<UpdateEntryState> emit,
  ) async {
    emit(const UpdateEntrySubmitting());
    try {
      final updated = await _repository.updateEntry(event.entry);
      emit(UpdateEntrySuccess(updated));
    } catch (e) {
      emit(UpdateEntryFailure('Failed to update practice entry: $e'));
    }
  }
}
