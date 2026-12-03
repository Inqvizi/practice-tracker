import 'package:equatable/equatable.dart';
import '../../../core/models/practice_entry.dart';

/// Base event class for [UpdateEntryBloc].
abstract base class UpdateEntryEvent extends Equatable {
  const UpdateEntryEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched when the user submits edits to an existing practice entry.
final class UpdateEntrySubmitted extends UpdateEntryEvent {
  final PracticeEntry entry;

  const UpdateEntrySubmitted(this.entry);

  @override
  List<Object?> get props => [entry];
}
