import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_palette.dart';
import '../dashboard/dashboard_screen.dart';
import 'bloc/auth_bloc.dart';
import 'bloc/auth_state.dart';
import 'login_screen.dart';

/// Authentication gate driven reactively by [AuthBloc].
/// Automatically transitions between loading splash, [DashboardScreen], and [LoginScreen].
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthInitial) {
          return Scaffold(
            backgroundColor: palette.background,
            body: Center(
              child: CircularProgressIndicator(
                color: palette.primary,
              ),
            ),
          );
        }

        if (state is AuthAuthenticated) {
          return const DashboardScreen();
        }

        return const LoginScreen();
      },
    );
  }
}
