import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_routes.dart';
import '../../core/models/practice_entry.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/section_label.dart';
import '../../core/widgets/skill_chip.dart';
import 'bloc/create_entry_bloc.dart';
import 'bloc/create_entry_event.dart';
import 'bloc/create_entry_state.dart';
import 'bloc/entries_bloc.dart';
import 'bloc/entries_event.dart';
import 'bloc/update_entry_bloc.dart';
import 'bloc/update_entry_event.dart';
import 'bloc/update_entry_state.dart';
import 'data/entries_repository.dart';

/// Screen FR-5 Create/Update: Interactive editor form for practice diary entries.
/// Delegates creation to [CreateEntryBloc] and updates to [UpdateEntryBloc].
class EntryFormScreen extends StatefulWidget {
  final PracticeEntry? initialEntry;

  const EntryFormScreen({
    super.key,
    this.initialEntry,
  });

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late DateTime _selectedDate;
  late final TextEditingController _dateController;
  late final TextEditingController _hoursController;
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _newSkillController;

  late PracticeStatus _status;
  late final List<String> _skills;

  static const _suggestedSkills = [
    'Flutter',
    'Dart',
    'BLoC',
    'REST API',
    'Firebase',
    'SQL',
    'Unit Testing',
  ];

  bool get _isEditing => widget.initialEntry != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialEntry;
    if (initial != null) {
      _selectedDate = initial.date;
      _hoursController =
          TextEditingController(text: initial.hours.toString());
      _titleController = TextEditingController(text: initial.title);
      _descriptionController =
          TextEditingController(text: initial.description);
      _status = initial.status;
      _skills = List<String>.from(initial.skills);
    } else {
      _selectedDate = DateTime.now();
      _hoursController = TextEditingController();
      _titleController = TextEditingController();
      _descriptionController = TextEditingController();
      _status = PracticeStatus.inProgress;
      _skills = <String>[];
    }

