import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/data/mock_data.dart';
import '../../../core/errors/auth_failure.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/avatar_service.dart';
import '../../../core/services/local_storage_service.dart';
import '../../auth/data/auth_repository.dart';
import 'profile_event.dart';
import 'profile_state.dart';

/// BLoC managing student profile loading, updates, avatar changes,
/// password changes, and persisted local preferences.
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final AuthRepository _authRepository;
  final LocalStorageService _storage;
  final AnalyticsService _analytics;

  ProfileBloc(this._authRepository, this._storage, this._analytics)
      : super(const ProfileState()) {
    on<ProfileLoadRequested>(_onLoadRequested);
    on<ProfileDetailsUpdated>(_onDetailsUpdated);
    on<ProfilePhotoUrlUpdated>(_onPhotoUrlUpdated);
    on<ProfileLocalPhotoUploaded>(_onLocalPhotoUploaded);
    on<ProfilePasswordChanged>(_onPasswordChanged);
    on<ProfileNotificationsToggled>(_onNotificationsToggled);
    on<ProfileMessageCleared>(_onMessageCleared);
  }

  Future<void> _onLoadRequested(
    ProfileLoadRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.loading, clearMessages: true));
    final user = _authRepository.currentUser;
    if (user == null) {
      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          clearUser: true,
          clearLocalImage: true,
          academicGroup: MockData.defaultAcademicGroup,
          notificationsEnabled: true,
        ),
      );
      return;
    }

    final savedGroup = await _storage.loadAcademicGroup(user.uid);
    final notifications = await _storage.loadNotificationsEnabled(user.uid);
    final localBytes = await AvatarService.getLocalAvatar(user.uid);

    emit(
      state.copyWith(
        status: ProfileStatus.ready,
        user: user,
        academicGroup: (savedGroup != null && savedGroup.isNotEmpty)
            ? savedGroup
            : MockData.defaultAcademicGroup,
        notificationsEnabled: notifications,
        localImageBytes: localBytes,
        clearLocalImage: localBytes == null,
      ),
    );
  }

  Future<void> _onDetailsUpdated(
    ProfileDetailsUpdated event,
    Emitter<ProfileState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ProfileStatus.savingPersonal,
        clearMessages: true,
      ),
    );
    try {
      final updatedUser = await _authRepository.updateDisplayName(
        firstName: event.firstName,
        lastName: event.lastName,
      );
      final resolvedUser = updatedUser ?? _authRepository.currentUser;
      final groupText = event.academicGroup.trim().isNotEmpty
          ? event.academicGroup.trim()
          : MockData.defaultAcademicGroup;
      if (resolvedUser != null) {
        await _storage.saveAcademicGroup(resolvedUser.uid, groupText);
      }
      await _analytics.logEvent('profile_updated');

      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          user: resolvedUser,
          academicGroup: groupText,
          successMessage: 'Profile details updated successfully.',
        ),
      );
    } on AuthFailure catch (e) {
      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          errorMessage: 'Failed to save changes.',
        ),
      );
    }
  }

  Future<void> _onPhotoUrlUpdated(
    ProfilePhotoUrlUpdated event,
    Emitter<ProfileState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ProfileStatus.updatingPhoto,
        clearMessages: true,
      ),
    );
    try {
      final updatedUser = await _authRepository.updatePhotoUrl(event.url);
      final resolvedUser = updatedUser ?? _authRepository.currentUser;
      if (resolvedUser != null) {
        await AvatarService.clearLocalAvatar(resolvedUser.uid);
      }
      await _analytics.logEvent('profile_photo_changed');

      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          user: resolvedUser,
          clearLocalImage: true,
          successMessage: 'Profile photo updated successfully.',
        ),
      );
    } on AuthFailure catch (e) {
      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          errorMessage: 'Failed to update profile photo.',
        ),
      );
    }
  }

  Future<void> _onLocalPhotoUploaded(
    ProfileLocalPhotoUploaded event,
    Emitter<ProfileState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ProfileStatus.updatingPhoto,
        clearMessages: true,
      ),
    );
    try {
      final uid = _authRepository.currentUser?.uid ?? state.user?.uid;
      if (uid != null) {
        await AvatarService.saveLocalAvatar(uid, event.bytes);
      }
      await _analytics.logEvent('profile_photo_changed');

      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          localImageBytes: event.bytes,
          successMessage: 'Profile photo uploaded successfully!',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          errorMessage: 'Failed to upload photo: $e',
        ),
      );
    }
  }

  Future<void> _onPasswordChanged(
    ProfilePasswordChanged event,
    Emitter<ProfileState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ProfileStatus.changingPassword,
        clearMessages: true,
      ),
    );
    try {
      await _authRepository.changePassword(
        currentPassword: event.currentPassword,
        newPassword: event.newPassword,
      );
      await _analytics.logEvent('password_changed');

      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          passwordChangedCount: state.passwordChangedCount + 1,
          successMessage: 'Password changed successfully.',
        ),
      );
    } on AuthFailure catch (e) {
      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          errorMessage: 'Failed to change password. Please try again later.',
        ),
      );
    }
  }

  Future<void> _onNotificationsToggled(
    ProfileNotificationsToggled event,
    Emitter<ProfileState> emit,
  ) async {
    final uid = _authRepository.currentUser?.uid ?? state.user?.uid;
    emit(state.copyWith(notificationsEnabled: event.enabled, clearMessages: true));
    if (uid != null) {
      await _storage.saveNotificationsEnabled(uid, event.enabled);
    }
  }

  void _onMessageCleared(
    ProfileMessageCleared event,
    Emitter<ProfileState> emit,
  ) {
    emit(state.copyWith(clearMessages: true));
  }
}
