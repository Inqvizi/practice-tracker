import 'bootstrap.dart';
import 'core/config/app_config.dart';

/// Production entry point defaulting to [AppEnvironment.prod].
Future<void> main() async {
  await bootstrap(
    AppConfig.fromEnvironment(fallbackEnvironment: AppEnvironment.prod),
  );
}
