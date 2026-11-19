import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../../../core/models/practice_entry.dart';
import 'entries_state.dart';

/// Base class for practice entry log events.
abstract base class EntriesEvent extends Equatable {
  const EntriesEvent();

  @override
  List<Object?> get props => [];
}

/// Loads all persisted practice entries and display preferences.
final class EntriesLoadRequested extends EntriesEvent {
  const EntriesLoadRequested();
}

/// Adds a new practice entry to persistent local storage.
final class EntryAdded extends EntriesEvent {
  final PracticeEntry entry;

  const EntryAdded(this.entry);

  @override
  List<Object?> get props => [entry];
}

/// Updates an existing practice entry in persistent local storage.
final class EntryUpdated extends EntriesEvent {
  final PracticeEntry entry;

  const EntryUpdated(this.entry);

  @override
  List<Object?> get props => [entry];
}

/// Deletes a practice entry by [id] from persistent local storage.
final class EntryDeleted extends EntriesEvent {
  final String id;

  const EntryDeleted(this.id);

  @override
  List<Object?> get props => [id];
}

/// Updates the search text query used for filtering entries.
final class EntriesSearchChanged extends EntriesEvent {
  final String query;

  const EntriesSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

/// Updates the status filter (`'All'`, `'Done'`, `'In progress'`).
final class EntriesStatusFilterChanged extends EntriesEvent {
  final String status;

  const EntriesStatusFilterChanged(this.status);

  @override
  List<Object?> get props => [status];
}

/// Updates the active skill tag filter (`null` clears the skill filter).
final class EntriesSkillFilterChanged extends EntriesEvent {
  final String? skill;

  const EntriesSkillFilterChanged(this.skill);

  @override
  List<Object?> get props => [skill];
}

/// Updates the active date range filter (`null` clears the date filter).
final class EntriesDateRangeChanged extends EntriesEvent {
  final DateTimeRange? dateRange;

  const EntriesDateRangeChanged(this.dateRange);

  @override
  List<Object?> get props => [dateRange];
}

/// Changes and persists the active sorting order.
final class EntriesSortOrderChanged extends EntriesEvent {
  final EntriesSortOrder sortOrder;

  const EntriesSortOrderChanged(this.sortOrder);

  @override
  List<Object?> get props => [sortOrder];
}

/// Changes and persists the layout mode (`list` or `grid`).
final class EntriesViewModeChanged extends EntriesEvent {
  final EntriesViewMode viewMode;

  const EntriesViewModeChanged(this.viewMode);

  @override
  List<Object?> get props => [viewMode];
}

/// Resets search query, status, skill, and date range filters.
final class EntriesFiltersCleared extends EntriesEvent {
  const EntriesFiltersCleared();
}

/// Clears transient action/error feedback messages after UI consumes them.
final class EntriesMessageCleared extends EntriesEvent {
  const EntriesMessageCleared();
}
