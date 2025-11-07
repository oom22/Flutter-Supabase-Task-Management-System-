part of 'auth_bloc.dart';

@immutable
sealed class AuthEvent {}

class trySignUp extends AuthEvent {}

class trySignIn extends AuthEvent {}

class ToggleRole extends AuthEvent {
  final bool isManager;
  ToggleRole(this.isManager);
}