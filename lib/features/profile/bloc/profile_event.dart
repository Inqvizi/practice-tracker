import 'dart:typed_data';
import 'package:equatable/equatable.dart';

/// Base class for student profile and security settings events.
abstract base class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

/// Loads user profile details, local avatar bytes, academic group, and notification toggle.
final class ProfileLoadRequested extends ProfileEvent {
  const ProfileLoadRequested();
}

/// Updates student first/last name via [AuthRepository] and group locally via [LocalStorageService].
final class ProfileDetailsUpdated extends ProfileEvent {
  final String firstName;
  final String lastName;
  final String academicGroup;

  const ProfileDetailsUpdated({
    required this.firstName,
    required this.lastName,
    required this.academicGroup,
  });

  @override
  List<Object?> get props => [firstName, lastName, academicGroup];
}

/// Updates profile photo URL via [AuthRepository] and clears any local image override.
final class ProfilePhotoUrlUpdated extends ProfileEvent {
  final String url;

  const ProfilePhotoUrlUpdated(this.url);

  @override
  List<Object?> get props => [url];
}

/// Uploads locally picked image bytes to cloud storage (or falls back locally if unconfigured).
final class ProfileLocalPhotoUploaded extends ProfileEvent {
  final Uint8List bytes;
  final String fileName;

  const ProfileLocalPhotoUploaded(
    this.bytes, {
    this.fileName = 'avatar.jpg',
  });

  @override
  List<Object?> get props => [bytes, fileName];
}

/// Changes password via [AuthRepository] (with reauthentication when required).
final class ProfilePasswordChanged extends ProfileEvent {
  final String currentPassword;
  final String newPassword;

  const ProfilePasswordChanged({
    required this.currentPassword,
    required this.newPassword,
  });

  @override
  List<Object?> get props => [currentPassword, newPassword];
}

/// Toggles and persists practice reminder notifications preference locally.
final class ProfileNotificationsToggled extends ProfileEvent {
  final bool enabled;

  const ProfileNotificationsToggled(this.enabled);

  @override
  List<Object?> get props => [enabled];
}

/// Clears transient success or error feedback banners after UI handles them.
final class ProfileMessageCleared extends ProfileEvent {
  const ProfileMessageCleared();
}
