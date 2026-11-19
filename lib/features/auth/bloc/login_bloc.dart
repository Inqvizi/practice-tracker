import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/errors/auth_failure.dart';
import '../../../core/services/analytics_service.dart';
import '../data/auth_repository.dart';
import 'login_event.dart';
import 'login_state.dart';

/// BLoC managing email/password sign-in and password reset requests.
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final AuthRepository _authRepository;
  final AnalyticsService _analytics;

  LoginBloc(this._authRepository, this._analytics)
      : super(const LoginInitial()) {
    on<LoginSubmitted>(_onLoginSubmitted);
    on<PasswordResetSubmitted>(_onPasswordResetSubmitted);
  }

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(const LoginLoading());
    try {
      await _authRepository.signIn(
        email: event.email,
        password: event.password,
      );
      await _analytics.logLogin();
      emit(const LoginSuccess());
    } on AuthFailure catch (e) {
      emit(LoginFailure(e.message));
    } catch (_) {
      emit(
        const LoginFailure(
          'Failed to log in. Please check your connection or try again later.',
        ),
      );
    }
  }

  Future<void> _onPasswordResetSubmitted(
    PasswordResetSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(const LoginLoading());
    try {
      await _authRepository.sendPasswordReset(email: event.email);
    } catch (_) {
      // For security reasons, always emit a neutral success confirmation
      // to avoid revealing whether an account exists for the address.
    }
    await _analytics.logEvent('password_reset_requested');
    emit(const PasswordResetSuccess());
  }
}
