import '../models/practice_entry.dart';

/// Static seed data used to initialize local storage on first launch.
abstract final class MockData {
  /// Default academic group label shown when none has been customized locally yet.
  static const String defaultAcademicGroup = 'PZ-32 · Software Engineering';

  /// Initial practice entries seeded into [LocalEntriesRepository] when storage is empty.
  static final List<PracticeEntry> initialEntries = [
    PracticeEntry(
      id: 'entry-1',
      date: DateTime(2025, 5, 26),
      title: 'BLoC state management & local persistence',
      description:
          'Refactored application state to flutter_bloc and persisted practice logs, preferences, and theme mode in SharedPreferences.',
      hours: 4.5,
      skills: const ['Flutter', 'Dart', 'BLoC'],
      status: PracticeStatus.done,
    ),
    PracticeEntry(
      id: 'entry-2',
      date: DateTime(2025, 5, 24),
      title: 'REST API authentication',
      description:
          'Implemented Firebase Email/Password authentication, token refresh, and centralized AuthFailure error mapping.',
      hours: 3.5,
      skills: const ['Dart', 'REST API', 'Firebase', 'JWT'],
      status: PracticeStatus.done,
    ),
    PracticeEntry(
      id: 'entry-3',
      date: DateTime(2025, 5, 22),
      title: 'Database schema update',
      description:
          'Added normalized migrations and indexed queries for student practice entries and skill tags.',
      hours: 4.0,
      skills: const ['PostgreSQL', 'SQL'],
      status: PracticeStatus.done,
    ),
    PracticeEntry(
      id: 'entry-4',
      date: DateTime(2025, 5, 20),
      title: 'Unit & BLoC test coverage',
      description:
          'Expanded repository, validator, and BLoC state transition unit tests and documented edge cases.',
      hours: 3.0,
      skills: const ['Unit Testing', 'Dart', 'BLoC'],
      status: PracticeStatus.inProgress,
    ),
    PracticeEntry(
      id: 'entry-5',
      date: DateTime(2025, 5, 17),
      title: 'Sprint planning & backlog grooming',
      description:
          'Prepared engineering tasks, acceptance criteria, and effort estimates for the next internship sprint.',
      hours: 2.0,
      skills: const ['Agile'],
      status: PracticeStatus.done,
    ),
    PracticeEntry(
      id: 'entry-6',
      date: DateTime(2025, 5, 15),
      title: 'UI component design system',
      description:
          'Developed adaptive light/dark palette tokens, custom slivers, and reusable responsive layout widgets.',
      hours: 3.5,
      skills: const ['Flutter', 'Design System'],
      status: PracticeStatus.done,
    ),
    PracticeEntry(
      id: 'entry-7',
      date: DateTime(2025, 5, 12),
      title: 'Crash telemetry & analytics pipeline',
      description:
          'Integrated Sentry Web SDK and FirebaseAnalyticsObserver for diagnostics and route engagement tracking.',
      hours: 2.5,
      skills: const ['Firebase', 'Flutter'],
      status: PracticeStatus.inProgress,
    ),
  ];
}
