part of 'auth_cubit.dart';

@immutable
sealed class AuthState {}

final class AuthInitial extends AuthState {}

//Loading State
final class AuthLoading extends AuthState {}


final class AuthLoggedOut extends AuthState {}

final class LoginSucess extends AuthState {
  LoginResponse ? loginResponse;
  LoginSucess({ this.loginResponse});
}

final class RegisteringSucess extends AuthState {
  RegistrationResponse ? registrationResponse;
  RegisteringSucess({required this.registrationResponse});
}



//Error state
final class LogingError extends AuthState {
  String message;
  LogingError({required this.message});
}

final class LogOutError extends AuthState {
  String message;
  LogOutError({required this.message});
}

final class RegisterError extends AuthState {
  String message;
  RegisterError({required this.message});
}

final class NavigationInProgress extends AuthState {}
