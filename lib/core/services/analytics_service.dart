import 'package:firebase_analytics/firebase_analytics.dart';

/// Abstraction for logging application analytics events.
abstract interface class AnalyticsService {
  Future<void> logLogin();
  Future<void> logSignUp();
  Future<void> logEvent(String name);
}

/// Production implementation backed by [FirebaseAnalytics].
class FirebaseAnalyticsService implements AnalyticsService {
  final FirebaseAnalytics? _analytics;

  FirebaseAnalyticsService({this._analytics});

  FirebaseAnalytics get _instance => _analytics ?? FirebaseAnalytics.instance;

  @override
  Future<void> logLogin() async {
    try {
      await _instance.logLogin(loginMethod: 'email');
    } catch (_) {
      // Analytics errors should never block authentication UX.
    }
  }

  @override
  Future<void> logSignUp() async {
    try {
      await _instance.logSignUp(signUpMethod: 'email');
    } catch (_) {
      // Analytics errors should never block registration UX.
    }
  }

  @override
  Future<void> logEvent(String name) async {
    try {
      await _instance.logEvent(name: name);
    } catch (_) {
      // Analytics errors should never disrupt user flows.
    }
  }
}

/// No-op implementation used in unit tests and offline screenshot harnesses.
class NoopAnalyticsService implements AnalyticsService {
  const NoopAnalyticsService();

  @override
  Future<void> logEvent(String name) async {}

  @override
  Future<void> logLogin() async {}

  @override
  Future<void> logSignUp() async {}
}
