import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import '../../../core/data/mock_data.dart';

/// Cloud-backed student profile model stored in Firestore (`users/{uid}`).
class UserProfile extends Equatable {
  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final String academicGroup;
  final String? photoUrl;
  final bool notificationsEnabled;

  const UserProfile({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.academicGroup = MockData.defaultAcademicGroup,
    this.photoUrl,
    this.notificationsEnabled = true,
  });

  UserProfile copyWith({
    String? uid,
    String? firstName,
    String? lastName,
    String? email,
    String? academicGroup,
    String? photoUrl,
    bool clearPhotoUrl = false,
    bool? notificationsEnabled,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      academicGroup: academicGroup ?? this.academicGroup,
      photoUrl: clearPhotoUrl ? null : (photoUrl ?? this.photoUrl),
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }

  /// Serializes this user profile into a Cloud Firestore document payload.
  Map<String, dynamic> toFirestore() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'academicGroup': academicGroup,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'notificationsEnabled': notificationsEnabled,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Creates a [UserProfile] from a Cloud Firestore document [data] map and [uid].
  factory UserProfile.fromFirestore(Map<String, dynamic> data, String uid) {
    final group = (data['academicGroup'] as String?)?.trim();
    return UserProfile(
      uid: uid,
      firstName: data['firstName'] as String? ?? '',
      lastName: data['lastName'] as String? ?? '',
      email: data['email'] as String? ?? '',
      academicGroup:
          (group != null && group.isNotEmpty) ? group : MockData.defaultAcademicGroup,
      photoUrl: data['photoUrl'] as String?,
      notificationsEnabled: data['notificationsEnabled'] as bool? ?? true,
    );
  }

  @override
  List<Object?> get props => [
        uid,
        firstName,
        lastName,
        email,
        academicGroup,
        photoUrl,
        notificationsEnabled,
      ];
}
