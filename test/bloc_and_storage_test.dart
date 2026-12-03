import 'dart:async';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:practice_tracker/core/data/mock_data.dart';
import 'package:practice_tracker/core/errors/auth_failure.dart';
import 'package:practice_tracker/core/models/practice_entry.dart';
import 'package:practice_tracker/core/services/analytics_service.dart';
import 'package:practice_tracker/core/services/local_storage_service.dart';
import 'package:practice_tracker/core/services/media_storage_repository.dart';
import 'package:practice_tracker/core/theme/theme_cubit.dart';
import 'package:practice_tracker/features/auth/bloc/auth_bloc.dart';
import 'package:practice_tracker/features/auth/bloc/auth_event.dart';
import 'package:practice_tracker/features/auth/bloc/auth_state.dart';
import 'package:practice_tracker/features/auth/bloc/login_bloc.dart';
import 'package:practice_tracker/features/auth/bloc/login_event.dart';
import 'package:practice_tracker/features/auth/bloc/login_state.dart';
import 'package:practice_tracker/features/auth/bloc/register_bloc.dart';
import 'package:practice_tracker/features/auth/bloc/register_event.dart';
import 'package:practice_tracker/features/auth/bloc/register_state.dart';
import 'package:practice_tracker/features/auth/data/auth_repository.dart';
import 'package:practice_tracker/features/auth/domain/auth_user.dart';
import 'package:practice_tracker/features/entries/bloc/create_entry_bloc.dart';
import 'package:practice_tracker/features/entries/bloc/create_entry_event.dart';
import 'package:practice_tracker/features/entries/bloc/create_entry_state.dart';
import 'package:practice_tracker/features/entries/bloc/entries_bloc.dart';
import 'package:practice_tracker/features/entries/bloc/entries_event.dart';
import 'package:practice_tracker/features/entries/bloc/entries_state.dart';
import 'package:practice_tracker/features/entries/bloc/update_entry_bloc.dart';
import 'package:practice_tracker/features/entries/bloc/update_entry_event.dart';
import 'package:practice_tracker/features/entries/bloc/update_entry_state.dart';
import 'package:practice_tracker/features/entries/data/entries_repository.dart';
import 'package:practice_tracker/features/profile/bloc/profile_bloc.dart';
import 'package:practice_tracker/features/profile/bloc/profile_event.dart';
import 'package:practice_tracker/features/profile/bloc/profile_state.dart';
import 'package:practice_tracker/features/profile/data/user_profile_repository.dart';
import 'package:practice_tracker/features/profile/domain/user_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// In-memory [AuthRepository] fake for deterministic BLoC and storage tests.
class FakeAuthRepository implements AuthRepository {
  AuthUser? _currentUser;
  final _controller = StreamController<AuthUser?>.broadcast();
  bool shouldFailLogin = false;
  bool shouldFailRegister = false;
  bool shouldFailPasswordChange = false;

  FakeAuthRepository({AuthUser? initialUser}) : _currentUser = initialUser;

  @override
  Stream<AuthUser?> get authStateChanges async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  @override
  AuthUser? get currentUser => _currentUser;

  void _emitUser(AuthUser? user) {
    _currentUser = user;
    _controller.add(user);
  }

