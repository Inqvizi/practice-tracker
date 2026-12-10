import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../config/app_config.dart';

/// Resolves [AppConfig] from the widget tree when available, falling back to
/// [AppConfig.current] so standalone widgets and tests work seamlessly.
AppConfig resolveAppConfig(BuildContext context) {
  try {
    return context.read<AppConfig>();
  } on Object {
    return AppConfig.current;
  }
}

/// High-contrast amber pill badge displaying the active non-production
/// environment metadata when [AppConfig.showEnvBanner] is enabled.
class EnvironmentBadge extends StatelessWidget {
  final AppConfig? config;
  final bool detailed;

  const EnvironmentBadge({
    super.key,
    this.config,
    this.detailed = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveConfig = config ?? resolveAppConfig(context);
    if (!effectiveConfig.showEnvBanner) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor =
        isDark ? const Color(0xFF78350F) : const Color(0xFFFEF3C7);
    final foregroundColor =
        isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E);
    const borderColor = Color(0xFFF59E0B);

    final loggingStatus = effectiveConfig.enableLogging ? 'ON' : 'OFF';
    final tooltipMessage =
        'Environment: ${effectiveConfig.envName} | '
        'Sentry: ${effectiveConfig.sentryEnvironment} | '
        'Logging: $loggingStatus';

    final label = detailed
        ? '${effectiveConfig.badgeLabel} · ${effectiveConfig.envName} · '
            'Sentry: ${effectiveConfig.sentryEnvironment} · '
            'Logging: $loggingStatus'
        : effectiveConfig.badgeLabel;

    return Tooltip(
      message: tooltipMessage,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: detailed ? 12 : 10,
          vertical: detailed ? 6 : 4,
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: borderColor, width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.developer_mode_rounded,
              size: detailed ? 15 : 14,
              color: foregroundColor,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: foregroundColor,
                  fontSize: detailed ? 12 : 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: detailed ? 0.2 : 0.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
