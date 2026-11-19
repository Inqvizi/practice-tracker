import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_routes.dart';
import '../../core/models/practice_entry.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/section_label.dart';
import '../../core/widgets/skill_chip.dart';
import '../../core/widgets/status_badge.dart';
import 'bloc/entries_bloc.dart';
import 'bloc/entries_event.dart';
import 'bloc/entries_state.dart';

/// Screen FR-5 Read Detail: Displays complete details for a single [PracticeEntry],
/// allowing quick status toggle, edit navigation, and confirmed deletion via [EntriesBloc].
class EntryDetailScreen extends StatelessWidget {
  final String entryId;

  const EntryDetailScreen({
    super.key,
    required this.entryId,
  });

  void _confirmDelete(BuildContext context, PracticeEntry entry) {
    final palette = context.palette;

    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        title: Text(
          'Delete practice entry?',
          style: TextStyle(
            color: palette.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Are you sure you want to delete "${entry.title}"? This action cannot be undone.',
          style: TextStyle(
            color: palette.textSecondary,
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Cancel',
              style: TextStyle(color: palette.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.danger,
              foregroundColor: palette.textLight,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    ).then((confirmed) {
      if (confirmed == true && context.mounted) {
        context.read<EntriesBloc>().add(EntryDeleted(entry.id));
        Navigator.of(context).pop();
      }
    });
  }

  void _toggleStatus(BuildContext context, PracticeEntry entry) {
    final nextStatus = entry.status == PracticeStatus.done
        ? PracticeStatus.inProgress
        : PracticeStatus.done;
    context.read<EntriesBloc>().add(
          EntryUpdated(entry.copyWith(status: nextStatus)),
        );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return AppScaffold(
      currentRoute: AppRoutes.entryDetail,
      breadcrumb: 'Workspace > Practice Entries > Details',
      body: BlocBuilder<EntriesBloc, EntriesState>(
        builder: (context, state) {
          final entry = state.findById(entryId);

          if (entry == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.assignment_late_outlined,
                      size: 48,
                      color: palette.textHint,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Practice entry not found',
                      style: TextStyle(
                        color: palette.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PrimaryButton(
                      text: 'Back to entries',
                      isFullWidth: false,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop =
                  constraints.maxWidth >= AppSpacing.desktopBreakpoint;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top Back Bar & Quick Status Action
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton.icon(
                              onPressed: () => Navigator.of(context).pop(),
                              icon: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 14,
                                color: palette.primary,
                              ),
                              label: Text(
                                'Back to entries',
                                style: TextStyle(
                                  color: palette.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _toggleStatus(context, entry),
                              icon: Icon(
                                entry.status == PracticeStatus.done
                                    ? Icons.refresh_rounded
                                    : Icons.check_circle_outline_rounded,
                                size: 17,
                                color: palette.primary,
                              ),
                              label: Text(
                                entry.status == PracticeStatus.done
                                    ? 'Mark as In progress'
                                    : 'Mark as Done',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // Main Detail Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusLg),
                            border: Border.all(color: palette.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const SectionLabel('Practice record'),
                                        const SizedBox(height: AppSpacing.xs + 2),
                                        Text(
                                          entry.title,
                                          style: TextStyle(
                                            color: palette.textPrimary,
                                            fontSize: 24,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: -0.3,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  StatusBadge(status: entry.status),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xl),

                              // Key Metrics Grid
                              Wrap(
                                spacing: AppSpacing.md,
                                runSpacing: AppSpacing.md,
                                children: [
                                  _buildMetricBox(
                                    context,
                                    icon: Icons.calendar_month_outlined,
                                    label: 'Date',
                                    value: entry.formattedDate,
                                    width: isDesktop ? 210 : 160,
                                  ),
                                  _buildMetricBox(
                                    context,
                                    icon: Icons.schedule_rounded,
                                    label: 'Time logged',
                                    value: '${entry.hours} hours',
                                    width: isDesktop ? 210 : 160,
                                  ),
                                  _buildMetricBox(
                                    context,
                                    icon: Icons.psychology_outlined,
                                    label: 'Skills tagged',
                                    value: '${entry.skills.length} skills',
                                    width: isDesktop ? 210 : 160,
                                  ),
                                  _buildMetricBox(
                                    context,
                                    icon: Icons.tag_rounded,
                                    label: 'Record ID',
                                    value: entry.id,
                                    width: isDesktop ? 210 : 160,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              const Divider(height: 1),
                              const SizedBox(height: AppSpacing.xl),

                              // Full Description
                              SectionLabel(
                                'Work summary & notes',
                                color: palette.textSecondary,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                entry.description,
                                style: TextStyle(
                                  color: palette.textPrimary,
                                  fontSize: 15,
                                  height: 1.6,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xl),

                              // Skills Section
                              SectionLabel(
                                'Skills & competencies',
                                color: palette.textSecondary,
                              ),
                              const SizedBox(height: AppSpacing.sm + 2),
                              if (entry.skills.isEmpty)
                                Text(
                                  'No skills recorded for this entry.',
                                  style: TextStyle(
                                    color: palette.textSecondary,
                                    fontSize: 13,
                                  ),
                                )
                              else
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: entry.skills
                                      .map((skill) => SkillChip(label: skill))
                                      .toList(),
                                ),
                              const SizedBox(height: AppSpacing.xxl),
                              const Divider(height: 1),
                              const SizedBox(height: AppSpacing.lg),

                              // Footer Actions
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () =>
                                        _confirmDelete(context, entry),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: palette.danger,
                                      side: BorderSide(color: palette.danger),
                                    ),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 18,
                                    ),
                                    label: const Text('Delete'),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  PrimaryButton(
                                    text: 'Edit entry',
                                    isFullWidth: false,
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 18,
                                    ),
                                    onPressed: () {
                                      Navigator.of(context).pushNamed(
                                        AppRoutes.entryForm,
                                        arguments: entry,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildMetricBox(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required double width,
  }) {
    final palette = context.palette;

    return Container(
      width: width,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: palette.textSecondary),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: palette.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: palette.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
