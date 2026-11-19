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

/// Screen FR-5 Read + FR-7: Practice entries log built with [CustomScrollView],
/// [SliverList], and [SliverGrid], supporting live search, multi-criteria filtering,
/// sorting, and persisted List/Grid layout switching via [EntriesBloc].
class EntriesScreen extends StatefulWidget {
  const EntriesScreen({super.key});

  @override
  State<EntriesScreen> createState() => _EntriesScreenState();
}

class _EntriesScreenState extends State<EntriesScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final currentQuery = context.read<EntriesBloc>().state.searchQuery;
    if (currentQuery.isNotEmpty) {
      _searchController.text = currentQuery;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatDateRange(DateTimeRange range) {
    String fmt(DateTime dt) =>
        '${dt.month.toString().padLeft(2, '0')}/${dt.day.toString().padLeft(2, '0')}/${dt.year}';
    return '${fmt(range.start)} – ${fmt(range.end)}';
  }

  Future<void> _pickDateRange(
      BuildContext context, DateTimeRange? current) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2026, 12, 31),
      initialDateRange: current,
    );
    if (picked != null && context.mounted) {
      context.read<EntriesBloc>().add(EntriesDateRangeChanged(picked));
    }
  }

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
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return AppScaffold(
      currentRoute: AppRoutes.entries,
      breadcrumb: 'Workspace > Practice Entries',
      body: BlocConsumer<EntriesBloc, EntriesState>(
        listener: (context, state) {
          if (state.searchQuery.isEmpty && _searchController.text.isNotEmpty) {
            _searchController.clear();
          }

          final message = state.actionMessage ?? state.errorMessage;
          if (message != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(message),
                backgroundColor: state.errorMessage != null
                    ? palette.danger
                    : palette.primary,
                behavior: SnackBarBehavior.floating,
              ),
            );
            context.read<EntriesBloc>().add(const EntriesMessageCleared());
          }
        },
        builder: (context, state) {
          final filtered = state.filteredEntries;

          return LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop =
                  constraints.maxWidth >= AppSpacing.desktopBreakpoint;
              final horizontalPadding =
                  isDesktop ? AppSpacing.xl : AppSpacing.md;
              final contentWidth =
                  (constraints.maxWidth - horizontalPadding * 2)
                      .clamp(0.0, 1200.0);
              final centerPadding =
                  (constraints.maxWidth - contentWidth) / 2;

              return CustomScrollView(
                slivers: [
                  // Header Sliver
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      centerPadding,
                      AppSpacing.xl,
                      centerPadding,
                      AppSpacing.lg,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: _buildHeader(context, state, filtered),
                    ),
                  ),

                  // Filters, Sorting & View Switcher Sliver
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      centerPadding,
                      0,
                      centerPadding,
                      AppSpacing.lg,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: _buildFilterCard(context, state, isDesktop),
                    ),
                  ),

                  // Body Slivers
                  if (state.status == EntriesStatus.loading &&
                      state.entries.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: CircularProgressIndicator(color: palette.primary),
                      ),
                    )
                  else if (filtered.isEmpty)
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        centerPadding,
                        0,
                        centerPadding,
                        AppSpacing.xl,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: _buildEmptyState(context, state),
                      ),
                    )
                  else if (state.viewMode == EntriesViewMode.grid)
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        centerPadding,
                        0,
                        centerPadding,
                        AppSpacing.xxl,
                      ),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 420,
                          mainAxisExtent: 255,
                          crossAxisSpacing: AppSpacing.md,
                          mainAxisSpacing: AppSpacing.md,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) =>
                              _buildGridCard(context, filtered[index]),
                          childCount: filtered.length,
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        centerPadding,
                        0,
                        centerPadding,
                        AppSpacing.xxl,
                      ),
                      sliver: SliverList.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm + 4),
                        itemBuilder: (context, index) => _buildListEntryCard(
                          context,
                          filtered[index],
                          isDesktop,
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    EntriesState state,
    List<PracticeEntry> filtered,
  ) {
    final palette = context.palette;
    final countSummary = state.hasActiveFilters
        ? 'Showing ${filtered.length} of ${state.entries.length} entries · ${state.filteredTotalHours.toStringAsFixed(1)} hrs'
        : '${state.entries.length} entries · ${state.totalHours.toStringAsFixed(1)} total hours recorded';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionLabel('Practice log', color: palette.textSecondary),
              const SizedBox(height: AppSpacing.xs + 2),
              Text(
                'Practice entries',
                style: TextStyle(
                  color: palette.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                countSummary,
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
          text: 'Add entry',
          isFullWidth: false,
          icon: const Icon(Icons.add_rounded, size: 18),
          onPressed: () {
            Navigator.of(context).pushNamed(AppRoutes.entryForm);
          },
        ),
      ],
    );
  }

  Widget _buildFilterCard(
    BuildContext context,
    EntriesState state,
    bool isDesktop,
  ) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Search Field
              SizedBox(
                width: isDesktop ? 280 : double.infinity,
                height: 44,
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => context
                      .read<EntriesBloc>()
                      .add(EntriesSearchChanged(val)),
                  decoration: InputDecoration(
                    hintText: 'Search tasks, skills, description…',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 19,
                      color: palette.textSecondary,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    suffixIcon: state.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              context
                                  .read<EntriesBloc>()
                                  .add(const EntriesSearchChanged(''));
                            },
                          )
                        : null,
                  ),
                ),
              ),

              // Status Dropdown
              Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: palette.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: state.statusFilter,
                    dropdownColor: palette.surface,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                    items: const [
                      DropdownMenuItem(value: 'All', child: Text('All statuses')),
                      DropdownMenuItem(value: 'Done', child: Text('Done')),
                      DropdownMenuItem(
                        value: 'In progress',
                        child: Text('In progress'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        context
                            .read<EntriesBloc>()
                            .add(EntriesStatusFilterChanged(val));
                      }
                    },
                  ),
                ),
              ),

              // Sort Dropdown
              Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: palette.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<EntriesSortOrder>(
                    value: state.sortOrder,
                    dropdownColor: palette.surface,
                    icon: const Icon(Icons.sort_rounded, size: 18),
                    items: EntriesSortOrder.values
                        .map(
                          (order) => DropdownMenuItem(
                            value: order,
                            child: Text(order.label),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        context
                            .read<EntriesBloc>()
                            .add(EntriesSortOrderChanged(val));
                      }
                    },
                  ),
                ),
              ),

              // Interactive Date Range Picker
              InkWell(
                onTap: () => _pickDateRange(context, state.dateRange),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: state.dateRange != null
                        ? palette.sidebarActive
                        : palette.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(
                      color: state.dateRange != null
                          ? palette.primary
                          : palette.border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 16,
                        color: state.dateRange != null
                            ? palette.primary
                            : palette.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        state.dateRange != null
                            ? _formatDateRange(state.dateRange!)
                            : 'Filter by dates',
                        style: TextStyle(
                          color: state.dateRange != null
                              ? palette.primary
                              : palette.textSecondary,
                          fontSize: 13,
                          fontWeight: state.dateRange != null
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                      if (state.dateRange != null) ...[
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () => context
                              .read<EntriesBloc>()
                              .add(const EntriesDateRangeChanged(null)),
                          child: Icon(
                            Icons.close_rounded,
                            size: 16,
                            color: palette.primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // View Mode Toggle (List / Grid)
              Container(
                height: 44,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: palette.background,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: palette.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildViewModeButton(
                      context,
                      icon: Icons.view_list_rounded,
                      tooltip: 'List view',
                      selected: state.viewMode == EntriesViewMode.list,
                      onTap: () => context.read<EntriesBloc>().add(
                            const EntriesViewModeChanged(EntriesViewMode.list),
                          ),
                    ),
                    const SizedBox(width: 4),
                    _buildViewModeButton(
                      context,
                      icon: Icons.grid_view_rounded,
                      tooltip: 'Grid view',
                      selected: state.viewMode == EntriesViewMode.grid,
                      onTap: () => context.read<EntriesBloc>().add(
                            const EntriesViewModeChanged(EntriesViewMode.grid),
                          ),
                    ),
                  ],
                ),
              ),

              if (state.hasActiveFilters)
                TextButton.icon(
                  onPressed: () {
                    _searchController.clear();
                    context
                        .read<EntriesBloc>()
                        .add(const EntriesFiltersCleared());
                  },
                  icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
                  label: const Text('Reset filters'),
                ),
            ],
          ),

          // Skill Tag Filter Bar
          if (state.allSkills.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Skills:',
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SkillChip(
                  label: 'All skills',
                  selected: state.selectedSkill == null,
                  onTap: () => context
                      .read<EntriesBloc>()
                      .add(const EntriesSkillFilterChanged(null)),
                ),
                ...state.allSkills.map(
                  (skill) => SkillChip(
                    label: skill,
                    selected: state.selectedSkill == skill,
                    onTap: () {
                      final next =
                          state.selectedSkill == skill ? null : skill;
                      context
                          .read<EntriesBloc>()
                          .add(EntriesSkillFilterChanged(next));
                    },
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildViewModeButton(
    BuildContext context, {
    required IconData icon,
    required String tooltip,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final palette = context.palette;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: Container(
          width: 36,
          height: 34,
          decoration: BoxDecoration(
            color: selected ? palette.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            border: selected ? Border.all(color: palette.border) : null,
          ),
          child: Icon(
            icon,
            size: 18,
            color: selected ? palette.primary : palette.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, EntriesState state) {
    final palette = context.palette;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 48,
            color: palette.textHint,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'No practice entries found',
            style: TextStyle(
              color: palette.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Try clearing search keywords, skill tags, or status filters.',
            style: TextStyle(
              color: palette.textSecondary,
              fontSize: 13,
            ),
          ),
          if (state.hasActiveFilters) ...[
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(
              onPressed: () {
                _searchController.clear();
                context.read<EntriesBloc>().add(const EntriesFiltersCleared());
              },
              child: const Text('Reset all filters'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildListEntryCard(
    BuildContext context,
    PracticeEntry entry,
    bool isDesktop,
  ) {
    final palette = context.palette;

    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: palette.border),
      ),
      child: InkWell(
        onTap: () {
          Navigator.of(context).pushNamed(
            AppRoutes.entryDetail,
            arguments: entry.id,
          );
        },
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isDesktop) ...[
                Container(
                  width: 108,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: palette.background,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Text(
                    entry.formattedDate,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: palette.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            entry.title,
                            style: TextStyle(
                              color: palette.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        StatusBadge(status: entry.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      entry.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.textSecondary,
                        fontSize: 13,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (!isDesktop)
                          Text(
                            entry.formattedDate,
                            style: TextStyle(
                              color: palette.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: palette.surfaceMuted,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusSm),
                            border: Border.all(color: palette.border),
                          ),
                          child: Text(
                            '${entry.hours} hrs',
                            style: TextStyle(
                              color: palette.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        ...entry.skills.map((s) => SkillChip(label: s)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: palette.textSecondary,
                    ),
                    tooltip: 'Edit entry',
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        AppRoutes.entryForm,
                        arguments: entry,
                      );
                    },
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: palette.danger,
                    ),
                    tooltip: 'Delete entry',
                    onPressed: () => _confirmDelete(context, entry),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridCard(BuildContext context, PracticeEntry entry) {
    final palette = context.palette;

    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: palette.border),
      ),
      child: InkWell(
        onTap: () {
          Navigator.of(context).pushNamed(
            AppRoutes.entryDetail,
            arguments: entry.id,
          );
        },
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: palette.background,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                    child: Text(
                      entry.formattedDate,
                      style: TextStyle(
                        color: palette.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  StatusBadge(status: entry.status),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                entry.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: palette.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Text(
                  entry.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (entry.skills.isNotEmpty)
                SizedBox(
                  height: 26,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: entry.skills.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (_, idx) => SkillChip(label: entry.skills[idx]),
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              const Divider(height: 1),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${entry.hours} hrs logged',
                    style: TextStyle(
                      color: palette.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: palette.textSecondary,
                        ),
                        tooltip: 'Edit',
                        onPressed: () {
                          Navigator.of(context).pushNamed(
                            AppRoutes.entryForm,
                            arguments: entry,
                          );
                        },
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: palette.danger,
                        ),
                        tooltip: 'Delete',
                        onPressed: () => _confirmDelete(context, entry),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