  @override
  Future<AuthUser?> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    if (shouldFailRegister) {
      throw AuthFailure.fromFirebaseAuthException(
        FirebaseAuthException(code: 'email-already-in-use'),
      );
    }
    final user = AuthUser(
      uid: 'uid-new',
      email: email.trim(),
      displayName: '${firstName.trim()} ${lastName.trim()}'.trim(),
    );
    _emitUser(user);
    return user;
  }

  @override
  Future<AuthUser?> signIn({
    required String email,
    required String password,
  }) async {
    if (shouldFailLogin) {
      throw AuthFailure.fromFirebaseAuthException(
        FirebaseAuthException(code: 'invalid-credential'),
      );
    }
    final user = AuthUser(
      uid: 'uid-1',
      email: email.trim(),
      displayName: 'Oleksandr Firko',
    );
    _emitUser(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    _emitUser(null);
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {}

  @override
  Future<AuthUser?> updateDisplayName({
    required String firstName,
    required String lastName,
  }) async {
    final full = '${firstName.trim()} ${lastName.trim()}'.trim();
    final updated = (_currentUser ??
            const AuthUser(uid: 'uid-1', email: 'test@lpnu.ua'))
        .copyWith(displayName: full);
    _emitUser(updated);
    return updated;
  }

  @override
  Future<AuthUser?> updatePhotoUrl(String url) async {
    final updated = (_currentUser ??
            const AuthUser(uid: 'uid-1', email: 'test@lpnu.ua'))
        .copyWith(photoUrl: url);
    _emitUser(updated);
    return updated;
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (shouldFailPasswordChange) {
      throw const AuthFailure('Incorrect current password.');
    }
  }

  Future<void> dispose() => _controller.close();
}

/// In-memory [UserProfileRepository] fake for profile BLoC tests.
class FakeUserProfileRepository implements UserProfileRepository {
  final Map<String, UserProfile> store = {};

  @override
  Future<UserProfile?> getProfile(String uid) async => store[uid];

  @override
  Future<void> saveProfile(UserProfile profile) async {
    store[profile.uid] = profile;
  }

  @override
  Future<void> updateProfileFields(
    String uid,
    Map<String, dynamic> fields,
  ) async {
    final existing = store[uid] ??
        UserProfile(
          uid: uid,
          firstName: '',
          lastName: '',
          email: '',
        );
    store[uid] = existing.copyWith(
      academicGroup: fields['academicGroup'] as String? ?? existing.academicGroup,
      photoUrl: fields['photoUrl'] as String? ?? existing.photoUrl,
      notificationsEnabled:
          fields['notificationsEnabled'] as bool? ?? existing.notificationsEnabled,
    );
  }
}

/// In-memory [MediaStorageRepository] fake for deterministic avatar upload tests.
class FakeMediaStorageRepository implements MediaStorageRepository {
  bool unconfigured;
  bool shouldFail;

  FakeMediaStorageRepository({
    this.unconfigured = false,
    this.shouldFail = false,
  });

  @override
  Future<String> uploadAvatar({
    required String uid,
    required Uint8List bytes,
    String fileName = 'avatar.jpg',
  }) async {
    if (unconfigured) {
      throw const MediaStorageNotConfiguredException();
    }
    if (shouldFail) {
      throw const MediaStorageException('Simulated upload failure');
    }
    return getPublicAvatarUrl('$uid/$fileName');
  }

  @override
  String getPublicAvatarUrl(String objectPath) =>
      'https://example.supabase.co/storage/v1/object/public/avatars/$objectPath';
}

/// Failing [EntriesRepository] stub to test error states in Create/Update BLoCs.
class FailingEntriesRepository implements EntriesRepository {
  @override
  Future<List<PracticeEntry>> getEntries() async => throw Exception('offline');

  @override
  Stream<List<PracticeEntry>> watchEntries() => Stream.value(const []);

  @override
  Future<PracticeEntry> addEntry(PracticeEntry entry) async =>
      throw Exception('Firestore write blocked');

  @override
  Future<PracticeEntry> updateEntry(PracticeEntry entry) async =>
      throw Exception('Firestore update blocked');

  @override
  Future<void> deleteEntry(String id) async =>
      throw Exception('Firestore delete blocked');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LocalStorageService & LocalEntriesRepository', () {
    test('persists entries, theme mode, academic group, sort order, view mode, and notifications', () async {
      final storage = LocalStorageService();

      expect(await storage.loadEntries(), isNull);
      final testEntry = PracticeEntry(
        id: 'test-1',
        date: DateTime(2025, 5, 25),
        title: 'Test BLoC storage',
        description: 'Verify JSON serialization round-trip.',
        hours: 3.5,
        skills: const ['Dart', 'Flutter'],
        status: PracticeStatus.done,
      );

      await storage.saveEntries([testEntry]);
      final loadedEntries = await storage.loadEntries();
      expect(loadedEntries, isNotNull);
      expect(loadedEntries!.length, 1);
      expect(loadedEntries.first, equals(testEntry));

      await storage.saveThemeMode(ThemeMode.dark);
      expect(await storage.loadThemeMode(), ThemeMode.dark);

      await storage.saveAcademicGroup('uid-1', 'PZ-32 · SE');
      expect(await storage.loadAcademicGroup('uid-1'), 'PZ-32 · SE');

      await storage.saveEntriesViewMode('grid');
      expect(await storage.loadEntriesViewMode(), 'grid');

      await storage.saveEntriesSortOrder('hoursDesc');
      expect(await storage.loadEntriesSortOrder(), 'hoursDesc');

      await storage.saveNotificationsEnabled('uid-1', false);
      expect(await storage.loadNotificationsEnabled('uid-1'), isFalse);
    });

    test('LocalEntriesRepository seeds initial entries and supports CRUD', () async {
      final storage = LocalStorageService();
      final repo = LocalEntriesRepository(storage);

      final initial = await repo.getEntries();
      expect(initial.length, MockData.initialEntries.length);

      final added = PracticeEntry(
        id: 'new-99',
        date: DateTime(2025, 5, 28),
        title: 'Repository CRUD test',
        description: 'Testing create/update/delete persistence.',
        hours: 2.0,
        skills: const ['Dart'],
        status: PracticeStatus.inProgress,
      );
      await repo.addEntry(added);
      var all = await repo.getEntries();
      expect(all.any((e) => e.id == 'new-99'), isTrue);

      final updated = added.copyWith(status: PracticeStatus.done, hours: 4.0);
      await repo.updateEntry(updated);
      all = await repo.getEntries();
      expect(all.firstWhere((e) => e.id == 'new-99').status, PracticeStatus.done);
      expect(all.firstWhere((e) => e.id == 'new-99').hours, 4.0);

      await repo.deleteEntry('new-99');
      all = await repo.getEntries();
      expect(all.any((e) => e.id == 'new-99'), isFalse);
    });
  });

  group('ThemeCubit', () {
    test('loads saved theme and persists toggle transitions', () async {
      final storage = LocalStorageService();
      await storage.saveThemeMode(ThemeMode.dark);

      final cubit = ThemeCubit(storage);
      await cubit.loadTheme();
      expect(cubit.state, ThemeMode.dark);

      await cubit.toggleTheme();
      expect(cubit.state, ThemeMode.light);
      expect(await storage.loadThemeMode(), ThemeMode.light);

      await cubit.close();
    });
  });

  group('AuthBloc, LoginBloc, & RegisterBloc', () {
    test('AuthBloc reacts to user sign-in and sign-out stream updates', () async {
      final authRepo = FakeAuthRepository();
      final authBloc = AuthBloc(authRepo);

      authBloc.add(const AuthSubscriptionRequested());
      await expectLater(
        authBloc.stream,
        emitsInOrder([const AuthUnauthenticated()]),
      );

      await authRepo.signIn(email: 'student@lpnu.ua', password: 'password123');
      await expectLater(
        authBloc.stream,
        emits(isA<AuthAuthenticated>()),
      );
      expect((authBloc.state as AuthAuthenticated).user.email, 'student@lpnu.ua');

      authBloc.add(const AuthSignOutRequested());
      await expectLater(
        authBloc.stream,
        emits(const AuthUnauthenticated()),
      );

      await authBloc.close();
      await authRepo.dispose();
    });

    test('LoginBloc emits loading -> success or failure and password reset', () async {
      final authRepo = FakeAuthRepository();
      final loginBloc = LoginBloc(authRepo, const NoopAnalyticsService());

      loginBloc.add(const LoginSubmitted(
        email: 'student@lpnu.ua',
        password: 'password123',
      ));
      await expectLater(
        loginBloc.stream,
        emitsInOrder([const LoginLoading(), const LoginSuccess()]),
      );

      authRepo.shouldFailLogin = true;
      loginBloc.add(const LoginSubmitted(
        email: 'student@lpnu.ua',
        password: 'wrong',
      ));
      await expectLater(
        loginBloc.stream,
        emitsInOrder([const LoginLoading(), isA<LoginFailure>()]),
      );

      loginBloc.add(const PasswordResetSubmitted(email: 'student@lpnu.ua'));
      await expectLater(
        loginBloc.stream,
        emitsInOrder([const LoginLoading(), const PasswordResetSuccess()]),
      );

      await loginBloc.close();
      await authRepo.dispose();
    });

    test('RegisterBloc handles successful and failing account creation', () async {
      final authRepo = FakeAuthRepository();
      final registerBloc = RegisterBloc(authRepo, const NoopAnalyticsService());

      registerBloc.add(const RegisterSubmitted(
        firstName: 'Oleksandr',
        lastName: 'Firko',
        email: 'oleksandr@lpnu.ua',
        password: 'Password123!',
      ));
      await expectLater(
        registerBloc.stream,
        emitsInOrder([const RegisterLoading(), const RegisterSuccess()]),
      );

      authRepo.shouldFailRegister = true;
      registerBloc.add(const RegisterSubmitted(
        firstName: 'Oleksandr',
        lastName: 'Firko',
        email: 'oleksandr@lpnu.ua',
        password: 'Password123!',
      ));
      await expectLater(
        registerBloc.stream,
        emitsInOrder([const RegisterLoading(), isA<RegisterFailure>()]),
      );

      await registerBloc.close();
      await authRepo.dispose();
    });
  });

  group('ProfileBloc', () {
    test('loads user preferences, syncs details/notifications, and uploads avatar to cloud storage', () async {
      const user = AuthUser(
        uid: 'uid-42',
        email: 'oleksandr.firko@lpnu.ua',
        displayName: 'Oleksandr Firko',
      );
      final authRepo = FakeAuthRepository(initialUser: user);
      final profileRepo = FakeUserProfileRepository();
      final mediaRepo = FakeMediaStorageRepository();
      final storage = LocalStorageService();
      final bloc = ProfileBloc(
        authRepo,
        profileRepo,
        mediaRepo,
        storage,
        const NoopAnalyticsService(),
      );

      bloc.add(const ProfileLoadRequested());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.status, ProfileStatus.ready);
      expect(bloc.state.user?.uid, 'uid-42');

      bloc.add(const ProfileDetailsUpdated(
        firstName: 'Taras',
        lastName: 'Shevchenko',
        academicGroup: 'PZ-32 · CS',
      ));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.user?.effectiveDisplayName, 'Taras Shevchenko');
      expect(bloc.state.academicGroup, 'PZ-32 · CS');
      expect(await storage.loadAcademicGroup('uid-42'), 'PZ-32 · CS');
      expect(profileRepo.store['uid-42']?.firstName, 'Taras');
      expect(profileRepo.store['uid-42']?.academicGroup, 'PZ-32 · CS');

      bloc.add(ProfileLocalPhotoUploaded(
        Uint8List.fromList([1, 2, 3, 4]),
        fileName: 'avatar.png',
      ));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(
        bloc.state.user?.photoUrl,
        'https://example.supabase.co/storage/v1/object/public/avatars/uid-42/avatar.png',
      );
      expect(
        profileRepo.store['uid-42']?.photoUrl,
        'https://example.supabase.co/storage/v1/object/public/avatars/uid-42/avatar.png',
      );

      bloc.add(const ProfileNotificationsToggled(false));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.notificationsEnabled, isFalse);
      expect(await storage.loadNotificationsEnabled('uid-42'), isFalse);
      expect(profileRepo.store['uid-42']?.notificationsEnabled, isFalse);

      bloc.add(const ProfilePasswordChanged(
        currentPassword: 'oldPassword1!',
        newPassword: 'newPassword2!',
      ));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.passwordChangedCount, 1);
      expect(bloc.state.successMessage, isNotNull);

      await bloc.close();
      await authRepo.dispose();
    });

    test('falls back to local storage when cloud media storage is unconfigured', () async {
      const user = AuthUser(
        uid: 'uid-99',
        email: 'student@lpnu.ua',
        displayName: 'Test Student',
      );
      final authRepo = FakeAuthRepository(initialUser: user);
      final profileRepo = FakeUserProfileRepository();
      final mediaRepo = FakeMediaStorageRepository(unconfigured: true);
      final storage = LocalStorageService();
      final bloc = ProfileBloc(
        authRepo,
        profileRepo,
        mediaRepo,
        storage,
        const NoopAnalyticsService(),
      );

      bloc.add(ProfileLocalPhotoUploaded(
        Uint8List.fromList([10, 20, 30]),
        fileName: 'photo.jpg',
      ));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.localImageBytes, isNotNull);
      expect(bloc.state.successMessage, contains('locally'));

      await bloc.close();
      await authRepo.dispose();
    });
  });

  group('EntriesBloc', () {
    test('loads, filters, sorts, switches view mode, and performs CRUD', () async {
      final storage = LocalStorageService();
      final repo = LocalEntriesRepository(storage);
      final bloc = EntriesBloc(repo, storage);

      bloc.add(const EntriesLoadRequested());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.status, EntriesStatus.loaded);
      expect(bloc.state.entries.length, MockData.initialEntries.length);

      // Search filter
      bloc.add(const EntriesSearchChanged('PostgreSQL'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.filteredEntries.length, 1);
      expect(bloc.state.filteredEntries.first.title, 'Database schema update');

      // Clear filters & apply skill + status filters
      bloc.add(const EntriesFiltersCleared());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.filteredEntries.length, MockData.initialEntries.length);

      bloc.add(const EntriesStatusFilterChanged('In progress'));
      bloc.add(const EntriesSkillFilterChanged('Firebase'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.filteredEntries.length, 1);
      expect(bloc.state.filteredEntries.first.id, 'entry-7');

      // Date range filter
      bloc.add(const EntriesFiltersCleared());
      bloc.add(EntriesDateRangeChanged(DateTimeRange(
        start: DateTime(2025, 5, 22),
        end: DateTime(2025, 5, 26),
      )));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.filteredEntries.length, 3);

      // Sort by hours ascending
      bloc.add(const EntriesFiltersCleared());
      bloc.add(const EntriesSortOrderChanged(EntriesSortOrder.hoursAsc));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      final sortedAsc = bloc.state.filteredEntries;
      expect(sortedAsc.first.hours <= sortedAsc.last.hours, isTrue);
      expect(await storage.loadEntriesSortOrder(), 'hoursAsc');

      // Switch view mode to grid & persist
      bloc.add(const EntriesViewModeChanged(EntriesViewMode.grid));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.viewMode, EntriesViewMode.grid);
      expect(await storage.loadEntriesViewMode(), 'grid');

      // CRUD via BLoC
      final custom = PracticeEntry(
        id: 'entry-bloc-1',
        date: DateTime(2025, 5, 29),
        title: 'Custom BLoC item',
        description: 'Added through EntriesBloc.',
        hours: 5.0,
        skills: const ['Flutter', 'BLoC'],
        status: PracticeStatus.done,
      );
      bloc.add(EntryAdded(custom));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.findById('entry-bloc-1'), isNotNull);

      bloc.add(EntryUpdated(custom.copyWith(title: 'Updated BLoC item')));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.findById('entry-bloc-1')?.title, 'Updated BLoC item');

      bloc.add(const EntryDeleted('entry-bloc-1'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.findById('entry-bloc-1'), isNull);

      await bloc.close();
    });
  });

  group('CreateEntryBloc & UpdateEntryBloc', () {
    test('CreateEntryBloc emits submitting -> success and failure on repository error', () async {
      final storage = LocalStorageService();
      final repo = LocalEntriesRepository(storage);
      final createBloc = CreateEntryBloc(repo);

      final entry = PracticeEntry(
        id: 'created-1',
        date: DateTime(2025, 6, 1),
        title: 'Firestore CRUD Integration',
        description: 'Implemented cloud entries repository.',
        hours: 4.5,
        skills: const ['Flutter', 'Firestore'],
        status: PracticeStatus.done,
      );

      createBloc.add(CreateEntrySubmitted(entry));
      await expectLater(
        createBloc.stream,
        emitsInOrder([
          const CreateEntrySubmitting(),
          CreateEntrySuccess(entry),
        ]),
      );
      await createBloc.close();

      final failingBloc = CreateEntryBloc(FailingEntriesRepository());
      failingBloc.add(CreateEntrySubmitted(entry));
      await expectLater(
        failingBloc.stream,
        emitsInOrder([
          const CreateEntrySubmitting(),
          isA<CreateEntryFailure>(),
        ]),
      );
      await failingBloc.close();
    });

    test('UpdateEntryBloc emits submitting -> success and failure on repository error', () async {
      final storage = LocalStorageService();
      final repo = LocalEntriesRepository(storage);
      final updateBloc = UpdateEntryBloc(repo);

      final updated = PracticeEntry(
        id: 'entry-1',
        date: DateTime(2025, 6, 2),
        title: 'Updated Cloud Entry',
        description: 'Updated description in Firestore.',
        hours: 6.0,
        skills: const ['Dart', 'BLoC'],
        status: PracticeStatus.done,
      );

      updateBloc.add(UpdateEntrySubmitted(updated));
      await expectLater(
        updateBloc.stream,
        emitsInOrder([
          const UpdateEntrySubmitting(),
          UpdateEntrySuccess(updated),
        ]),
      );
      await updateBloc.close();

      final failingBloc = UpdateEntryBloc(FailingEntriesRepository());
      failingBloc.add(UpdateEntrySubmitted(updated));
      await expectLater(
        failingBloc.stream,
        emitsInOrder([
          const UpdateEntrySubmitting(),
          isA<UpdateEntryFailure>(),
        ]),
      );
      await failingBloc.close();
    });
  });

  group('Firestore model serialization', () {
    test('PracticeEntry round-trips Firestore map with Timestamp', () {
      final entry = PracticeEntry(
        id: 'doc-123',
        date: DateTime(2025, 5, 20, 14, 30),
        title: 'Firestore Serialization',
        description: 'Testing Timestamp conversion.',
        hours: 3.0,
        skills: const ['Firebase', 'Dart'],
        status: PracticeStatus.inProgress,
      );

      final payload = entry.toFirestore();
      expect(payload['date'], isA<Timestamp>());
      expect(payload['title'], 'Firestore Serialization');

      final restored = PracticeEntry.fromFirestore(payload, 'doc-123');
      expect(restored, equals(entry));
    });

    test('UserProfile round-trips Firestore map', () {
      const profile = UserProfile(
        uid: 'user-77',
        firstName: 'Oleksandr',
        lastName: 'Firko',
        email: 'oleksandr@lpnu.ua',
        academicGroup: 'PZ-32 · Software Engineering',
        photoUrl: 'https://example.com/avatar.png',
        notificationsEnabled: false,
      );

      final payload = profile.toFirestore();
      final restored = UserProfile.fromFirestore(payload, 'user-77');
      expect(restored, equals(profile));
    });
  });
}
