import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import '../../../core/data/mock_data.dart';
import '../../auth/domain/auth_user.dart';

/// Operation status for [ProfileBloc].
enum ProfileStatus {
  initial,
  loading,
  ready,
  savingPersonal,
  changingPassword,
  updatingPhoto,
}

/// Immutable state representing student profile, local preferences, and async operation feedback.
class ProfileState extends Equatable {
  final ProfileStatus status;
  final AuthUser? user;
  final String academicGroup;
  final Uint8List? localImageBytes;
  final bool notificationsEnabled;
  final String? successMessage;
  final String? errorMessage;
  final int passwordChangedCount;

  const ProfileState({
    this.status = ProfileStatus.initial,
    this.user,
    this.academicGroup = MockData.defaultAcademicGroup,
    this.localImageBytes,
    this.notificationsEnabled = true,
    this.successMessage,
    this.errorMessage,
    this.passwordChangedCount = 0,
  });

  bool get isSavingPersonal => status == ProfileStatus.savingPersonal;
  bool get isChangingPassword => status == ProfileStatus.changingPassword;
  bool get isUpdatingPhoto => status == ProfileStatus.updatingPhoto;

  ProfileState copyWith({
    ProfileStatus? status,
    AuthUser? user,
    bool clearUser = false,
    String? academicGroup,
    Uint8List? localImageBytes,
    bool clearLocalImage = false,
    bool? notificationsEnabled,
    String? successMessage,
    String? errorMessage,
    bool clearMessages = false,
    int? passwordChangedCount,
  }) {
    return ProfileState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      academicGroup: academicGroup ?? this.academicGroup,
      localImageBytes:
          clearLocalImage ? null : (localImageBytes ?? this.localImageBytes),
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      successMessage:
          clearMessages ? null : (successMessage ?? this.successMessage),
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
      passwordChangedCount: passwordChangedCount ?? this.passwordChangedCount,
    );
  }

  @override
  List<Object?> get props => [
        status,
        user,
        academicGroup,
        localImageBytes,
        notificationsEnabled,
        successMessage,
        errorMessage,
        passwordChangedCount,
      ];
}
