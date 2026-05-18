import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ielts_learning/core/base/api_response.dart';
import 'package:ielts_learning/data/repositories/user_repository.dart';
import 'package:ielts_learning/models/user_model.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

part 'profile_bloc.freezed.dart';
part 'profile_event.dart';
part 'profile_state.dart';

@injectable
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final UserRepository _userRepository;
  final Logger _logger;
  StreamSubscription<ApiResponse<UserModel>>? _userSubscription;

  ProfileBloc(this._userRepository, this._logger)
    : super(const ProfileState()) {
    on<_StartWatching>(_onStartWatching);
    on<_UserUpdated>(_onUserUpdated);
    on<_UpdateProfile>(_onUpdateProfile);
    on<_UploadAvatar>(_onUploadAvatar);
    on<_DeleteAccount>(_onDeleteAccount);
    on<_Refresh>(_onRefresh);
    on<_Reset>(_onReset);
  }

  Future<void> _onStartWatching(
    _StartWatching event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, failure: null));

    await _userSubscription?.cancel();

    _userSubscription = _userRepository.watchUser().listen(
      (result) {
        add(ProfileEvent.userUpdated(result));
      },
      onError: (error) {
        _logger.e('User stream error: $error');
        add(
          ProfileEvent.userUpdated(
            ApiResponse.failure(message: error.toString(), statusCode: 500),
          ),
        );
      },
    );
  }

  void _onUserUpdated(_UserUpdated event, Emitter<ProfileState> emit) {
    final result = event.response;

    if (result.isSuccess) {
      emit(
        state.copyWith(
          isLoading: false,
          isRefreshing: false,
          isUpdating: false,
          isUploadingAvatar: false,
          user: result.dataOrNull,
          failure: null,
        ),
      );
    } else if (result.isFailure) {
      final failure = result as Failure;
      emit(
        state.copyWith(
          isLoading: false,
          isRefreshing: false,
          isUpdating: false,
          isUploadingAvatar: false,
          failure: failure,
        ),
      );
    }
  }

  Future<void> _onUpdateProfile(
    _UpdateProfile event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(isUpdating: true, failure: null));

    try {
      await _userRepository.updateUser(event.request);
    } catch (e) {
      _logger.e('Error updating profile: $e');
      emit(
        state.copyWith(
          isUpdating: false,
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  Future<void> _onUploadAvatar(
    _UploadAvatar event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(isUploadingAvatar: true, failure: null));

    try {
      final result = await _userRepository.uploadAvatar(event.image);

      if (result.isSuccess) {
        _userRepository.refreshUser();
      } else if (result.isFailure) {
        emit(
          state.copyWith(isUploadingAvatar: false, failure: result as Failure),
        );
      }
    } catch (e) {
      _logger.e('Error uploading avatar: $e');
      emit(
        state.copyWith(
          isUploadingAvatar: false,
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  Future<void> _onDeleteAccount(
    _DeleteAccount event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, failure: null));

    try {
      final result = await _userRepository.deleteUser(event.password);

      if (result.isFailure) {
        emit(state.copyWith(isLoading: false, failure: result as Failure));
      }
    } catch (e) {
      _logger.e('Error deleting account: $e');
      emit(
        state.copyWith(
          isLoading: false,
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  void _onRefresh(_Refresh event, Emitter<ProfileState> emit) {
    emit(state.copyWith(isRefreshing: true));
    _userRepository.refreshUser();
  }

  void _onReset(_Reset event, Emitter<ProfileState> emit) async {
    await _userSubscription?.cancel();
    emit(const ProfileState());
  }

  @override
  Future<void> close() {
    _userSubscription?.cancel();
    return super.close();
  }
}
