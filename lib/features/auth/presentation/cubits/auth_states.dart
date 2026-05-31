import 'package:instagram_app/features/auth/domain/entites/app_user.dart';

abstract class AuthState {}

// Initial
class AuthInitial extends AuthState {}

// Loading...
class AuthLoading extends AuthState {}

// Authenticated
class Authenticated extends AuthState {
  final AppUser user;
  Authenticated(this.user);
}

// Unauthenticated
class Unauthenticated extends AuthState {}

// Errors
class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}