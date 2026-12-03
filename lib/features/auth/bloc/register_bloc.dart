import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/data/mock_data.dart';
import '../../../core/errors/auth_failure.dart';
import '../../../core/services/analytics_service.dart';
import '../../profile/data/user_profile_repository.dart';
import '../../profile/domain/user_profile.dart';
import '../data/auth_repository.dart';
import 'register_event.dart';
import 'register_state.dart';

/// BLoC managing new student account registration and cloud profile initialization.
class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  final AuthRepository _authRepository;
  final AnalyticsService _analytics;
  final UserProfileRepository? profileRepository;

  RegisterBloc(
    this._authRepository,
    this._analytics, {
    this.profileRepository,
  }) : super(const RegisterInitial()) {
    on<RegisterSubmitted>(_onRegisterSubmitted);
  }

  Future<void> _onRegisterSubmitted(
    RegisterSubmitted event,
    Emitter<RegisterState> emit,
  ) async {
    emit(const RegisterLoading());
    try {
      final user = await _authRepository.signUp(
        firstName: event.firstName,
        lastName: event.lastName,
        email: event.email,
        password: event.password,
      );
      if (user != null && profileRepository != null) {
        try {
          await profileRepository!.saveProfile(
            UserProfile(
              uid: user.uid,
              firstName: event.firstName.trim(),
              lastName: event.lastName.trim(),
              email: user.email,
              academicGroup: MockData.defaultAcademicGroup,
              photoUrl: user.photoUrl,
              notificationsEnabled: true,
            ),
          );
        } catch (_) {
          // Do not block registration if initial Firestore profile seed is deferred.
        }
      }
      await _analytics.logSignUp();
      emit(const RegisterSuccess());
    } on AuthFailure catch (e) {
      emit(RegisterFailure(e.message));
    } catch (_) {
      emit(const RegisterFailure('Failed to sign up. Please try again later.'));
    }
  }
}
