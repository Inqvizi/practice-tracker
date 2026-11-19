import 'package:flutter/material.dart';

/// Adaptive color palette ThemeExtension supporting both Light and Dark themes.
class AppPalette extends ThemeExtension<AppPalette> {
  final Color primary;
  final Color primaryDark;
  final Color primaryLight;
  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color border;
  final Color inputBorder;
  final Color sidebarActive;
  final Color chipBackground;
  final Color chipText;
  final Color textPrimary;
  final Color textSecondary;
  final Color textHint;
  final Color textLight;
  final Color statusDoneBackground;
  final Color statusDoneText;
  final Color statusProgressBackground;
  final Color statusProgressText;
  final Color danger;
  final Color dangerLight;
  final Color success;
  final Color notificationDot;

  const AppPalette({
    required this.primary,
    required this.primaryDark,
    required this.primaryLight,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.inputBorder,
    required this.sidebarActive,
    required this.chipBackground,
    required this.chipText,
    required this.textPrimary,
    required this.textSecondary,
    required this.textHint,
    required this.textLight,
    required this.statusDoneBackground,
    required this.statusDoneText,
    required this.statusProgressBackground,
    required this.statusProgressText,
    required this.danger,
    required this.dangerLight,
    required this.success,
    required this.notificationDot,
  });

  /// Light palette matching the original Figma design tokens.
  static const AppPalette light = AppPalette(
    primary: Color(0xFF41607A),
    primaryDark: Color(0xFF34536A),
    primaryLight: Color(0xFF4A6D85),
    background: Color(0xFFF0F4F7),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF8FAFC),
    border: Color(0xFFE3E9EE),
    inputBorder: Color(0xFF9FB1C1),
    sidebarActive: Color(0xFFD3E4F2),
    chipBackground: Color(0xFFD3E4F2),
    chipText: Color(0xFF41607A),
    textPrimary: Color(0xFF121A21),
    textSecondary: Color(0xFF5C6B78),
    textHint: Color(0xFF8B98A4),
    textLight: Color(0xFFFFFFFF),
    statusDoneBackground: Color(0xFFD5EDE0),
    statusDoneText: Color(0xFF2E6B4A),
    statusProgressBackground: Color(0xFFF6E7B0),
    statusProgressText: Color(0xFF7A5B00),
    danger: Color(0xFFC0392B),
    dangerLight: Color(0xFFFCEBEB),
    success: Color(0xFF2E6B4A),
    notificationDot: Color(0xFFE74C3C),
  );

  /// High-contrast slate-navy dark palette.
  static const AppPalette dark = AppPalette(
    primary: Color(0xFF60A5FA),
    primaryDark: Color(0xFF1D4ED8),
    primaryLight: Color(0xFF3B82F6),
    background: Color(0xFF0F172A),
    surface: Color(0xFF1E293B),
    surfaceMuted: Color(0xFF162032),
    border: Color(0xFF334155),
    inputBorder: Color(0xFF475569),
    sidebarActive: Color(0xFF1E3A5F),
    chipBackground: Color(0xFF1E3A5F),
    chipText: Color(0xFF93C5FD),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFF94A3B8),
    textHint: Color(0xFF64748B),
    textLight: Color(0xFFFFFFFF),
    statusDoneBackground: Color(0xFF14532D),
    statusDoneText: Color(0xFF86EFAC),
    statusProgressBackground: Color(0xFF713F12),
    statusProgressText: Color(0xFFFDE047),
    danger: Color(0xFFF87171),
    dangerLight: Color(0xFF450A0A),
    success: Color(0xFF4ADE80),
    notificationDot: Color(0xFFF87171),
  );

  @override
  AppPalette copyWith({
    Color? primary,
    Color? primaryDark,
    Color? primaryLight,
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? inputBorder,
    Color? sidebarActive,
    Color? chipBackground,
    Color? chipText,
    Color? textPrimary,
    Color? textSecondary,
    Color? textHint,
    Color? textLight,
    Color? statusDoneBackground,
    Color? statusDoneText,
    Color? statusProgressBackground,
    Color? statusProgressText,
    Color? danger,
    Color? dangerLight,
    Color? success,
    Color? notificationDot,
  }) {
    return AppPalette(
      primary: primary ?? this.primary,
      primaryDark: primaryDark ?? this.primaryDark,
      primaryLight: primaryLight ?? this.primaryLight,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      inputBorder: inputBorder ?? this.inputBorder,
      sidebarActive: sidebarActive ?? this.sidebarActive,
      chipBackground: chipBackground ?? this.chipBackground,
      chipText: chipText ?? this.chipText,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textHint: textHint ?? this.textHint,
      textLight: textLight ?? this.textLight,
      statusDoneBackground: statusDoneBackground ?? this.statusDoneBackground,
      statusDoneText: statusDoneText ?? this.statusDoneText,
      statusProgressBackground:
          statusProgressBackground ?? this.statusProgressBackground,
      statusProgressText: statusProgressText ?? this.statusProgressText,
      danger: danger ?? this.danger,
      dangerLight: dangerLight ?? this.dangerLight,
      success: success ?? this.success,
      notificationDot: notificationDot ?? this.notificationDot,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t)!,
      sidebarActive: Color.lerp(sidebarActive, other.sidebarActive, t)!,
      chipBackground: Color.lerp(chipBackground, other.chipBackground, t)!,
      chipText: Color.lerp(chipText, other.chipText, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textHint: Color.lerp(textHint, other.textHint, t)!,
      textLight: Color.lerp(textLight, other.textLight, t)!,
      statusDoneBackground:
          Color.lerp(statusDoneBackground, other.statusDoneBackground, t)!,
      statusDoneText: Color.lerp(statusDoneText, other.statusDoneText, t)!,
      statusProgressBackground: Color.lerp(
          statusProgressBackground, other.statusProgressBackground, t)!,
      statusProgressText:
          Color.lerp(statusProgressText, other.statusProgressText, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerLight: Color.lerp(dangerLight, other.dangerLight, t)!,
      success: Color.lerp(success, other.success, t)!,
      notificationDot:
          Color.lerp(notificationDot, other.notificationDot, t)!,
    );
  }
}

/// Convenient BuildContext accessor for active [AppPalette].
extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
