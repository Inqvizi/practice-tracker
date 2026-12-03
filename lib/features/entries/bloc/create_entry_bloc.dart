import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/entries_repository.dart';
import 'create_entry_event.dart';
import 'create_entry_state.dart';

/// Dedicated BLoC handling creation of new [PracticeEntry] records via [EntriesRepository].
class CreateEntryBloc extends Bloc<CreateEntryEvent, CreateEntryState> {
  final EntriesRepository _repository;

  CreateEntryBloc(this._repository) : super(const CreateEntryInitial()) {
    on<CreateEntrySubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    CreateEntrySubmitted event,
    Emitter<CreateEntryState> emit,
  ) async {
    emit(const CreateEntrySubmitting());
    try {
      final created = await _repository.addEntry(event.entry);
      emit(CreateEntrySuccess(created));
    } catch (e) {
      emit(CreateEntryFailure('Failed to create practice entry: $e'));
    }
  }
}
