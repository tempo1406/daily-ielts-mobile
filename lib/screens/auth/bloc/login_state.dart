part of 'login_bloc.dart';

@freezed
sealed class LoginState with _$LoginState {
  const factory LoginState({
    Failure? failure,
    @Default(false) bool isLoading,
    @Default(false) bool isLoggedIn,
    @Default(false) bool isGoogleLogin,
    @Default(false) bool isRegisterSuccess,
  }) = _LoginState;
}
