import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_routes.dart';
import '../../core/services/analytics_service.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/validators/validators.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/environment_badge.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/section_label.dart';
import 'bloc/login_bloc.dart';
import 'bloc/login_event.dart';
import 'bloc/login_state.dart';
import 'data/auth_repository.dart';
import 'reset_password_dialog.dart';

/// Screen FR-2: Student login screen powered by [LoginBloc].
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin(BuildContext blocContext) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    blocContext.read<LoginBloc>().add(
          LoginSubmitted(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => LoginBloc(
        ctx.read<AuthRepository>(),
        ctx.read<AnalyticsService>(),
      ),
      child: Builder(
        builder: (blocContext) {
          final palette = blocContext.palette;
          final isDark = Theme.of(blocContext).brightness == Brightness.dark;
          final config = resolveAppConfig(blocContext);

          return BlocConsumer<LoginBloc, LoginState>(
            listener: (context, state) {
              if (state is LoginSuccess) {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                }
              } else if (state is LoginFailure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: palette.danger,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            builder: (context, state) {
              final isLoading = state is LoginLoading;

              return Scaffold(
                backgroundColor: palette.background,
                body: Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: palette.background,
                    gradient: RadialGradient(
                      center: const Alignment(0.0, -0.6),
                      radius: 1.0,
                      colors: [
                        isDark
                            ? const Color(0xFF1E293B)
                            : const Color(0xFFE2EDF5),
                        palette.background,
                      ],
                      stops: const [0.0, 0.85],
                    ),
                  ),
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // App Logo
                            const AppLogo(iconSize: 42, fontSize: 22),
                            if (config.showEnvBanner) ...[
                              const SizedBox(height: AppSpacing.md),
                              EnvironmentBadge(config: config, detailed: true),
                            ],
                            const SizedBox(height: AppSpacing.xl),

                            // Login Card
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.xl),
                              decoration: BoxDecoration(
                                color: palette.surface,
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.radiusLg),
                                border: Border.all(color: palette.border),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x0F000000),
                                    blurRadius: 20,
                                    offset: Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SectionLabel('Welcome back'),
                                    const SizedBox(height: AppSpacing.xs + 2),
                                    Text(
                                      'Log in to Practice Tracker',
                                      style: TextStyle(
                                        color: palette.textPrimary,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Continue building your professional practice record.',
                                      style: TextStyle(
                                        color: palette.textSecondary,
                                        fontSize: 13,
                                        height: 1.4,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.xl),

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
                                      hint: '••••••••',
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
                                    const SizedBox(height: AppSpacing.sm),

                                    // Forgot Password Link
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: isLoading
                                            ? null
                                            : () =>
                                                ResetPasswordDialog.show(context),
                                        style: TextButton.styleFrom(
                                          padding: EdgeInsets.zero,
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        child: Text(
                                          'Forgot password?',
                                          style: TextStyle(
                                            color: palette.primary,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.lg),

                                    // Log in button
                                    PrimaryButton(
                                      text: 'Log in',
                                      isLoading: isLoading,
                                      onPressed: isLoading
                                          ? null
                                          : () => _handleLogin(context),
                                    ),
                                    const SizedBox(height: AppSpacing.lg),

                                    // Sign up link
                                    Wrap(
                                      alignment: WrapAlignment.center,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          'New to Practice Tracker? ',
                                          style: TextStyle(
                                            color: palette.textSecondary,
                                            fontSize: 13,
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            Navigator.of(context)
                                                .pushNamed(AppRoutes.register);
                                          },
                                          child: Text(
                                            'Create an account',
                                            style: TextStyle(
                                              color: palette.primary,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              'Secure practice management for students',
                              style: TextStyle(
                                color: palette.textHint,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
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
}
