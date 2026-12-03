import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/data/mock_data.dart';
import '../../../core/services/local_storage_service.dart';
import '../domain/user_profile.dart';

/// Contract for loading and persisting extended student profile data in cloud storage.
abstract interface class UserProfileRepository {
  /// Fetches the stored [UserProfile] for [uid], or `null` if unavailable.
  Future<UserProfile?> getProfile(String uid);

  /// Saves or merges a complete [UserProfile] document.
  Future<void> saveProfile(UserProfile profile);

  /// Merges specific [fields] into the user's profile document.
  Future<void> updateProfileFields(String uid, Map<String, dynamic> fields);
}

/// Cloud Firestore [UserProfileRepository] storing user documents under `users/{uid}`
/// with [LocalStorageService] caching for offline fallback.
class FirestoreUserProfileRepository implements UserProfileRepository {
  final FirebaseFirestore _firestore;
  final LocalStorageService localCache;

  FirestoreUserProfileRepository({
    FirebaseFirestore? firestore,
    required this.localCache,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _firestore.collection('users').doc(uid);

  @override
  Future<UserProfile?> getProfile(String uid) async {
    if (uid.isEmpty) return null;
    try {
      final snap = await _doc(uid).get();
      if (!snap.exists || snap.data() == null) {
        return null;
      }
      final profile = UserProfile.fromFirestore(snap.data()!, uid);
      await localCache.saveAcademicGroup(uid, profile.academicGroup);
      await localCache.saveNotificationsEnabled(
        uid,
        profile.notificationsEnabled,
      );
      return profile;
    } catch (_) {
      final localGroup = await localCache.loadAcademicGroup(uid);
      final localNotifications =
          await localCache.loadNotificationsEnabled(uid);
      return UserProfile(
        uid: uid,
        firstName: '',
        lastName: '',
        email: '',
        academicGroup: (localGroup != null && localGroup.isNotEmpty)
            ? localGroup
            : MockData.defaultAcademicGroup,
        notificationsEnabled: localNotifications,
      );
    }
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    await localCache.saveAcademicGroup(profile.uid, profile.academicGroup);
    await localCache.saveNotificationsEnabled(
      profile.uid,
      profile.notificationsEnabled,
    );
    await _doc(profile.uid).set(profile.toFirestore(), SetOptions(merge: true));
  }

  @override
  Future<void> updateProfileFields(
    String uid,
    Map<String, dynamic> fields,
  ) async {
    if (fields.containsKey('academicGroup')) {
      final group = fields['academicGroup'] as String?;
      if (group != null && group.trim().isNotEmpty) {
        await localCache.saveAcademicGroup(uid, group);
      }
    }
    if (fields.containsKey('notificationsEnabled')) {
      final enabled = fields['notificationsEnabled'] as bool?;
      if (enabled != null) {
        await localCache.saveNotificationsEnabled(uid, enabled);
      }
    }
    await _doc(uid).set(
      {
        ...fields,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}