    _dateController =
        TextEditingController(text: _formatDate(_selectedDate));
    _newSkillController = TextEditingController();
  }

  @override
  void dispose() {
    _dateController.dispose();
    _hoursController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _newSkillController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2026, 12, 31),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = _formatDate(picked);
      });
    }
  }

  void _addSkill([String? preset]) {
    final text = (preset ?? _newSkillController.text).trim();
    if (text.isNotEmpty && !_skills.contains(text)) {
      setState(() {
        _skills.add(text);
        if (preset == null) {
          _newSkillController.clear();
        }
      });
    }
  }

  void _removeSkill(String skill) {
    setState(() {
      _skills.remove(skill);
    });
  }

  void _saveEntry(BuildContext blocContext) {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final parsedHours = double.parse(_hoursController.text.trim());
    final entry = PracticeEntry(
      id: widget.initialEntry?.id ?? '',
      date: _selectedDate,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      hours: parsedHours,
      skills: List<String>.from(_skills),
      status: _status,
    );

    if (_isEditing) {
      blocContext.read<UpdateEntryBloc>().add(UpdateEntrySubmitted(entry));
    } else {
      blocContext.read<CreateEntryBloc>().add(CreateEntrySubmitted(entry));
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return MultiBlocProvider(
      providers: [
        BlocProvider<CreateEntryBloc>(
          create: (ctx) => CreateEntryBloc(ctx.read<EntriesRepository>()),
        ),
        BlocProvider<UpdateEntryBloc>(
          create: (ctx) => UpdateEntryBloc(ctx.read<EntriesRepository>()),
        ),
      ],
      child: Builder(
        builder: (blocContext) {
          return MultiBlocListener(
            listeners: [
              BlocListener<CreateEntryBloc, CreateEntryState>(
                listener: (context, state) {
                  if (state is CreateEntrySuccess) {
                    context.read<EntriesBloc>().add(const EntriesLoadRequested());
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text(
                          'Practice entry saved to Cloud Firestore.',
                        ),
                        backgroundColor: palette.primary,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    Navigator.of(context).pop();
                  } else if (state is CreateEntryFailure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message),
                        backgroundColor: palette.danger,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
              ),
              BlocListener<UpdateEntryBloc, UpdateEntryState>(
                listener: (context, state) {
                  if (state is UpdateEntrySuccess) {
                    context.read<EntriesBloc>().add(const EntriesLoadRequested());
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text(
                          'Practice entry updated in Cloud Firestore.',
                        ),
                        backgroundColor: palette.primary,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    Navigator.of(context).pop();
                  } else if (state is UpdateEntryFailure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message),
                        backgroundColor: palette.danger,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
              ),
            ],
            child: BlocBuilder<CreateEntryBloc, CreateEntryState>(
              builder: (context, createState) {
                return BlocBuilder<UpdateEntryBloc, UpdateEntryState>(
                  builder: (context, updateState) {
                    final isSubmitting = createState is CreateEntrySubmitting ||
                        updateState is UpdateEntrySubmitting;

                    return AppScaffold(
                      currentRoute: AppRoutes.entryForm,
                      breadcrumb: _isEditing
                          ? 'Workspace > Practice Entries > Edit entry'
                          : 'Workspace > Practice Entries > New entry',
                      body: LayoutBuilder(
                        builder: (context, constraints) {
                          final isDesktop = constraints.maxWidth >=
                              AppSpacing.desktopBreakpoint;

                          return SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xl,
                              vertical: AppSpacing.lg,
                            ),
                            child: Center(
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 1000),
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Back Button & Status Badge
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          TextButton.icon(
                                            onPressed: isSubmitting
                                                ? null
                                                : () => Navigator.of(context)
                                                    .pop(),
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
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: AppSpacing.sm + 2,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: palette.surfaceMuted,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                AppSpacing.radiusXl,
                                              ),
                                              border: Border.all(
                                                color: palette.border,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.cloud_done_outlined,
                                                  size: 14,
                                                  color: palette.success,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  _isEditing
                                                      ? 'Editing record'
                                                      : 'Cloud Firestore sync',
                                                  style: TextStyle(
                                                    color:
                                                        palette.textSecondary,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.md),

                                      SectionLabel(
                                        _isEditing
                                            ? 'Update practice log'
                                            : 'New practice log',
                                      ),
                                      const SizedBox(
                                          height: AppSpacing.xs + 2),
                                      Text(
                                        _isEditing
                                            ? 'Edit practice entry'
                                            : 'Add practice entry',
                                        style: TextStyle(
                                          color: palette.textPrimary,
                                          fontSize: 28,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: -0.4,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Fields marked with an asterisk are required.',
                                        style: TextStyle(
                                          color: palette.textSecondary,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.lg),

                                      // Form Content Card
                                      Container(
                                        padding:
                                            const EdgeInsets.all(AppSpacing.xl),
                                        decoration: BoxDecoration(
                                          color: palette.surface,
                                          borderRadius: BorderRadius.circular(
                                            AppSpacing.radiusLg,
                                          ),
                                          border: Border.all(
                                            color: palette.border,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            if (isDesktop)
                                              Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Expanded(
                                                    flex: 5,
                                                    child:
                                                        _buildLogDetailsColumn(
                                                      context,
                                                    ),
                                                  ),
                                                  const SizedBox(
                                                    width: AppSpacing.xxl,
                                                  ),
                                                  Expanded(
                                                    flex: 6,
                                                    child:
                                                        _buildActivityColumn(
                                                      context,
                                                    ),
                                                  ),
                                                ],
                                              )
                                            else ...[
                                              _buildLogDetailsColumn(context),
                                              const SizedBox(
                                                height: AppSpacing.xl,
                                              ),
                                              const Divider(height: 1),
                                              const SizedBox(
                                                height: AppSpacing.xl,
                                              ),
                                              _buildActivityColumn(context),
                                            ],

                                            const SizedBox(
                                              height: AppSpacing.lg,
                                            ),
                                            const Divider(height: 1),
                                            const SizedBox(
                                              height: AppSpacing.md,
                                            ),

                                            // Footer Actions
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                TextButton(
                                                  onPressed: isSubmitting
                                                      ? null
                                                      : () =>
                                                          Navigator.of(context)
                                                              .pop(),
                                                  child: Text(
                                                    'Cancel',
                                                    style: TextStyle(
                                                      color:
                                                          palette.textSecondary,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: AppSpacing.md,
                                                ),
                                                PrimaryButton(
                                                  text: _isEditing
                                                      ? 'Update entry'
                                                      : 'Save entry',
                                                  isFullWidth: false,
                                                  isLoading: isSubmitting,
                                                  icon: const Icon(
                                                    Icons.check_rounded,
                                                    size: 18,
                                                  ),
                                                  onPressed: isSubmitting
                                                      ? null
                                                      : () => _saveEntry(
                                                          blocContext),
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
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildLogDetailsColumn(BuildContext context) {
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Log details'),
        const SizedBox(height: AppSpacing.lg),

        // Date Field
        GestureDetector(
          onTap: _pickDate,
          child: AbsorbPointer(
            child: AppTextField(
              label: 'Date *',
              hint: 'Select date',
              controller: _dateController,
              prefixIcon: Icon(
                Icons.calendar_month_outlined,
                size: 19,
                color: palette.textSecondary,
              ),
              validator: (val) =>
                  (val == null || val.trim().isEmpty) ? 'Date is required' : null,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Hours Spent Field
        AppTextField(
          label: 'Hours spent *',
          hint: 'e.g. 3.5',
          controller: _hoursController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          suffixIcon: Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              widthFactor: 0.0,
              child: Text(
                'hours',
                style: TextStyle(
                  color: palette.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          validator: (val) {
            if (val == null || val.trim().isEmpty) {
              return 'Hours are required';
            }
            final parsed = double.tryParse(val.trim());
            if (parsed == null || parsed <= 0 || parsed > 24) {
              return 'Enter valid hours (0.5 – 24)';
            }
            return null;
          },
        ),
        const SizedBox(height: AppSpacing.lg),

        // Status Segment Toggle
        Text(
          'Status *',
          style: TextStyle(
            color: palette.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: palette.background,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildSegmentButton(
                  context,
                  title: 'In progress',
                  selected: _status == PracticeStatus.inProgress,
                  onTap: () =>
                      setState(() => _status = PracticeStatus.inProgress),
                ),
              ),
              Expanded(
                child: _buildSegmentButton(
                  context,
                  title: 'Done',
                  selected: _status == PracticeStatus.done,
                  onTap: () => setState(() => _status = PracticeStatus.done),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSegmentButton(
    BuildContext context, {
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final palette = context.palette;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? palette.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: selected ? palette.primary : palette.textSecondary,
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActivityColumn(BuildContext context) {
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Activity'),
        const SizedBox(height: AppSpacing.lg),

        // Task Title
        AppTextField(
          label: 'Task title *',
          hint: 'e.g. Implemented BLoC authentication flow',
          controller: _titleController,
          validator: (val) =>
              (val == null || val.trim().isEmpty) ? 'Title is required' : null,
        ),
        const SizedBox(height: AppSpacing.lg),

        // Task Description
        AppTextField(
          label: 'Task description *',
          hint: 'Summarize work completed, tools used, and issues resolved…',
          controller: _descriptionController,
          maxLines: 4,
          helperText: '${_descriptionController.text.length} / 500 characters',
          onChanged: (_) => setState(() {}),
          validator: (val) => (val == null || val.trim().isEmpty)
              ? 'Description is required'
              : null,
        ),
        const SizedBox(height: AppSpacing.lg),

        // Skills Gained
        Text(
          'Skills gained',
          style: TextStyle(
            color: palette.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),

        if (_skills.isNotEmpty) ...[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _skills
                .map((skill) => SkillChip(
                      label: skill,
                      onDeleted: () => _removeSkill(skill),
                    ))
                .toList(),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],

        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 42,
                child: TextField(
                  controller: _newSkillController,
                  onSubmitted: (_) => _addSkill(),
                  decoration: const InputDecoration(
                    hintText: 'Type a skill and press Enter',
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            PrimaryButton(
              text: 'Add',
              isFullWidth: false,
              height: 42,
              icon: const Icon(Icons.add_rounded, size: 16),
              onPressed: _addSkill,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _suggestedSkills
              .where((s) => !_skills.contains(s))
              .map(
                (skill) => ActionChip(
                  label: Text(
                    '+ $skill',
                    style: TextStyle(
                      fontSize: 11,
                      color: palette.textSecondary,
                    ),
                  ),
                  backgroundColor: palette.surfaceMuted,
                  side: BorderSide(color: palette.border),
                  onPressed: () => _addSkill(skill),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
