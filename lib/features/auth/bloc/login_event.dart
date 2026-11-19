import 'package:equatable/equatable.dart';

/// Base class for login and password-reset events.
abstract base class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched when the user submits email/password credentials.
final class LoginSubmitted extends LoginEvent {
  final String email;
  final String password;

  const LoginSubmitted({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

/// Dispatched when the user requests a password reset link.
final class PasswordResetSubmitted extends LoginEvent {
  final String email;

  const PasswordResetSubmitted({required this.email});

  @override
  List<Object?> get props => [email];
}
