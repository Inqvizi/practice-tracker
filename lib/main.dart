import 'bootstrap.dart';
import 'core/config/app_config.dart';

/// Default application entry point delegating to [bootstrap].
Future<void> main() async {
  await bootstrap(
    AppConfig.fromEnvironment(fallbackEnvironment: AppEnvironment.prod),
  );
}
