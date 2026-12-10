import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'app.dart';
import 'core/config/app_config.dart';
import 'core/config/sentry_config.dart';
import 'firebase_options.dart';

/// Shared application bootstrapper initializing environment config, Sentry,
/// Firebase, and launching [PracticeTrackerApp].
Future<void> bootstrap(AppConfig config) async {
  AppConfig.initialize(config);
  config.log(
    'Bootstrapping ${config.appTitle} '
    '(env=${config.envName}, sentry=${config.sentryEnvironment})',
  );

  await SentryFlutter.init(
    (options) {
      options.dsn = SentryConfig.dsn;
      options.environment = config.sentryEnvironment;
      options.tracesSampleRate = 0;
    },
    appRunner: () async {
      WidgetsFlutterBinding.ensureInitialized();
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      runApp(PracticeTrackerApp(config: config));
    },
  );
}
