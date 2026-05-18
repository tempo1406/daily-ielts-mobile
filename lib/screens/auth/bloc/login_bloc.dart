import 'package:ielts_learning/core/di/injection.dart';
import 'package:ielts_learning/data/sources/locals/auth_storage.dart';
import 'package:ielts_learning/data/sources/locals/user_storage.dart';
import 'package:ielts_learning/data/repositories/user_repository.dart';
import 'package:logger/logger.dart';
import 'package:ielts_learning/core/base/api_response.dart';
import 'package:ielts_learning/data/repositories/auth_repository.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'login_bloc.freezed.dart';
part 'login_event.dart';
part 'login_state.dart';

@injectable
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final AuthRepository _authRepository;
  final Logger _logger;

  LoginBloc(this._authRepository, this._logger) : super(const LoginState()) {
    on<LoginEvent>((event, emit) async {
      switch (event) {
        case _Login event:
          await _onLogin(event.email, event.password, emit);
          break;
        case _Register event:
          await _onRegister(event, emit);
          break;
        case _Logout event:
          await _onLogout(event, emit);
          break;
        case _LoginWithGoogle event:
          await _onLoginWithGoogle(event, emit);
          break;
      }
    });
  }

  _onLogin(String email, String password, Emitter<LoginState> emit) async {
    try {
      emit(state.copyWith(isLoading: true));

      final response = await _authRepository.login(
        email: email,
        password: password,
      );

      response.fold(
        onSuccess: (success) {
          _logger.i('Login successful');
          emit(state.copyWith(isLoading: false, isLoggedIn: true));
        },
        onFailure: (failure) {
          _logger.i('Login failed');
          emit(
            state.copyWith(
              isLoading: false,
              isLoggedIn: false,
              failure: failure,
            ),
          );
        },
      );
    } catch (e) {
      _logger.e('Login failed: $e');
      emit(
        state.copyWith(
          isLoading: false,
          isLoggedIn: false,
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  _onRegister(_Register event, Emitter<LoginState> emit) async {
    try {
      emit(state.copyWith(isLoading: true, isRegisterSuccess: false));

      final response = await _authRepository.register(
        firstName: event.firstName,
        lastName: event.lastName,
        email: event.email,
        password: event.password,
      );

      response.fold(
        onSuccess: (success) {
          _logger.i('Register successful');
          emit(
            state.copyWith(
              isLoading: false,
              isRegisterSuccess: true,
              isLoggedIn: true,
            ),
          );
        },
        onFailure: (failure) {
          _logger.i('Register failed');
          emit(
            state.copyWith(
              isLoading: false,
              isRegisterSuccess: false,
              isLoggedIn: false,
              failure: failure,
            ),
          );
        },
      );
    } catch (e) {
      _logger.e('Register failed: $e');
      emit(
        state.copyWith(
          isLoading: false,
          isRegisterSuccess: false,
          isLoggedIn: false,
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  _onLogout(LoginEvent event, Emitter<LoginState> emit) async {
    try {
      final authStorage = getIt<AuthStorage>();
      await authStorage.clear();

      final userStorage = getIt<UserStorage>();
      await userStorage.clearUser();

      final userRepository = getIt<UserRepository>();
      userRepository.refreshUser();

      emit(state.copyWith(isLoggedIn: false, isLoading: false));
    } catch (e) {
      _logger.e('Logout failed: $e');
      emit(
        state.copyWith(
          isLoggedIn: false,
          isLoading: false,
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  _onLoginWithGoogle(_LoginWithGoogle event, Emitter<LoginState> emit) async {
    try {
      emit(state.copyWith(isLoading: true, isGoogleLogin: true, failure: null));
      // Call repository to handle Google login
      final response = await _authRepository.loginWithGoogle(
        idToken: event.idToken,
      );

      response.fold(
        onSuccess: (success) {
          _logger.i('Google login successful');
          emit(
            state.copyWith(
              isLoading: false,
              isLoggedIn: true,
              isGoogleLogin: true,
              failure: null,
            ),
          );
        },
        onFailure: (failure) {
          _logger.e('Google login failed: ${failure.message}');
          emit(
            state.copyWith(
              isLoading: false,
              isLoggedIn: false,
              isGoogleLogin: true,
              failure: failure,
            ),
          );
        },
      );
    } catch (e) {
      _logger.e('Google login error: $e');
      emit(
        state.copyWith(
          isLoading: false,
          isLoggedIn: false,
          isGoogleLogin: true,
          failure: Failure(
            message: 'Đăng nhập Google thất bại: ${e.toString()}',
            statusCode: 500,
          ),
        ),
      );
    }
  }
}
