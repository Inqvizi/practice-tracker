import 'package:flutter/foundation.dart';

/// Supported deployment environments for Practice Tracker.
enum AppEnvironment {
  dev,
  prod;

  /// Canonical full environment name.
  String get nameValue => switch (this) {
        AppEnvironment.dev => 'development',
        AppEnvironment.prod => 'production',
      };

  /// Compact badge label for UI indicators and log prefixes.
  String get badgeLabel => switch (this) {
        AppEnvironment.dev => 'DEV',
        AppEnvironment.prod => 'PROD',
      };

  bool get isDev => this == AppEnvironment.dev;
  bool get isProd => this == AppEnvironment.prod;

  /// Parses an environment string case-insensitively with trimming.
  ///
  /// Accepts `'dev'`, `'development'`, `'prod'`, and `'production'`.
  /// Falls back to [fallback] for null, empty, or unrecognized values.
  static AppEnvironment parse(
    String? raw, {
    AppEnvironment fallback = AppEnvironment.prod,
  }) {
    final normalized = raw?.trim().toLowerCase();
    return switch (normalized) {
      'dev' || 'development' => AppEnvironment.dev,
      'prod' || 'production' => AppEnvironment.prod,
      _ => fallback,
    };
  }
}

/// Immutable runtime configuration resolved from compile-time defines or JSON.
@immutable
class AppConfig {
  final AppEnvironment environment;
  final String appTitle;
  final bool showEnvBanner;
  final bool enableLogging;
  final String sentryEnvironment;

  const AppConfig({
    required this.environment,
    required this.appTitle,
    required this.showEnvBanner,
    required this.enableLogging,
    required this.sentryEnvironment,
  });

  /// Default configuration for the `dev` environment.
  factory AppConfig.dev() => const AppConfig(
        environment: AppEnvironment.dev,
        appTitle: 'Practice Tracker [DEV]',
        showEnvBanner: true,
        enableLogging: true,
        sentryEnvironment: 'dev',
      );

  /// Default configuration for the `prod` environment.
  factory AppConfig.prod() => const AppConfig(
        environment: AppEnvironment.prod,
        appTitle: 'Practice Tracker',
        showEnvBanner: false,
        enableLogging: false,
        sentryEnvironment: 'prod',
      );

  /// Resolves an [AppConfig] from optional overrides with environment defaults.
  factory AppConfig.fromValues({
    String? appEnv,
    String? appTitle,
    bool? showEnvBanner,
    bool? enableLogging,
    String? sentryEnvironment,
    AppEnvironment fallbackEnvironment = AppEnvironment.prod,
  }) {
    final environment = AppEnvironment.parse(
      appEnv,
      fallback: fallbackEnvironment,
    );
    final defaults = environment.isDev ? AppConfig.dev() : AppConfig.prod();

    final trimmedTitle = appTitle?.trim();
    final trimmedSentryEnv = sentryEnvironment?.trim();

    return AppConfig(
      environment: environment,
      appTitle: (trimmedTitle != null && trimmedTitle.isNotEmpty)
          ? trimmedTitle
          : defaults.appTitle,
      showEnvBanner: showEnvBanner ?? defaults.showEnvBanner,
      enableLogging: enableLogging ?? defaults.enableLogging,
      sentryEnvironment:
          (trimmedSentryEnv != null && trimmedSentryEnv.isNotEmpty)
              ? trimmedSentryEnv
              : defaults.sentryEnvironment,
    );
  }

  /// Parses configuration from a JSON map matching `env/dev.json` and `env/prod.json`.
  factory AppConfig.fromJson(
    Map<String, dynamic> json, {
    AppEnvironment fallbackEnvironment = AppEnvironment.prod,
  }) {
    return AppConfig.fromValues(
      appEnv: _parseString(json['APP_ENV']),
      appTitle: _parseString(json['APP_TITLE']),
      showEnvBanner: _parseBool(json['SHOW_ENV_BANNER']),
      enableLogging: _parseBool(json['ENABLE_LOGGING']),
      sentryEnvironment: _parseString(json['SENTRY_ENVIRONMENT']),
      fallbackEnvironment: fallbackEnvironment,
    );
  }

  /// Reads compile-time `--dart-define` / `--dart-define-from-file` values.
  factory AppConfig.fromEnvironment({
    AppEnvironment fallbackEnvironment = AppEnvironment.prod,
  }) {
    const rawEnv = String.fromEnvironment('APP_ENV');
    const rawTitle = String.fromEnvironment('APP_TITLE');
    const hasShowBanner = bool.hasEnvironment('SHOW_ENV_BANNER');
    const envShowBanner = bool.fromEnvironment('SHOW_ENV_BANNER');
    const hasEnableLogging = bool.hasEnvironment('ENABLE_LOGGING');
    const envEnableLogging = bool.fromEnvironment('ENABLE_LOGGING');
    const rawSentryEnv = String.fromEnvironment('SENTRY_ENVIRONMENT');

    return AppConfig.fromValues(
      appEnv: rawEnv.isEmpty ? null : rawEnv,
      appTitle: rawTitle.isEmpty ? null : rawTitle,
      showEnvBanner: hasShowBanner ? envShowBanner : null,
      enableLogging: hasEnableLogging ? envEnableLogging : null,
      sentryEnvironment: rawSentryEnv.isEmpty ? null : rawSentryEnv,
      fallbackEnvironment: fallbackEnvironment,
    );
  }

  static String? _parseString(Object? raw) {
    if (raw is String) return raw;
    return null;
  }

  static bool? _parseBool(Object? raw) {
    if (raw is bool) return raw;
    if (raw is String) {
      final normalized = raw.trim().toLowerCase();
      if (normalized == 'true') return true;
      if (normalized == 'false') return false;
    }
    return null;
  }

  static AppConfig _current = AppConfig.fromEnvironment();

  /// Active runtime configuration initialized during app bootstrap.
  static AppConfig get current => _current;

  /// Sets the active runtime configuration.
  static void initialize(AppConfig config) {
    _current = config;
  }

  /// Resets the active runtime configuration back to compile-time defaults.
  static void reset() {
    _current = AppConfig.fromEnvironment();
  }

  bool get isDev => environment == AppEnvironment.dev;
  bool get isProd => environment == AppEnvironment.prod;
  String get envName => environment.nameValue;
  String get badgeLabel => environment.badgeLabel;

  /// Emits a debug log line when [enableLogging] is active.
  void log(String message) {
    if (enableLogging) {
      debugPrint('[$badgeLabel] $message');
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppConfig &&
        other.environment == environment &&
        other.appTitle == appTitle &&
        other.showEnvBanner == showEnvBanner &&
        other.enableLogging == enableLogging &&
        other.sentryEnvironment == sentryEnvironment;
  }

  @override
  int get hashCode => Object.hash(
        environment,
        appTitle,
        showEnvBanner,
        enableLogging,
        sentryEnvironment,
      );

  @override
  String toString() =>
      'AppConfig(environment: $environment, appTitle: $appTitle, '
      'showEnvBanner: $showEnvBanner, enableLogging: $enableLogging, '
      'sentryEnvironment: $sentryEnvironment)';
}
