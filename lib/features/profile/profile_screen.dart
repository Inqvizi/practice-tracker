import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import '../../core/constants/app_routes.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/theme_cubit.dart';
import '../../core/validators/validators.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/environment_badge.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/section_label.dart';
import '../../core/widgets/user_avatar.dart';
import '../auth/bloc/auth_bloc.dart';
import '../auth/bloc/auth_event.dart';
import '../entries/bloc/entries_bloc.dart';
import '../entries/bloc/entries_event.dart';
import '../entries/bloc/entries_state.dart';
import 'bloc/profile_bloc.dart';
import 'bloc/profile_event.dart';
import 'bloc/profile_state.dart';

/// Screen FR-3 / FR-6: Student profile overview, local preferences, and security settings.
/// Driven by [ProfileBloc], [ThemeCubit], and [EntriesBloc] with persistence via [SharedPreferences].
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _personalFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _groupSpecialtyController;
  late final TextEditingController _emailController;

  late final TextEditingController _currentPasswordController;
  late final TextEditingController _newPasswordController;
  late final TextEditingController _confirmPasswordController;

  String? _syncedUserKey;
  String? _syncedAcademicGroup;
  int _lastPasswordChangedCount = 0;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _groupSpecialtyController = TextEditingController();
    _emailController = TextEditingController();

    _currentPasswordController = TextEditingController();
    _newPasswordController = TextEditingController();
    _confirmPasswordController = TextEditingController();

    final bloc = context.read<ProfileBloc>();
    _syncControllers(bloc.state);
    bloc.add(const ProfileLoadRequested());
  }

  void _syncControllers(ProfileState state) {
    final user = state.user;
    final nextUserKey = '${user?.uid}|${user?.displayName}|${user?.email}';
    if (_syncedUserKey != nextUserKey && user != null) {
      _syncedUserKey = nextUserKey;
      _firstNameController.text = user.firstName;
      _lastNameController.text = user.lastName;
      _emailController.text = user.email;
    }

    if (_syncedAcademicGroup != state.academicGroup) {
      _syncedAcademicGroup = state.academicGroup;
      _groupSpecialtyController.text = state.academicGroup;
    }

    if (state.passwordChangedCount > _lastPasswordChangedCount) {
      _lastPasswordChangedCount = state.passwordChangedCount;
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _groupSpecialtyController.dispose();
    _emailController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _pickImageFromComputer(
    BuildContext context,
    BuildContext dialogContext,
  ) async {
    try {
      final picker = ImagePicker();
      final XFile? picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 85,
      );

      if (picked != null) {
        final bytes = await picked.readAsBytes();
        if (context.mounted) {
          context.read<ProfileBloc>().add(
                ProfileLocalPhotoUploaded(bytes, fileName: picked.name),
              );
        }
        if (dialogContext.mounted) {
          Navigator.of(dialogContext).pop();
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to upload photo: $e'),
            backgroundColor: context.palette.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _showAvatarPicker(
    BuildContext context,
    ProfileState profileState,
  ) async {
    final customUrlController = TextEditingController();
    final pickerFormKey = GlobalKey<FormState>();
    String? selectedUrl = profileState.user?.photoUrl;

    const presets = [
      'https://api.dicebear.com/7.x/bottts/png?seed=Felix',
      'https://api.dicebear.com/7.x/bottts/png?seed=Aneka',
      'https://api.dicebear.com/7.x/bottts/png?seed=Zack',
      'https://api.dicebear.com/7.x/avataaars/png?seed=Felix',
      'https://api.dicebear.com/7.x/avataaars/png?seed=Aneka',
      'https://api.dicebear.com/7.x/avataaars/png?seed=Zack',
    ];

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final palette = dialogContext.palette;

        return StatefulBuilder(
          builder: (builderContext, setDialogState) {
            return AlertDialog(
              backgroundColor: palette.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              ),
              title: Text(
                'Change profile photo',
                style: TextStyle(
                  color: palette.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
              content: SizedBox(
                width: 460,
                child: SingleChildScrollView(
                  child: Form(
                    key: pickerFormKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '1. Upload an image file from your computer:',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                _pickImageFromComputer(context, dialogContext),
                            icon:
                                const Icon(Icons.upload_file_rounded, size: 20),
                            label: const Text(
                              'Choose file from computer (PNG / JPG)',
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              side:
                                  BorderSide(color: palette.primary, width: 1.5),
                              foregroundColor: palette.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.radiusMd),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: AppSpacing.lg),
                        const Divider(),
                        const SizedBox(height: AppSpacing.md),

                        Text(
                          '2. Or choose one of the preset avatars:',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: presets.map((url) {
                            final isSelected = selectedUrl == url;
                            return InkWell(
                              onTap: () {
                                setDialogState(() {
                                  selectedUrl = url;
                                  customUrlController.clear();
                                });
                              },
                              borderRadius: BorderRadius.circular(40),
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? palette.primary
                                        : Colors.transparent,
                                    width: 3,
                                  ),
                                ),
                                child: CircleAvatar(
                                  radius: 28,
                                  backgroundColor: palette.background,
                                  backgroundImage: NetworkImage(url),
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: AppSpacing.lg),
                        const Divider(),
                        const SizedBox(height: AppSpacing.md),

                        Text(
                          '3. Or enter a direct HTTPS image URL:',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs + 2),
                        TextFormField(
                          controller: customUrlController,
                          decoration: const InputDecoration(
                            hintText: 'https://example.com/avatar.png',
                            prefixIcon: Icon(Icons.link_rounded, size: 20),
                          ),
                          validator: (value) {
                            if (selectedUrl != null &&
                                selectedUrl!.isNotEmpty &&
                                (value == null || value.trim().isEmpty)) {
                              return null;
                            }
                            if (value == null || value.trim().isEmpty) {
                              return 'Select an avatar or enter a URL.';
                            }
                            if (!value.trim().startsWith('https://')) {
                              return 'URL must start with https://';
                            }
                            return null;
                          },
                          onChanged: (val) {
                            if (val.trim().isNotEmpty) {
                              setDialogState(() {
                                selectedUrl = val.trim();
                              });
                            }
                          },
                        ),
                        if (selectedUrl != null &&
                            selectedUrl!.startsWith('https://')) ...[
                          const SizedBox(height: AppSpacing.md),
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: palette.background,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusMd),
                              border: Border.all(color: palette.border),
                            ),
                            child: Row(
                              children: [
                                ClipOval(
                                  child: Image.network(
                                    selectedUrl!,
                                    width: 44,
                                    height: 44,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            Container(
                                      width: 44,
                                      height: 44,
                                      color: palette.danger
                                          .withValues(alpha: 0.12),
                                      child: Icon(
                                        Icons.broken_image_rounded,
                                        color: palette.danger,
                                        size: 22,
                                      ),
                                    ),
                                    loadingBuilder:
                                        (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return const SizedBox(
                                        width: 44,
                                        height: 44,
                                        child: Center(
                                          child: SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Text(
                                    'URL Image Preview (validating HTTPS)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: palette.textSecondary),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (customUrlController.text.trim().isNotEmpty) {
                      if (!(pickerFormKey.currentState?.validate() ?? false)) {
                        return;
                      }
                      selectedUrl = customUrlController.text.trim();
                    }
                    if (selectedUrl == null || selectedUrl!.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text(
                            'Please select an avatar, upload a file, or enter a URL.',
                          ),
                          backgroundColor: palette.danger,
                        ),
                      );
                      return;
                    }

                    final urlToSave = selectedUrl!;
                    Navigator.of(dialogContext).pop();
                    context
                        .read<ProfileBloc>()
                        .add(ProfilePhotoUrlUpdated(urlToSave));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                  child: const Text('Save preset / URL'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _onSavePersonalDetails() {
    if (!(_personalFormKey.currentState?.validate() ?? false)) return;
    context.read<ProfileBloc>().add(
          ProfileDetailsUpdated(
            firstName: _firstNameController.text.trim(),
            lastName: _lastNameController.text.trim(),
            academicGroup: _groupSpecialtyController.text.trim(),
          ),
        );
  }

  void _onChangePassword() {
    if (!(_passwordFormKey.currentState?.validate() ?? false)) return;
    context.read<ProfileBloc>().add(
          ProfilePasswordChanged(
            currentPassword: _currentPasswordController.text,
            newPassword: _newPasswordController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return AppScaffold(
      currentRoute: AppRoutes.profile,
      breadcrumb: 'Workspace > Profile',
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          _syncControllers(state);

          if (state.user != null) {
            context.read<AuthBloc>().add(AuthUserRefreshed(state.user));
          }

          final message = state.successMessage ?? state.errorMessage;
          if (message != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(message),
                backgroundColor: state.errorMessage != null
                    ? palette.danger
                    : palette.success,
                behavior: SnackBarBehavior.floating,
              ),
            );
            context.read<ProfileBloc>().add(const ProfileMessageCleared());
          }
        },
        builder: (context, state) {
          _syncControllers(state);

          return LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop =
                  constraints.maxWidth >= AppSpacing.desktopBreakpoint;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionLabel('Account', color: palette.textSecondary),
                        const SizedBox(height: AppSpacing.xs + 2),
                        Text(
                          'Profile & settings',
                          style: TextStyle(
                            color: palette.textPrimary,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Manage your student personal details, local preferences, and password security.',
                          style: TextStyle(
                            color: palette.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),

                        if (isDesktop)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 4,
                                child: _buildOverviewCard(context, state),
                              ),
                              const SizedBox(width: AppSpacing.xl),
                              Expanded(
                                flex: 6,
                                child: _buildSecurityAndSettingsCard(
                                  context,
                                  state,
                                ),
                              ),
                            ],
                          )
                        else
                          Column(
                            children: [
                              _buildOverviewCard(context, state),
                              const SizedBox(height: AppSpacing.xl),
                              _buildSecurityAndSettingsCard(context, state),
                            ],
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

  Widget _buildOverviewCard(BuildContext context, ProfileState state) {
    final palette = context.palette;
    final displayName = state.user?.effectiveDisplayName ??
        ('${_firstNameController.text} ${_lastNameController.text}'.trim());

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Profile overview',
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Your student profile & public avatar',
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          Tooltip(
            message: 'Click to change profile photo',
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => _showAvatarPicker(context, state),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: palette.primary, width: 2),
                      ),
                      child: ClipOval(
                        child: UserAvatar(
                          user: state.user,
                          radius: 48,
                          localImageBytes: state.localImageBytes,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Material(
                        color: palette.primary,
                        shape: const CircleBorder(),
                        elevation: 3,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Icon(
                            Icons.camera_alt_rounded,
                            color: Theme.of(context).colorScheme.onPrimary,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),

          TextButton.icon(
            onPressed: () => _showAvatarPicker(context, state),
            icon: const Icon(Icons.add_photo_alternate_outlined, size: 16),
            label: const Text('Change photo'),
            style: TextButton.styleFrom(
              foregroundColor: palette.primary,
              textStyle: const TextStyle(
                fontFamily: 'Roboto',
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          Text(
            displayName.isEmpty ? 'Student' : displayName,
            style: TextStyle(
              color: palette.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: palette.chipBackground,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            ),
            child: Text(
              state.academicGroup,
              style: TextStyle(
                color: palette.chipText,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.lg),

          AppTextField(
            label: 'Institutional Email',
            hint: _emailController.text,
            controller: _emailController,
            readOnly: true,
            prefixIcon: Icon(
              Icons.mail_outline_rounded,
              size: 19,
              color: palette.textSecondary,
            ),
            suffixIcon: Icon(
              Icons.lock_outline_rounded,
              size: 18,
              color: palette.textSecondary,
            ),
            helperText:
                'Email cannot be changed here. It is institutional and managed by the university.',
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityAndSettingsCard(
    BuildContext context,
    ProfileState state,
  ) {
    final palette = context.palette;
    final config = resolveAppConfig(context);

    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: palette.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Account & security',
            style: TextStyle(
              color: palette.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Update your personal details, local app settings, and password',
            style: TextStyle(
              color: palette.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Section 1: Personal Information
          Form(
            key: _personalFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('Personal information'),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: 'First name',
                        hint: 'e.g. John',
                        controller: _firstNameController,
                        enabled: !state.isSavingPersonal,
                        validator: (val) => Validators.requiredField(
                          val,
                          fieldName: 'First name',
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: AppTextField(
                        label: 'Last name',
                        hint: 'e.g. Doe',
                        controller: _lastNameController,
                        enabled: !state.isSavingPersonal,
                        validator: (val) => Validators.requiredField(
                          val,
                          fieldName: 'Last name',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Group / Specialty (stored locally)',
                  hint: 'e.g. PZ-32 · Software Engineering',
                  controller: _groupSpecialtyController,
                  enabled: !state.isSavingPersonal,
                ),
                const SizedBox(height: AppSpacing.lg),
                Align(
                  alignment: Alignment.centerRight,
                  child: PrimaryButton(
                    text: 'Save personal details',
                    isFullWidth: false,
                    isLoading: state.isSavingPersonal,
                    icon: const Icon(Icons.check_rounded, size: 18),
                    onPressed:
                        state.isSavingPersonal ? null : _onSavePersonalDetails,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.xl),

          // Section 2: Appearance & Local Preferences
          const SectionLabel('Appearance & Local Preferences'),
          const SizedBox(height: AppSpacing.sm),
          BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) {
              return SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Dark Mode',
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  'Saved locally via SharedPreferences across restarts',
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 12,
                  ),
                ),
                value: themeMode == ThemeMode.dark,
                onChanged: (enabled) => context
                    .read<ThemeCubit>()
                    .setTheme(enabled ? ThemeMode.dark : ThemeMode.light),
              );
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Practice Reminders',
              style: TextStyle(
                color: palette.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              'Daily log reminder preference stored locally per user',
              style: TextStyle(
                color: palette.textSecondary,
                fontSize: 12,
              ),
            ),
            value: state.notificationsEnabled,
            onChanged: (enabled) => context
                .read<ProfileBloc>()
                .add(ProfileNotificationsToggled(enabled)),
          ),
          const SizedBox(height: AppSpacing.sm),
          BlocBuilder<EntriesBloc, EntriesState>(
            builder: (context, entriesState) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Default Entries Layout',
                          style: TextStyle(
                            color: palette.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Preferred view for Practice Entries screen',
                          style: TextStyle(
                            color: palette.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SegmentedButton<EntriesViewMode>(
                    segments: const [
                      ButtonSegment(
                        value: EntriesViewMode.list,
                        label: Text('List'),
                        icon: Icon(Icons.view_list_rounded, size: 16),
                      ),
                      ButtonSegment(
                        value: EntriesViewMode.grid,
                        label: Text('Grid'),
                        icon: Icon(Icons.grid_view_rounded, size: 16),
                      ),
                    ],
                    selected: {entriesState.viewMode},
                    onSelectionChanged: (selection) {
                      context
                          .read<EntriesBloc>()
                          .add(EntriesViewModeChanged(selection.first));
                    },
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: AppSpacing.xl),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.xl),

          // Section 3: Change Password
          Form(
            key: _passwordFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('Change password'),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Current password',
                  hint: '••••••••',
                  controller: _currentPasswordController,
                  isPassword: true,
                  enabled: !state.isChangingPassword,
                  validator: (val) {
                    if (val == null || val.isEmpty) {
                      return 'Please enter your current password.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: 'New password',
                        hint: 'At least 8 characters',
                        controller: _newPasswordController,
                        isPassword: true,
                        enabled: !state.isChangingPassword,
                        validator: Validators.password,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: AppTextField(
                        label: 'Confirm new password',
                        hint: 'Repeat password',
                        controller: _confirmPasswordController,
                        isPassword: true,
                        enabled: !state.isChangingPassword,
                        validator: (val) => Validators.confirmPassword(
                          val,
                          _newPasswordController.text,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Align(
                  alignment: Alignment.centerRight,
                  child: PrimaryButton(
                    text: 'Update password',
                    isFullWidth: false,
                    isLoading: state.isChangingPassword,
                    icon: const Icon(Icons.lock_reset_rounded, size: 18),
                    onPressed:
                        state.isChangingPassword ? null : _onChangePassword,
                  ),
                ),
              ],
            ),
          ),

          // Section 4: Environment & Sentry Diagnostics (Visible in DEV or Debug Mode)
          if (config.showEnvBanner || kDebugMode) ...[
            const SizedBox(height: AppSpacing.xl),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.lg),
            SectionLabel(
              'Environment & Sentry Diagnostics',
              color: palette.danger,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Test real-time error tracking and telemetry integration with Sentry on Flutter Web.',
              style: TextStyle(
                fontSize: 13,
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: palette.background,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Environment: ${config.envName}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'App Title: ${config.appTitle}',
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Sentry Environment: ${config.sentryEnvironment}',
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Logging: ${config.enableLogging ? 'Enabled' : 'Disabled'}',
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: () async {
                try {
                  await Sentry.captureException(
                    Exception('Test error for Lab 4 (Sentry Web Integration)'),
                    stackTrace: StackTrace.current,
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text(
                        'Test error sent to Sentry successfully!',
                      ),
                      backgroundColor: palette.primary,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to send error to Sentry: $e'),
                      backgroundColor: palette.danger,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              icon: Icon(
                Icons.bug_report_rounded,
                color: palette.danger,
                size: 18,
              ),
              label: Text(
                'Send test error (Sentry)',
                style: TextStyle(
                  color: palette.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: palette.danger),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ],
      ),
    ),
    );
  }
}
