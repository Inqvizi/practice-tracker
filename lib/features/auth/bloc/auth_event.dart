import 'package:equatable/equatable.dart';
import '../domain/auth_user.dart';

/// Base class for authentication session events.
abstract base class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Starts listening to [AuthRepository.authStateChanges].
final class AuthSubscriptionRequested extends AuthEvent {
  const AuthSubscriptionRequested();
}

/// Internal event emitted when the auth stream pushes a new user snapshot.
final class AuthUserChanged extends AuthEvent {
  final AuthUser? user;

  const AuthUserChanged(this.user);

  @override
  List<Object?> get props => [user];
}

/// Dispatched after profile mutations to keep global UI session data synchronized.
final class AuthUserRefreshed extends AuthEvent {
  final AuthUser? user;

  const AuthUserRefreshed(this.user);

  @override
  List<Object?> get props => [user];
}

/// Requests user sign-out from the application.
final class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}
