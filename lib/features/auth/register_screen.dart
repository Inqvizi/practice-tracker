import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_routes.dart';
import '../../core/services/analytics_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/validators/validators.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/section_label.dart';
import 'bloc/register_bloc.dart';
import 'bloc/register_event.dart';
import 'bloc/register_state.dart';
import 'data/auth_repository.dart';
import '../profile/data/user_profile_repository.dart';

/// Screen FR-1: Student registration screen powered by [RegisterBloc].
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegister(BuildContext blocContext) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    blocContext.read<RegisterBloc>().add(
          RegisterSubmitted(
            firstName: _firstNameController.text.trim(),
            lastName: _lastNameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => RegisterBloc(
        ctx.read<AuthRepository>(),
        ctx.read<AnalyticsService>(),
        profileRepository: ctx.read<UserProfileRepository>(),
      ),
      child: BlocConsumer<RegisterBloc, RegisterState>(
        listener: (context, state) {
          if (state is RegisterSuccess) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          } else if (state is RegisterFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: context.palette.danger,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, state) {
          final palette = context.palette;
          final isLoading = state is RegisterLoading;

          return Scaffold(
            backgroundColor: palette.background,
            body: LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop =
                    constraints.maxWidth >= AppSpacing.desktopBreakpoint;

                return Row(
                  children: [
                    // Left Hero Banner (Desktop only)
                    if (isDesktop)
                      Expanded(
                        flex: 45,
                        child: _HeroBannerPanel(),
                      ),

                    // Right Form Container
                    Expanded(
                      flex: isDesktop ? 55 : 100,
                      child: Container(
                        color: palette.surfaceMuted,
                        height: double.infinity,
                        child: Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xl,
                              vertical: AppSpacing.xxl,
                            ),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: AppSpacing.cardMaxWidth,
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (!isDesktop) ...[
                                      const Center(
                                        child: AppLogo(iconSize: 38, fontSize: 20),
                                      ),
                                      const SizedBox(height: AppSpacing.xl),
                                    ],

                                    const SectionLabel('Create account'),
                                    const SizedBox(height: AppSpacing.xs + 2),
                                    Text(
                                      'Start tracking your practice',
                                      style: TextStyle(
                                        color: palette.textPrimary,
                                        fontSize: 26,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.4,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Set up your student account in just a minute.',
                                      style: TextStyle(
                                        color: palette.textSecondary,
                                        fontSize: 14,
                                        height: 1.4,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.xl),

                                    // Name Row
                                    Row(
                                      children: [
                                        Expanded(
                                          child: AppTextField(
                                            label: 'First name',
                                            hint: 'e.g. John',
                                            controller: _firstNameController,
                                            enabled: !isLoading,
                                            validator: (val) =>
                                                Validators.requiredField(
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
                                            enabled: !isLoading,
                                            validator: (val) =>
                                                Validators.requiredField(
                                              val,
                                              fieldName: 'Last name',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.lg),

                                    // Email
                                    AppTextField(
                                      label: 'Email address',
                                      hint: 'student@university.edu',
                                      controller: _emailController,
                                      keyboardType: TextInputType.emailAddress,
                                      enabled: !isLoading,
                                      prefixIcon: Icon(
                                        Icons.mail_outline_rounded,
                                        size: 19,
                                        color: palette.textSecondary,
                                      ),
                                      validator: Validators.email,
                                    ),
                                    const SizedBox(height: AppSpacing.lg),

                                    // Password
                                    AppTextField(
                                      label: 'Password',
                                      hint: 'At least 8 characters',
                                      controller: _passwordController,
                                      isPassword: true,
                                      enabled: !isLoading,
                                      prefixIcon: Icon(
                                        Icons.lock_outline_rounded,
                                        size: 19,
                                        color: palette.textSecondary,
                                      ),
                                      validator: Validators.password,
                                    ),
                                    const SizedBox(height: AppSpacing.lg),

                                    // Confirm Password
                                    AppTextField(
                                      label: 'Confirm password',
                                      hint: 'Repeat your password',
                                      controller: _confirmPasswordController,
                                      isPassword: true,
                                      enabled: !isLoading,
                                      prefixIcon: Icon(
                                        Icons.lock_reset_rounded,
                                        size: 19,
                                        color: palette.textSecondary,
                                      ),
                                      validator: (val) =>
                                          Validators.confirmPassword(
                                        val,
                                        _passwordController.text,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.xl),

                                    // Sign Up Button
                                    PrimaryButton(
                                      text: 'Sign up',
                                      isLoading: isLoading,
                                      onPressed: isLoading
                                          ? null
                                          : () => _handleRegister(context),
                                    ),
                                    const SizedBox(height: AppSpacing.lg),

                                    // Back to Login Link
                                    Center(
                                      child: Wrap(
                                        alignment: WrapAlignment.center,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            'Already have an account? ',
                                            style: TextStyle(
                                              color: palette.textSecondary,
                                              fontSize: 13,
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: () {
                                              if (Navigator.of(context)
                                                  .canPop()) {
                                                Navigator.of(context).pop();
                                              } else {
                                                Navigator.of(context)
                                                    .pushReplacementNamed(
                                                  AppRoutes.login,
                                                );
                                              }
                                            },
                                            child: Text(
                                              'Log in',
                                              style: TextStyle(
                                                color: palette.primary,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// Left Hero Banner panel shown on wider viewports.
class _HeroBannerPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryDark,
            AppColors.primaryLight,
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -60,
            bottom: -50,
            child: Transform.rotate(
              angle: 18 * math.pi / 180,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(48),
                ),
              ),
            ),
          ),
          Positioned(
            right: 40,
            bottom: 80,
            child: Transform.rotate(
              angle: 32 * math.pi / 180,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppLogo(inverted: true, iconSize: 42, fontSize: 22),
                const Spacer(),
                const SectionLabel(
                  'Build your professional story',
                  color: AppColors.sidebarActive,
                  fontSize: 12,
                ),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'Every hour of practice moves you forward.',
                  style: TextStyle(
                    color: AppColors.textLight,
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'Capture your work, reflect on your growth, and create a clear record of your internship journey.',
                  style: TextStyle(
                    color: Color(0xFFD6E3ED),
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Container(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.15),
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusSm),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.auto_awesome_rounded,
                          color: AppColors.textLight,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Track meaningful progress',
                            style: TextStyle(
                              color: AppColors.textLight,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Hours, skills, tasks, and milestones in one place.',
                            style: TextStyle(
                              color: Color(0xFFC7D7E3),
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Spacer(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
