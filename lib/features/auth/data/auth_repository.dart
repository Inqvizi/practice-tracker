import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../../core/errors/auth_failure.dart';
import '../domain/auth_user.dart';

/// Contract defining authentication and user profile management operations.
/// Decouples BLoCs and UI widgets from the underlying Firebase SDK.
abstract interface class AuthRepository {
  /// Stream of authentication state changes mapped to [AuthUser].
  Stream<AuthUser?> get authStateChanges;

  /// Currently authenticated user snapshot, or `null` if signed out.
  AuthUser? get currentUser;

  /// Registers a new user with email and password and sets their display name.
  Future<AuthUser?> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });

  /// Signs in an existing user with email and password.
  Future<AuthUser?> signIn({
    required String email,
    required String password,
  });

  /// Signs out the current user.
  Future<void> signOut();

  /// Sends a password reset email to [email].
  Future<void> sendPasswordReset({required String email});

  /// Updates the display name of the current user.
  Future<AuthUser?> updateDisplayName({
    required String firstName,
    required String lastName,
  });

  /// Updates the profile photo URL of the current user after HTTPS validation.
  Future<AuthUser?> updatePhotoUrl(String url);

  /// Updates the user password, automatically reauthenticating on `requires-recent-login`.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}

/// Production [AuthRepository] implementation backed by [firebase_auth.FirebaseAuth].
/// Intercepts [firebase_auth.FirebaseAuthException] errors and converts them to [AuthFailure].
class FirebaseAuthRepository implements AuthRepository {
  final firebase_auth.FirebaseAuth _firebaseAuth;

  FirebaseAuthRepository({firebase_auth.FirebaseAuth? firebaseAuth})
      : _firebaseAuth = firebaseAuth ?? firebase_auth.FirebaseAuth.instance;

  AuthUser? _mapUser(firebase_auth.User? user) {
    if (user == null) return null;
    return AuthUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
    );
  }

  @override
  Stream<AuthUser?> get authStateChanges =>
      _firebaseAuth.authStateChanges().map(_mapUser);

  @override
  AuthUser? get currentUser => _mapUser(_firebaseAuth.currentUser);

  @override
  Future<AuthUser?> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user != null) {
        final fullName = '${firstName.trim()} ${lastName.trim()}'.trim();
        await user.updateDisplayName(fullName);
        await user.reload();
      }
      return currentUser ?? _mapUser(credential.user);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebaseAuthException(e);
    } catch (_) {
      throw const AuthFailure('Failed to create account. Please try again later.');
    }
  }

  @override
  Future<AuthUser?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return currentUser ?? _mapUser(credential.user);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebaseAuthException(e);
    } catch (_) {
      throw const AuthFailure('Failed to sign in. Please try again.');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebaseAuthException(e);
    } catch (_) {
      throw const AuthFailure('Failed to sign out.');
    }
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebaseAuthException(e);
    } catch (_) {
      throw const AuthFailure('Failed to send password reset email.');
    }
  }

  @override
  Future<AuthUser?> updateDisplayName({
    required String firstName,
    required String lastName,
  }) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw const AuthFailure('User is not authenticated.');
    }
    try {
      final fullName = '${firstName.trim()} ${lastName.trim()}'.trim();
      await user.updateDisplayName(fullName);
      await user.reload();
      return currentUser;
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebaseAuthException(e);
    } catch (_) {
      throw const AuthFailure('Failed to update display name.');
    }
  }

  @override
  Future<AuthUser?> updatePhotoUrl(String url) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw const AuthFailure('User is not authenticated.');
    }

    final trimmedUrl = url.trim();
    final uri = Uri.tryParse(trimmedUrl);
    if (uri == null || uri.scheme.toLowerCase() != 'https' || !uri.hasAuthority) {
      throw const AuthFailure('Photo URL must start with a valid https:// protocol.');
    }

    try {
      await user.updatePhotoURL(trimmedUrl);
      await user.reload();
      return currentUser;
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebaseAuthException(e);
    } catch (_) {
      throw const AuthFailure('Failed to update profile photo.');
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw const AuthFailure('User is not authenticated.');
    }

    try {
      await user.updatePassword(newPassword);
    } on firebase_auth.FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        final email = user.email;
        if (email == null) {
          throw const AuthFailure('Action requires user email.');
        }

        try {
          final credential = firebase_auth.EmailAuthProvider.credential(
            email: email,
            password: currentPassword,
          );
          await user.reauthenticateWithCredential(credential);
          await user.updatePassword(newPassword);
        } on firebase_auth.FirebaseAuthException catch (reauthEx) {
          if (reauthEx.code == 'wrong-password' ||
              reauthEx.code == 'invalid-credential') {
            throw const AuthFailure('Incorrect current password.');
          }
          throw AuthFailure.fromFirebaseAuthException(reauthEx);
        }
      } else {
        throw AuthFailure.fromFirebaseAuthException(e);
      }
    } catch (e) {
      if (e is AuthFailure) rethrow;
      throw const AuthFailure('Failed to change password. Please try again later.');
    }
  }
}
