import 'package:equatable/equatable.dart';
import '../../../core/models/practice_entry.dart';

/// Base state class for [CreateEntryBloc].
abstract base class CreateEntryState extends Equatable {
  const CreateEntryState();

  @override
  List<Object?> get props => [];
}

/// Initial idle state before submission.
final class CreateEntryInitial extends CreateEntryState {
  const CreateEntryInitial();
}

/// Asynchronous creation request in progress.
final class CreateEntrySubmitting extends CreateEntryState {
  const CreateEntrySubmitting();
}

/// Practice entry successfully created in remote/local repository.
final class CreateEntrySuccess extends CreateEntryState {
  final PracticeEntry entry;

  const CreateEntrySuccess(this.entry);

  @override
  List<Object?> get props => [entry];
}

/// Creation failed with a user-readable error [message].
final class CreateEntryFailure extends CreateEntryState {
  final String message;

  const CreateEntryFailure(this.message);

  @override
  List<Object?> get props => [message];
}
