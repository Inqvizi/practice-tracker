import 'package:equatable/equatable.dart';
import '../../../core/models/practice_entry.dart';

/// Base event class for [CreateEntryBloc].
abstract base class CreateEntryEvent extends Equatable {
  const CreateEntryEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched when the user submits the new practice entry form.
final class CreateEntrySubmitted extends CreateEntryEvent {
  final PracticeEntry entry;

  const CreateEntrySubmitted(this.entry);

  @override
  List<Object?> get props => [entry];
}
