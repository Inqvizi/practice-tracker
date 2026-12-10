import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:practice_tracker/app.dart';
import 'package:practice_tracker/core/config/app_config.dart';
import 'package:practice_tracker/core/services/analytics_service.dart';
import 'package:practice_tracker/core/services/local_storage_service.dart';
import 'package:practice_tracker/core/theme/app_theme.dart';
import 'package:practice_tracker/core/theme/theme_cubit.dart';
import 'package:practice_tracker/core/widgets/environment_badge.dart';
import 'package:practice_tracker/core/widgets/top_bar.dart';
import 'package:practice_tracker/features/auth/bloc/auth_bloc.dart';
import 'package:practice_tracker/features/auth/bloc/auth_event.dart';
import 'package:practice_tracker/features/auth/domain/auth_user.dart';
import 'package:practice_tracker/features/entries/data/entries_repository.dart';
import 'package:practice_tracker/features/profile/bloc/profile_bloc.dart';
import 'package:practice_tracker/features/profile/bloc/profile_event.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'bloc_and_storage_test.dart'
    show
        FakeAuthRepository,
        FakeMediaStorageRepository,
        FakeUserProfileRepository;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppConfig.reset();
  });

  tearDown(AppConfig.reset);

  group('AppEnvironment.parse', () {
    test('parses dev and prod aliases case-insensitively with trimming', () {
      expect(AppEnvironment.parse('dev'), AppEnvironment.dev);
      expect(AppEnvironment.parse('  DEV  '), AppEnvironment.dev);
      expect(AppEnvironment.parse('development'), AppEnvironment.dev);
      expect(AppEnvironment.parse('Development'), AppEnvironment.dev);

      expect(AppEnvironment.parse('prod'), AppEnvironment.prod);
      expect(AppEnvironment.parse('  PROD '), AppEnvironment.prod);
      expect(AppEnvironment.parse('production'), AppEnvironment.prod);
      expect(AppEnvironment.parse('Production'), AppEnvironment.prod);
    });

    test('falls back to provided default for null, empty, or unknown input', () {
      expect(AppEnvironment.parse(null), AppEnvironment.prod);
      expect(AppEnvironment.parse(''), AppEnvironment.prod);
      expect(AppEnvironment.parse('staging'), AppEnvironment.prod);
      expect(
        AppEnvironment.parse('unknown', fallback: AppEnvironment.dev),
        AppEnvironment.dev,
      );
      expect(
        AppEnvironment.parse(null, fallback: AppEnvironment.dev),
        AppEnvironment.dev,
      );
    });

    test('exposes canonical nameValue, badgeLabel, and boolean flags', () {
      expect(AppEnvironment.dev.nameValue, 'development');
      expect(AppEnvironment.dev.badgeLabel, 'DEV');
      expect(AppEnvironment.dev.isDev, isTrue);
      expect(AppEnvironment.dev.isProd, isFalse);

      expect(AppEnvironment.prod.nameValue, 'production');
      expect(AppEnvironment.prod.badgeLabel, 'PROD');
      expect(AppEnvironment.prod.isDev, isFalse);
      expect(AppEnvironment.prod.isProd, isTrue);
    });
  });

  group('AppConfig factories & registry', () {
    test('AppConfig.dev() and AppConfig.prod() expose distinct defaults', () {
      final dev = AppConfig.dev();
      final prod = AppConfig.prod();

      expect(dev.environment, AppEnvironment.dev);
      expect(dev.isDev, isTrue);
      expect(dev.isProd, isFalse);
      expect(dev.envName, 'development');
      expect(dev.badgeLabel, 'DEV');
      expect(dev.appTitle, 'Practice Tracker [DEV]');
      expect(dev.showEnvBanner, isTrue);
      expect(dev.enableLogging, isTrue);
      expect(dev.sentryEnvironment, 'dev');

      expect(prod.environment, AppEnvironment.prod);
      expect(prod.isDev, isFalse);
      expect(prod.isProd, isTrue);
      expect(prod.envName, 'production');
      expect(prod.badgeLabel, 'PROD');
      expect(prod.appTitle, 'Practice Tracker');
      expect(prod.showEnvBanner, isFalse);
      expect(prod.enableLogging, isFalse);
      expect(prod.sentryEnvironment, 'prod');

      expect(dev, isNot(equals(prod)));
    });

    test('AppConfig.fromValues applies overrides and trims empty strings', () {
      final resolvedDev = AppConfig.fromValues(
        appEnv: 'dev',
        appTitle: '   ',
        sentryEnvironment: '',
      );
      expect(resolvedDev, equals(AppConfig.dev()));

      final custom = AppConfig.fromValues(
        appEnv: 'production',
        appTitle: '  Practice Tracker Custom  ',
        showEnvBanner: true,
        enableLogging: true,
        sentryEnvironment: '  prod-canary  ',
      );
      expect(custom.environment, AppEnvironment.prod);
      expect(custom.appTitle, 'Practice Tracker Custom');
      expect(custom.showEnvBanner, isTrue);
      expect(custom.enableLogging, isTrue);
      expect(custom.sentryEnvironment, 'prod-canary');

      final fallbackDev = AppConfig.fromValues(
        fallbackEnvironment: AppEnvironment.dev,
      );
      expect(fallbackDev, equals(AppConfig.dev()));
    });

    test('AppConfig.fromJson parses booleans and string booleans safely', () {
      final fromBools = AppConfig.fromJson(const {
        'APP_ENV': 'development',
        'APP_TITLE': 'Practice Tracker [DEV]',
        'SHOW_ENV_BANNER': true,
        'ENABLE_LOGGING': true,
        'SENTRY_ENVIRONMENT': 'dev',
      });
      expect(fromBools, equals(AppConfig.dev()));

      final fromStrings = AppConfig.fromJson(const {
        'APP_ENV': 'prod',
        'APP_TITLE': 'Practice Tracker',
        'SHOW_ENV_BANNER': 'FALSE',
        'ENABLE_LOGGING': 'true',
        'SENTRY_ENVIRONMENT': 'prod',
      });
      expect(fromStrings.environment, AppEnvironment.prod);
      expect(fromStrings.showEnvBanner, isFalse);
      expect(fromStrings.enableLogging, isTrue);
      expect(fromStrings.sentryEnvironment, 'prod');
    });

    test('AppConfig.initialize and AppConfig.reset update current registry', () {
      AppConfig.initialize(AppConfig.dev());
      expect(AppConfig.current, equals(AppConfig.dev()));

      AppConfig.initialize(AppConfig.prod());
      expect(AppConfig.current, equals(AppConfig.prod()));

      AppConfig.reset();
      expect(AppConfig.current, equals(AppConfig.fromEnvironment()));
    });

    test('equality, hashCode, and toString behave consistently', () {
      final a = AppConfig.dev();
      final b = AppConfig.fromValues(appEnv: 'development');
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a.toString(), contains('Practice Tracker [DEV]'));
    });
  });

  group('Environment JSON files (env/dev.json & env/prod.json)', () {
    const requiredKeys = [
      'APP_ENV',
      'APP_TITLE',
      'SHOW_ENV_BANNER',
      'ENABLE_LOGGING',
      'SENTRY_ENVIRONMENT',
    ];
    const forbiddenSecretTokens = [
      'service_role',
      'private_key',
      'service_account',
      'secret',
    ];

    test('exist, parse cleanly, differ across all 5 parameters, and contain no secrets', () {
      final devFile = File('env/dev.json');
      final prodFile = File('env/prod.json');

      expect(devFile.existsSync(), isTrue, reason: 'env/dev.json must exist');
      expect(prodFile.existsSync(), isTrue, reason: 'env/prod.json must exist');

      final devRaw = devFile.readAsStringSync();
      final prodRaw = prodFile.readAsStringSync();

      final devJson = jsonDecode(devRaw) as Map<String, dynamic>;
      final prodJson = jsonDecode(prodRaw) as Map<String, dynamic>;

      for (final key in requiredKeys) {
        expect(devJson.containsKey(key), isTrue, reason: 'dev.json missing $key');
        expect(prodJson.containsKey(key), isTrue, reason: 'prod.json missing $key');
        expect(
          devJson[key],
          isNot(equals(prodJson[key])),
          reason: '$key must differ between dev and prod',
        );
      }

      for (final token in forbiddenSecretTokens) {
        expect(
          devRaw.toLowerCase(),
          isNot(contains(token)),
          reason: 'env/dev.json must not contain forbidden token "$token"',
        );
        expect(
          prodRaw.toLowerCase(),
          isNot(contains(token)),
          reason: 'env/prod.json must not contain forbidden token "$token"',
        );
      }

      final devConfig = AppConfig.fromJson(devJson);
      final prodConfig = AppConfig.fromJson(prodJson);
      expect(devConfig, equals(AppConfig.dev()));
      expect(prodConfig, equals(AppConfig.prod()));
    });
  });

  group('PracticeTrackerApp environment UI indicators', () {
    Widget buildTestApp(AppConfig config, FakeAuthRepository authRepo) {
      final storage = LocalStorageService();
      return PracticeTrackerApp(
        config: config,
        authRepository: authRepo,
        entriesRepository: LocalEntriesRepository(storage),
        userProfileRepository: FakeUserProfileRepository(),
        mediaStorageRepository: FakeMediaStorageRepository(),
        localStorageService: storage,
        analyticsService: const NoopAnalyticsService(),
        navigatorObservers: const [],
      );
    }

    testWidgets('shows DEV Banner, DEV title, and EnvironmentBadge in dev mode', (
      tester,
    ) async {
      final authRepo = FakeAuthRepository();
      addTearDown(authRepo.dispose);

      await tester.pumpWidget(buildTestApp(AppConfig.dev(), authRepo));
      await tester.pumpAndSettle();

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.title, 'Practice Tracker [DEV]');

      final bannerFinder = find.byType(Banner);
      expect(bannerFinder, findsOneWidget);
      final banner = tester.widget<Banner>(bannerFinder);
      expect(banner.message, 'DEV');

      expect(find.byType(EnvironmentBadge), findsOneWidget);
      expect(find.textContaining('DEV'), findsWidgets);
    });

    testWidgets('hides Banner and DEV badge in prod mode', (tester) async {
      final authRepo = FakeAuthRepository();
      addTearDown(authRepo.dispose);

      await tester.pumpWidget(buildTestApp(AppConfig.prod(), authRepo));
      await tester.pumpAndSettle();

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.title, 'Practice Tracker');

      expect(find.byType(Banner), findsNothing);
      expect(find.byType(EnvironmentBadge), findsNothing);
      expect(find.text('DEV'), findsNothing);
    });
  });

  group('TopBar environment indicator', () {
    Future<void> pumpTopBar(
      WidgetTester tester, {
      required AppConfig config,
      required FakeAuthRepository authRepo,
    }) async {
      final storage = LocalStorageService();
      await tester.pumpWidget(
        RepositoryProvider<AppConfig>.value(
          value: config,
          child: MultiBlocProvider(
            providers: [
              BlocProvider<ThemeCubit>(
                create: (_) => ThemeCubit(storage)..loadTheme(),
              ),
              BlocProvider<AuthBloc>(
                create: (_) => AuthBloc(authRepo)
                  ..add(const AuthSubscriptionRequested()),
              ),
              BlocProvider<ProfileBloc>(
                create: (_) => ProfileBloc(
                  authRepo,
                  FakeUserProfileRepository(),
                  FakeMediaStorageRepository(),
                  storage,
                  const NoopAnalyticsService(),
                )..add(const ProfileLoadRequested()),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const Scaffold(
                body: TopBar(breadcrumb: 'Workspace > Dashboard'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('displays compact DEV badge in dev environment', (tester) async {
      const user = AuthUser(
        uid: 'uid-1',
        email: 'student@lpnu.ua',
        displayName: 'Oleksandr Firko',
      );
      final authRepo = FakeAuthRepository(initialUser: user);
      addTearDown(authRepo.dispose);

      await pumpTopBar(tester, config: AppConfig.dev(), authRepo: authRepo);

      expect(find.byType(EnvironmentBadge), findsOneWidget);
      expect(find.text('DEV'), findsOneWidget);
    });

    testWidgets('hides DEV badge in prod environment', (tester) async {
      const user = AuthUser(
        uid: 'uid-1',
        email: 'student@lpnu.ua',
        displayName: 'Oleksandr Firko',
      );
      final authRepo = FakeAuthRepository(initialUser: user);
      addTearDown(authRepo.dispose);

      await pumpTopBar(tester, config: AppConfig.prod(), authRepo: authRepo);

      expect(find.byType(EnvironmentBadge), findsNothing);
      expect(find.text('DEV'), findsNothing);
    });
  });
}
