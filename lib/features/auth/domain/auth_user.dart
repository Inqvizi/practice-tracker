import 'package:equatable/equatable.dart';

/// Domain model representing the currently authenticated user.
/// Decouples UI and BLoC layers from the FirebaseAuth User SDK type.
class AuthUser extends Equatable {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;

  const AuthUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
  });

  /// Returns a readable display name, defaulting to `'Student'` if empty.
  String get effectiveDisplayName {
    final trimmed = displayName?.trim() ?? '';
    return trimmed.isNotEmpty ? trimmed : 'Student';
  }

  /// Extracts the first name segment from [displayName].
  String get firstName {
    final trimmed = displayName?.trim() ?? '';
    if (trimmed.isEmpty) return '';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  /// Extracts the last name segment(s) from [displayName].
  String get lastName {
    final trimmed = displayName?.trim() ?? '';
    if (trimmed.isEmpty) return '';
    final parts = trimmed.split(RegExp(r'\s+'));
    return parts.length > 1 ? parts.sublist(1).join(' ') : '';
  }

  /// Computes two-letter uppercase initials dynamically from [effectiveDisplayName].
  String get initials {
    final parts = effectiveDisplayName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'ST';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length.clamp(1, 2))
          .toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  AuthUser copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
  }) {
    return AuthUser(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }

  @override
  List<Object?> get props => [uid, email, displayName, photoUrl];
}
