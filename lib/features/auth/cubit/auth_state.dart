import 'package:equatable/equatable.dart';

import '../data/models/auth_model.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Boot: we don't yet know if there's a valid session.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// A request (restore/login/register/delete) is in flight. Used to disable
/// submit buttons and prevent double-submit.
class AuthLoading extends AuthState {
  const AuthLoading();
}

class Authenticated extends AuthState {
  final UserModel user;
  const Authenticated(this.user);

  @override
  List<Object?> get props => [user];
}

class Unauthenticated extends AuthState {
  const Unauthenticated();
}

/// Registration succeeded and an OTP was emailed. The user must enter the code
/// on the verify-otp screen before the account is usable. Carries what that
/// screen needs to verify/resend and route on success.
class OtpRequired extends AuthState {
  final String userId;
  final String email;
  final bool isDriver;
  const OtpRequired({
    required this.userId,
    required this.email,
    required this.isDriver,
  });

  @override
  List<Object?> get props => [userId, email, isDriver];
}

class AuthFailure extends AuthState {
  final String message;
  const AuthFailure(this.message);

  @override
  List<Object?> get props => [message];
}
