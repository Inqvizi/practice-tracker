import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/data/mock_data.dart';
import '../../../core/errors/auth_failure.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/avatar_service.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../core/services/media_storage_repository.dart';
import '../../auth/data/auth_repository.dart';
import '../data/user_profile_repository.dart';
import '../domain/user_profile.dart';
import 'profile_event.dart';
import 'profile_state.dart';

/// BLoC managing student profile loading, updates, cloud avatar uploads,
/// password changes, and synchronized Firestore + local preferences.
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final AuthRepository _authRepository;
  final UserProfileRepository _profileRepository;
  final MediaStorageRepository _mediaStorage;
  final LocalStorageService _storage;
  final AnalyticsService _analytics;

  ProfileBloc(
    this._authRepository,
    this._profileRepository,
    this._mediaStorage,
    this._storage,
    this._analytics,
  ) : super(const ProfileState()) {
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

    final remoteProfile = await _profileRepository.getProfile(user.uid);
    final savedGroup = await _storage.loadAcademicGroup(user.uid);
    final resolvedGroup =
        (remoteProfile != null && remoteProfile.academicGroup.isNotEmpty)
            ? remoteProfile.academicGroup
            : ((savedGroup != null && savedGroup.isNotEmpty)
                ? savedGroup
                : MockData.defaultAcademicGroup);
    final notifications = remoteProfile?.notificationsEnabled ??
        await _storage.loadNotificationsEnabled(user.uid);
    final localBytes = await AvatarService.getLocalAvatar(user.uid);

    emit(
      state.copyWith(
        status: ProfileStatus.ready,
        user: user,
        academicGroup: resolvedGroup,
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
        await _profileRepository.saveProfile(
          UserProfile(
            uid: resolvedUser.uid,
            firstName: event.firstName.trim(),
            lastName: event.lastName.trim(),
            email: resolvedUser.email,
            academicGroup: groupText,
            photoUrl: resolvedUser.photoUrl,
            notificationsEnabled: state.notificationsEnabled,
          ),
        );
      }
      await _analytics.logEvent('profile_updated');

      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          user: resolvedUser,
          academicGroup: groupText,
          successMessage: 'Profile details synced with Cloud Firestore.',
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
        await _profileRepository.updateProfileFields(
          resolvedUser.uid,
          {'photoUrl': event.url},
        );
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
    final uid = _authRepository.currentUser?.uid ?? state.user?.uid;
    if (uid == null) {
      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          errorMessage: 'User is not authenticated.',
        ),
      );
      return;
    }

    try {
      final publicUrl = await _mediaStorage.uploadAvatar(
        uid: uid,
        bytes: event.bytes,
        fileName: event.fileName,
      );
      final updatedUser = await _authRepository.updatePhotoUrl(publicUrl);
      final resolvedUser = updatedUser ?? _authRepository.currentUser;
      await AvatarService.clearLocalAvatar(uid);
      await _profileRepository.updateProfileFields(
        uid,
        {'photoUrl': publicUrl},
      );
      await _analytics.logEvent('profile_photo_changed');

      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          user: resolvedUser,
          clearLocalImage: true,
          successMessage: 'Profile photo uploaded to cloud storage!',
        ),
      );
    } on MediaStorageNotConfiguredException {
      await AvatarService.saveLocalAvatar(uid, event.bytes);
      await _analytics.logEvent('profile_photo_changed');
      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          localImageBytes: event.bytes,
          successMessage:
              'Photo saved locally (configure Supabase Storage for cloud upload).',
        ),
      );
    } on MediaStorageException catch (e) {
      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          errorMessage: e.message,
        ),
      );
    } on AuthFailure catch (e) {
      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          errorMessage: e.message,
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
      try {
        await _profileRepository.updateProfileFields(
          uid,
          {'notificationsEnabled': event.enabled},
        );
      } catch (_) {
        // Local cache preserves toggle state if cloud write is unavailable.
      }
    }
  }

  void _onMessageCleared(
    ProfileMessageCleared event,
    Emitter<ProfileState> emit,
  ) {
    emit(state.copyWith(clearMessages: true));
  }
}
