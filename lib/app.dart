import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/config/app_config.dart';
import 'core/constants/app_routes.dart';
import 'core/models/practice_entry.dart';
import 'core/services/analytics_service.dart';
import 'core/services/local_storage_service.dart';
import 'core/services/media_storage_repository.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/auth_gate.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/bloc/auth_event.dart';
import 'features/auth/bloc/auth_state.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/entries/bloc/entries_bloc.dart';
import 'features/entries/bloc/entries_event.dart';
import 'features/entries/data/entries_repository.dart';
import 'features/entries/data/firestore_entries_repository.dart';
import 'features/entries/entries_screen.dart';
import 'features/entries/entry_detail_screen.dart';
import 'features/entries/entry_form_screen.dart';
import 'features/profile/bloc/profile_bloc.dart';
import 'features/profile/bloc/profile_event.dart';
import 'features/profile/data/user_profile_repository.dart';
import 'features/profile/profile_screen.dart';

/// Main application widget registering repositories, BLoCs, adaptive themes,
/// named routes, and Firebase Analytics navigation observation.
class PracticeTrackerApp extends StatefulWidget {
  final AppConfig? config;
  final AuthRepository? authRepository;
  final EntriesRepository? entriesRepository;
  final UserProfileRepository? userProfileRepository;
  final MediaStorageRepository? mediaStorageRepository;
  final LocalStorageService? localStorageService;
  final AnalyticsService? analyticsService;
  final List<NavigatorObserver>? navigatorObservers;

  const PracticeTrackerApp({
    super.key,
    this.config,
    this.authRepository,
    this.entriesRepository,
    this.userProfileRepository,
    this.mediaStorageRepository,
    this.localStorageService,
    this.analyticsService,
    this.navigatorObservers,
  });

  @override
  State<PracticeTrackerApp> createState() => _PracticeTrackerAppState();
}

class _PracticeTrackerAppState extends State<PracticeTrackerApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final AppConfig _config;
  late final LocalStorageService _localStorage;
  late final AuthRepository _authRepository;
  late final EntriesRepository _entriesRepository;
  late final UserProfileRepository _userProfileRepository;
  late final MediaStorageRepository _mediaStorageRepository;
  late final AnalyticsService _analyticsService;
  late final List<NavigatorObserver> _navigatorObservers;

  @override
  void initState() {
    super.initState();
    _config = widget.config ?? AppConfig.current;
    _localStorage = widget.localStorageService ?? LocalStorageService();
    _authRepository = widget.authRepository ?? FirebaseAuthRepository();
    _entriesRepository = widget.entriesRepository ??
        FirestoreEntriesRepository(localCache: _localStorage);
    _userProfileRepository = widget.userProfileRepository ??
        FirestoreUserProfileRepository(localCache: _localStorage);
    _mediaStorageRepository =
        widget.mediaStorageRepository ?? SupabaseMediaStorageRepository();
    _analyticsService = widget.analyticsService ?? FirebaseAnalyticsService();
    _navigatorObservers = widget.navigatorObservers ??
        [
          FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
        ];
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.login:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const LoginScreen(),
        );
      case AppRoutes.register:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const RegisterScreen(),
        );
      case AppRoutes.dashboard:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const DashboardScreen(),
        );
      case AppRoutes.entries:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const EntriesScreen(),
        );
      case AppRoutes.entryDetail:
        final entryId = settings.arguments as String? ?? '';
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => EntryDetailScreen(entryId: entryId),
        );
      case AppRoutes.entryForm:
        final initialEntry = settings.arguments as PracticeEntry?;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => EntryFormScreen(initialEntry: initialEntry),
        );
      case AppRoutes.profile:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ProfileScreen(),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AuthGate(),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AppConfig>.value(value: _config),
        RepositoryProvider<LocalStorageService>.value(value: _localStorage),
        RepositoryProvider<AuthRepository>.value(value: _authRepository),
        RepositoryProvider<EntriesRepository>.value(value: _entriesRepository),
        RepositoryProvider<UserProfileRepository>.value(
          value: _userProfileRepository,
        ),
        RepositoryProvider<MediaStorageRepository>.value(
          value: _mediaStorageRepository,
        ),
        RepositoryProvider<AnalyticsService>.value(value: _analyticsService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(
            create: (_) => ThemeCubit(_localStorage)..loadTheme(),
          ),
          BlocProvider<AuthBloc>(
            create: (_) =>
                AuthBloc(_authRepository)..add(const AuthSubscriptionRequested()),
          ),
          BlocProvider<EntriesBloc>(
            create: (_) => EntriesBloc(_entriesRepository, _localStorage)
              ..add(const EntriesLoadRequested()),
          ),
          BlocProvider<ProfileBloc>(
            create: (_) => ProfileBloc(
              _authRepository,
              _userProfileRepository,
              _mediaStorageRepository,
              _localStorage,
              _analyticsService,
            )..add(const ProfileLoadRequested()),
          ),
        ],
        child: BlocListener<AuthBloc, AuthState>(
          listener: (context, authState) {
            if (authState is AuthAuthenticated) {
              context.read<ProfileBloc>().add(const ProfileLoadRequested());
              context.read<EntriesBloc>().add(const EntriesLoadRequested());
            } else if (authState is AuthUnauthenticated) {
              _navigatorKey.currentState?.pushNamedAndRemoveUntil(
                '/',
                (route) => false,
              );
            }
          },
          child: BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) {
              return MaterialApp(
                navigatorKey: _navigatorKey,
                title: _config.appTitle,
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeMode,
                home: const AuthGate(),
                navigatorObservers: _navigatorObservers,
                onGenerateRoute: _onGenerateRoute,
                builder: (context, child) {
                  final content = child ?? const SizedBox.shrink();
                  if (!_config.showEnvBanner) {
                    return content;
                  }
                  return Banner(
                    message: _config.badgeLabel,
                    location: BannerLocation.topEnd,
                    color: const Color(0xFFD97706),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                      letterSpacing: 1.0,
                      color: Colors.white,
                    ),
                    child: content,
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
