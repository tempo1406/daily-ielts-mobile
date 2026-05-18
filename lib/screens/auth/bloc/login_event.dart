part of 'login_bloc.dart';

@freezed
sealed class LoginEvent with _$LoginEvent {
  const factory LoginEvent.login({
    required String email,
    required String password,
  }) = _Login;

  const factory LoginEvent.register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) = _Register;

  const factory LoginEvent.logout() = _Logout;

  const factory LoginEvent.loginWithGoogle({required String? idToken}) =
      _LoginWithGoogle;
}
