import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../../../core/models/practice_entry.dart';

/// Loading status of [EntriesBloc].
enum EntriesStatus { initial, loading, loaded, failure }

/// Available sorting orders for the practice entries log.
enum EntriesSortOrder {
  dateDesc('Newest first'),
  dateAsc('Oldest first'),
  hoursDesc('Hours: High to low'),
  hoursAsc('Hours: Low to high');

  final String label;
  const EntriesSortOrder(this.label);

  static EntriesSortOrder fromName(String name) {
    for (final value in EntriesSortOrder.values) {
      if (value.name == name) return value;
    }
    return EntriesSortOrder.dateDesc;
  }
}

/// Supported display modes for practice entries.
enum EntriesViewMode {
  list('List'),
  grid('Grid');

  final String label;
  const EntriesViewMode(this.label);

  static EntriesViewMode fromName(String name) {
    for (final value in EntriesViewMode.values) {
      if (value.name == name) return value;
    }
    return EntriesViewMode.list;
  }
}

/// Immutable state holding practice entries, filter/sort criteria, and derived metrics.
class EntriesState extends Equatable {
  final EntriesStatus status;
  final List<PracticeEntry> entries;
  final String searchQuery;
  final String statusFilter;
  final String? selectedSkill;
  final DateTimeRange? dateRange;
  final EntriesSortOrder sortOrder;
  final EntriesViewMode viewMode;
  final String? actionMessage;
  final String? errorMessage;

  const EntriesState({
    this.status = EntriesStatus.initial,
    this.entries = const [],
    this.searchQuery = '',
    this.statusFilter = 'All',
    this.selectedSkill,
    this.dateRange,
    this.sortOrder = EntriesSortOrder.dateDesc,
    this.viewMode = EntriesViewMode.list,
    this.actionMessage,
    this.errorMessage,
  });

  /// Returns filtered and sorted practice entries according to active UI criteria.
  List<PracticeEntry> get filteredEntries {
    final query = searchQuery.trim().toLowerCase();

    final result = entries.where((entry) {
      final matchesQuery = query.isEmpty ||
          entry.title.toLowerCase().contains(query) ||
          entry.description.toLowerCase().contains(query) ||
          entry.skills.any((s) => s.toLowerCase().contains(query));

      final matchesStatus = statusFilter == 'All' ||
          (statusFilter == 'Done' && entry.status == PracticeStatus.done) ||
          (statusFilter == 'In progress' &&
              entry.status == PracticeStatus.inProgress);

      final matchesSkill =
          selectedSkill == null || entry.skills.contains(selectedSkill);

      var matchesDateRange = true;
      if (dateRange != null) {
        final d = DateTime(entry.date.year, entry.date.month, entry.date.day);
        final start = DateTime(
          dateRange!.start.year,
          dateRange!.start.month,
          dateRange!.start.day,
        );
        final end = DateTime(
          dateRange!.end.year,
          dateRange!.end.month,
          dateRange!.end.day,
        );
        matchesDateRange = !d.isBefore(start) && !d.isAfter(end);
      }

      return matchesQuery && matchesStatus && matchesSkill && matchesDateRange;
    }).toList();

    result.sort((a, b) {
      switch (sortOrder) {
        case EntriesSortOrder.dateDesc:
          return b.date.compareTo(a.date);
        case EntriesSortOrder.dateAsc:
          return a.date.compareTo(b.date);
        case EntriesSortOrder.hoursDesc:
          final cmp = b.hours.compareTo(a.hours);
          return cmp != 0 ? cmp : b.date.compareTo(a.date);
        case EntriesSortOrder.hoursAsc:
          final cmp = a.hours.compareTo(b.hours);
          return cmp != 0 ? cmp : b.date.compareTo(a.date);
      }
    });

    return result;
  }

  /// Top 5 most recent entries sorted newest first for the Dashboard overview.
  List<PracticeEntry> get recentEntries {
    final sorted = List<PracticeEntry>.from(entries)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(5).toList();
  }

  /// Sum of logged hours across all entries.
  double get totalHours =>
      entries.fold(0.0, (sum, entry) => sum + entry.hours);

  /// Sum of logged hours across currently filtered entries.
  double get filteredTotalHours =>
      filteredEntries.fold(0.0, (sum, entry) => sum + entry.hours);

  /// Count of entries marked as completed (`PracticeStatus.done`).
  int get completedCount =>
      entries.where((e) => e.status == PracticeStatus.done).length;

  /// Count of entries currently in progress.
  int get inProgressCount =>
      entries.where((e) => e.status == PracticeStatus.inProgress).length;

  /// Alphabetically sorted unique list of skill tags across all entries.
  List<String> get allSkills {
    final skills = <String>{};
    for (final entry in entries) {
      skills.addAll(entry.skills);
    }
    return skills.toList()..sort();
  }

  /// Whether any search, status, skill, or date range filter is active.
  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      statusFilter != 'All' ||
      selectedSkill != null ||
      dateRange != null;

  /// Finds a [PracticeEntry] by [id], returning `null` if not found.
  PracticeEntry? findById(String id) {
    for (final entry in entries) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  EntriesState copyWith({
    EntriesStatus? status,
    List<PracticeEntry>? entries,
    String? searchQuery,
    String? statusFilter,
    String? selectedSkill,
    bool clearSelectedSkill = false,
    DateTimeRange? dateRange,
    bool clearDateRange = false,
    EntriesSortOrder? sortOrder,
    EntriesViewMode? viewMode,
    String? actionMessage,
    String? errorMessage,
    bool clearMessages = false,
  }) {
    return EntriesState(
      status: status ?? this.status,
      entries: entries ?? this.entries,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: statusFilter ?? this.statusFilter,
      selectedSkill:
          clearSelectedSkill ? null : (selectedSkill ?? this.selectedSkill),
      dateRange: clearDateRange ? null : (dateRange ?? this.dateRange),
      sortOrder: sortOrder ?? this.sortOrder,
      viewMode: viewMode ?? this.viewMode,
      actionMessage:
          clearMessages ? null : (actionMessage ?? this.actionMessage),
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        entries,
        searchQuery,
        statusFilter,
        selectedSkill,
        dateRange,
        sortOrder,
        viewMode,
        actionMessage,
        errorMessage,
      ];
}
