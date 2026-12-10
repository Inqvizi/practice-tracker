import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/auth/bloc/auth_bloc.dart';
import '../../features/auth/bloc/auth_event.dart';
import '../../features/auth/bloc/auth_state.dart';
import '../../features/profile/bloc/profile_bloc.dart';
import '../constants/app_routes.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/theme_cubit.dart';
import 'environment_badge.dart';
import 'search_dialog.dart';
import 'user_avatar.dart';

/// Top application bar containing navigation breadcrumbs, search shortcut,
/// theme toggle, notification bell, and an interactive user dropdown menu.
class TopBar extends StatelessWidget {
  final String breadcrumb;
  final VoidCallback? onMenuPressed;

  const TopBar({
    super.key,
    required this.breadcrumb,
    this.onMenuPressed,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final config = resolveAppConfig(context);

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        final user = authState is AuthAuthenticated ? authState.user : null;
        final displayName = user?.effectiveDisplayName ?? 'Student';
        final localImageBytes =
            context.select((ProfileBloc bloc) => bloc.state.localImageBytes);
        final isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;

        return Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          decoration: BoxDecoration(
            color: palette.surface,
            border: Border(
              bottom: BorderSide(color: palette.border),
            ),
          ),
          child: Row(
            children: [
              if (onMenuPressed != null) ...[
                IconButton(
                  icon: Icon(Icons.menu_rounded, color: palette.textPrimary),
                  onPressed: onMenuPressed,
                  tooltip: 'Open navigation',
                ),
                const SizedBox(width: AppSpacing.sm),
              ],

              // Breadcrumbs
              Expanded(
                child: InkWell(
                  onTap: () {
                    if (breadcrumb.contains('Profile') ||
                        breadcrumb.contains('Entries')) {
                      Navigator.of(context)
                          .pushReplacementNamed(AppRoutes.dashboard);
                    }
                  },
                  borderRadius: BorderRadius.circular(4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.folder_outlined,
                        size: 16,
                        color: palette.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          breadcrumb,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: palette.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (config.showEnvBanner) ...[
                EnvironmentBadge(config: config),
                const SizedBox(width: AppSpacing.sm),
              ],

              // Search Field (desktop/tablet)
              if (MediaQuery.of(context).size.width >= 600) ...[
                InkWell(
                  onTap: () => SearchDialog.show(context),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  child: Container(
                    width: 220,
                    height: 38,
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    decoration: BoxDecoration(
                      color: palette.background,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(color: palette.border),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.search_rounded,
                          size: 16,
                          color: palette.textHint,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Search anything…',
                            style: TextStyle(
                              color: palette.textHint,
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: palette.border),
                          ),
                          child: Text(
                            'Ctrl K',
                            style: TextStyle(
                              color: palette.textSecondary,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ] else ...[
                IconButton(
                  icon: Icon(
                    Icons.search_rounded,
                    color: palette.textSecondary,
                    size: 22,
                  ),
                  onPressed: () => SearchDialog.show(context),
                  tooltip: 'Search',
                ),
              ],

              // Quick Light / Dark Theme Toggle
              IconButton(
                icon: Icon(
                  isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                  color: palette.textSecondary,
                  size: 21,
                ),
                tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                onPressed: () => context.read<ThemeCubit>().toggleTheme(),
              ),

              // Notification Bell
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.notifications_none_rounded,
                      color: palette.textSecondary,
                      size: 22,
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('No new notifications'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    tooltip: 'Notifications',
                  ),
                  Positioned(
                    top: 10,
                    right: 12,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: palette.notificationDot,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: AppSpacing.sm),

              // Vertical divider
              Container(
                height: 24,
                width: 1,
                color: palette.border,
              ),
              const SizedBox(width: AppSpacing.md),

              // User Block with Dropdown Menu
              PopupMenuButton<String>(
                tooltip: 'User profile & actions',
                color: palette.surface,
                offset: const Offset(0, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  side: BorderSide(color: palette.border),
                ),
                onSelected: (value) {
                  if (value == 'profile') {
                    Navigator.of(context)
                        .pushReplacementNamed(AppRoutes.profile);
                  } else if (value == 'logout') {
                    context.read<AuthBloc>().add(const AuthSignOutRequested());
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'profile',
                    child: Row(
                      children: [
                        Icon(
                          Icons.person_outline_rounded,
                          size: 18,
                          color: palette.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Profile & settings',
                          style: TextStyle(
                            color: palette.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(height: 1),
                  PopupMenuItem(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(
                          Icons.logout_rounded,
                          size: 18,
                          color: palette.danger,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Log out',
                          style: TextStyle(
                            color: palette.danger,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        UserAvatar(
                          user: user,
                          radius: 17,
                          localImageBytes: localImageBytes,
                        ),
                        if (MediaQuery.of(context).size.width >= 768) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                style: TextStyle(
                                  color: palette.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                (user?.email ?? '').isNotEmpty
                                    ? user!.email
                                    : 'Student',
                                style: TextStyle(
                                  color: palette.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: palette.textSecondary,
                            size: 18,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
