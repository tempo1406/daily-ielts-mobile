part of 'profile_bloc.dart';

@freezed
sealed class ProfileState with _$ProfileState {
  const factory ProfileState({
    @Default(true) bool isLoading,
    @Default(false) bool isRefreshing,
    @Default(false) bool isUpdating,
    @Default(false) bool isUploadingAvatar,
    UserModel? user,
    Failure? failure,
  }) = _ProfileState;
}
