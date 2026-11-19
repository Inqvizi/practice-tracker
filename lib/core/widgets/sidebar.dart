import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/auth/bloc/auth_bloc.dart';
import '../../features/auth/bloc/auth_event.dart';
import '../../features/auth/bloc/auth_state.dart';
import '../../features/profile/bloc/profile_bloc.dart';
import '../constants/app_routes.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import 'app_logo.dart';
import 'section_label.dart';
import 'user_avatar.dart';

/// Navigation sidebar component.
/// Used directly as a desktop left panel and as Drawer content for narrow views.
class Sidebar extends StatelessWidget {
  final String currentRoute;

  const Sidebar({
    super.key,
    required this.currentRoute,
  });

  void _navigateTo(BuildContext context, String route) {
    if (currentRoute == route) {
      if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) {
        Navigator.of(context).pop();
      }
      return;
    }

    if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }

    Navigator.of(context).pushReplacementNamed(route);
  }

  void _logOut(BuildContext context) {
    context.read<AuthBloc>().add(const AuthSignOutRequested());
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        final user = authState is AuthAuthenticated ? authState.user : null;
        final displayName = user?.effectiveDisplayName ?? 'Student';
        final email = user?.email ?? '';
        final localImageBytes =
            context.select((ProfileBloc bloc) => bloc.state.localImageBytes);

        return Container(
          width: AppSpacing.sidebarWidth,
          height: double.infinity,
          decoration: BoxDecoration(
            color: palette.surface,
            border: Border(
              right: BorderSide(color: palette.border),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo Header
              const Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: AppLogo(),
              ),

              const SizedBox(height: AppSpacing.md),

              // Workspace Section Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: SectionLabel('Workspace', color: palette.textSecondary),
              ),
              const SizedBox(height: AppSpacing.sm),

              // Menu Items
              _SidebarItem(
                icon: Icons.home_rounded,
                label: 'Dashboard',
                isActive: currentRoute == AppRoutes.dashboard,
                onTap: () => _navigateTo(context, AppRoutes.dashboard),
              ),
              _SidebarItem(
                icon: Icons.assignment_outlined,
                label: 'Practice Entries',
                isActive: currentRoute == AppRoutes.entries ||
                    currentRoute == AppRoutes.entryDetail ||
                    currentRoute == AppRoutes.entryForm,
                onTap: () => _navigateTo(context, AppRoutes.entries),
              ),
              _SidebarItem(
                icon: Icons.person_outline_rounded,
                label: 'Profile',
                isActive: currentRoute == AppRoutes.profile,
                onTap: () => _navigateTo(context, AppRoutes.profile),
              ),

              const Spacer(),

              // Bottom Mini Profile & Log Out
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                margin: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: palette.background,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        UserAvatar(
                          user: user,
                          radius: 18,
                          localImageBytes: localImageBytes,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: palette.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                email.isNotEmpty ? email : 'Student',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: palette.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    InkWell(
                      onTap: () => _logOut(context),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 6,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.logout_rounded,
                              size: 16,
                              color: palette.textSecondary,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              'Log out',
                              style: TextStyle(
                                color: palette.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: isActive ? palette.sidebarActive : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 11,
            ),
            child: Row(
              children: [
                if (isActive)
                  Container(
                    width: 3,
                    height: 16,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: palette.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                Icon(
                  icon,
                  size: 20,
                  color: isActive ? palette.primary : palette.textSecondary,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isActive ? palette.primary : palette.textPrimary,
                      fontSize: 14,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
