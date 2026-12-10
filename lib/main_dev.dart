import 'bootstrap.dart';
import 'core/config/app_config.dart';

/// Development entry point defaulting to [AppEnvironment.dev].
Future<void> main() async {
  await bootstrap(
    AppConfig.fromEnvironment(fallbackEnvironment: AppEnvironment.dev),
  );
}
