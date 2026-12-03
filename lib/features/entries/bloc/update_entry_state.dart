import 'package:equatable/equatable.dart';
import '../../../core/models/practice_entry.dart';

/// Base state class for [UpdateEntryBloc].
abstract base class UpdateEntryState extends Equatable {
  const UpdateEntryState();

  @override
  List<Object?> get props => [];
}

/// Initial idle state before update submission.
final class UpdateEntryInitial extends UpdateEntryState {
  const UpdateEntryInitial();
}

/// Asynchronous update request in progress.
final class UpdateEntrySubmitting extends UpdateEntryState {
  const UpdateEntrySubmitting();
}

/// Practice entry successfully updated in remote/local repository.
final class UpdateEntrySuccess extends UpdateEntryState {
  final PracticeEntry entry;

  const UpdateEntrySuccess(this.entry);

  @override
  List<Object?> get props => [entry];
}

/// Update failed with a user-readable error [message].
final class UpdateEntryFailure extends UpdateEntryState {
  final String message;

  const UpdateEntryFailure(this.message);

  @override
  List<Object?> get props => [message];
}
