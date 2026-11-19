import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_routes.dart';
import '../../core/models/practice_entry.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/section_label.dart';
import '../../core/widgets/stat_card.dart';
import '../../core/widgets/status_badge.dart';
import '../auth/bloc/auth_bloc.dart';
import '../auth/bloc/auth_state.dart';
import '../entries/bloc/entries_bloc.dart';
import '../entries/bloc/entries_state.dart';

/// Screen FR-4: Dashboard screen displaying live student metrics and recent diary entries.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: AppRoutes.dashboard,
      breadcrumb: 'Workspace > Dashboard',
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= AppSpacing.desktopBreakpoint;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context),
                    const SizedBox(height: AppSpacing.xl),
                    _buildStatCards(context, isDesktop),
                    const SizedBox(height: AppSpacing.xl),
                    _buildRecentActivity(context, isDesktop),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final palette = context.palette;

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        final user = authState is AuthAuthenticated ? authState.user : null;
        final firstName = (user != null && user.firstName.isNotEmpty)
            ? user.firstName
            : 'Student';

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionLabel(
                    'Spring term 2025 · Practice Overview',
                    color: palette.textSecondary,
                  ),
                  const SizedBox(height: AppSpacing.xs + 2),
                  Text(
                    'Welcome back, $firstName',
                    style: TextStyle(
                      color: palette.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Here's a live view of your practice progress stored locally.",
                    style: TextStyle(
                      color: palette.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            PrimaryButton(
              text: 'New entry',
              isFullWidth: false,
              icon: const Icon(Icons.add_rounded, size: 18),
              onPressed: () {
                Navigator.of(context).pushNamed(AppRoutes.entryForm);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCards(BuildContext context, bool isDesktop) {
    final palette = context.palette;

    return BlocBuilder<EntriesBloc, EntriesState>(
      builder: (context, state) {
        final avgHours = state.entries.isEmpty
            ? 0.0
            : state.totalHours / state.entries.length;

        final card1 = StatCard(
          title: 'Total entries',
          value: '${state.entries.length}',
          badgeText: 'This term',
          subtitle:
              '${state.completedCount} completed · ${state.inProgressCount} in progress',
        );

        final card2 = StatCard(
          title: 'Total hours logged',
          value: state.totalHours.toStringAsFixed(1),
          badgeText: 'Active term',
          badgeColor: palette.statusDoneBackground,
          badgeTextColor: palette.statusDoneText,
          subtitle: 'Avg ${avgHours.toStringAsFixed(1)} hrs / entry',
        );

        final card3 = StatCard(
          title: 'Skills acquired',
          value: '${state.allSkills.length}',
          badgeText: 'Unique tags',
          chips: state.allSkills.take(3).toList(),
          subtitle: state.allSkills.isEmpty ? 'No skills tagged yet' : null,
        );

        if (isDesktop) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: card1),
              const SizedBox(width: AppSpacing.lg),
              Expanded(child: card2),
              const SizedBox(width: AppSpacing.lg),
              Expanded(child: card3),
            ],
          );
        }

        return Column(
          children: [
            card1,
            const SizedBox(height: AppSpacing.md),
            card2,
            const SizedBox(height: AppSpacing.md),
            card3,
          ],
        );
      },
    );
  }

  Widget _buildRecentActivity(BuildContext context, bool isDesktop) {
    final palette = context.palette;

    return BlocBuilder<EntriesBloc, EntriesState>(
      builder: (context, state) {
        final entries = state.recentEntries;

        return Container(
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.md,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Recent activity',
                            style: TextStyle(
                              color: palette.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Your most recent practice entries',
                            style: TextStyle(
                              color: palette.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context)
                            .pushReplacementNamed(AppRoutes.entries);
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'View all entries',
                            style: TextStyle(
                              color: palette.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_forward_rounded, size: 14),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              if (entries.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Center(
                    child: Text(
                      'No practice entries yet. Click "New entry" to log your first task.',
                      style: TextStyle(
                        color: palette.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                )
              else if (isDesktop)
                _buildDesktopTable(context, entries)
              else
                _buildMobileEntriesList(context, entries),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDesktopTable(BuildContext context, List<PracticeEntry> entries) {
    final palette = context.palette;

    return Column(
      children: [
        Container(
          color: palette.surfaceMuted,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.sm + 2,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 130,
                child: Text(
                  'DATE',
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: Text(
                  'TASK',
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              SizedBox(
                width: 90,
                child: Text(
                  'HOURS',
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              SizedBox(
                width: 130,
                child: Text(
                  'STATUS',
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              SizedBox(
                width: 100,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'ACTION',
                    style: TextStyle(
                      color: palette.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        ...entries.map((entry) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 130,
                      child: Text(
                        entry.formattedDate,
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.title,
                              style: TextStyle(
                                color: palette.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              entry.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: palette.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 90,
                      child: Text(
                        '${entry.hours} hrs',
                        style: TextStyle(
                          color: palette.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 130,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: StatusBadge(status: entry.status),
                      ),
                    ),
                    SizedBox(
                      width: 100,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            Navigator.of(context).pushNamed(
                              AppRoutes.entryDetail,
                              arguments: entry.id,
                            );
                          },
                          child: Text(
                            'View details',
                            style: TextStyle(
                              color: palette.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildMobileEntriesList(
      BuildContext context, List<PracticeEntry> entries) {
    final palette = context.palette;

    return Material(
      color: Colors.transparent,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: entries.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final entry = entries[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            title: Text(
              entry.title,
              style: TextStyle(
                color: palette.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  '${entry.formattedDate} · ${entry.hours} hrs',
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                StatusBadge(status: entry.status),
              ],
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: palette.textSecondary,
            ),
            onTap: () {
              Navigator.of(context).pushNamed(
                AppRoutes.entryDetail,
                arguments: entry.id,
              );
            },
          );
        },
      ),
    );
  }
}
