import 'package:equatable/equatable.dart';
import '../domain/auth_user.dart';

/// Base class for authentication session states.
abstract base class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Initial state while determining whether an existing session is active.
final class AuthInitial extends AuthState {
  const AuthInitial();
}

/// State emitted when a valid user session is active.
final class AuthAuthenticated extends AuthState {
  final AuthUser user;

  const AuthAuthenticated(this.user);

  @override
  List<Object?> get props => [user];
}

/// State emitted when no user is signed in.
final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}
