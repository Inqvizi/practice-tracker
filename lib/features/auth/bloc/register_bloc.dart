import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/errors/auth_failure.dart';
import '../../../core/services/analytics_service.dart';
import '../data/auth_repository.dart';
import 'register_event.dart';
import 'register_state.dart';

/// BLoC managing new student account registration and profile initialization.
class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  final AuthRepository _authRepository;
  final AnalyticsService _analytics;

  RegisterBloc(this._authRepository, this._analytics)
      : super(const RegisterInitial()) {
    on<RegisterSubmitted>(_onRegisterSubmitted);
  }

  Future<void> _onRegisterSubmitted(
    RegisterSubmitted event,
    Emitter<RegisterState> emit,
  ) async {
    emit(const RegisterLoading());
    try {
      await _authRepository.signUp(
        firstName: event.firstName,
        lastName: event.lastName,
        email: event.email,
        password: event.password,
      );
      await _analytics.logSignUp();
      emit(const RegisterSuccess());
    } on AuthFailure catch (e) {
      emit(RegisterFailure(e.message));
    } catch (_) {
      emit(const RegisterFailure('Failed to sign up. Please try again later.'));
    }
  }
}
