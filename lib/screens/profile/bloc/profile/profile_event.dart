part of 'profile_bloc.dart';

@freezed
sealed class ProfileEvent with _$ProfileEvent {
  const factory ProfileEvent.startWatching() = _StartWatching;
  const factory ProfileEvent.userUpdated(ApiResponse<UserModel> response) =
      _UserUpdated;
  const factory ProfileEvent.updateProfile(UpdateUserRequest request) =
      _UpdateProfile;
  const factory ProfileEvent.uploadAvatar(File image) = _UploadAvatar;
  const factory ProfileEvent.deleteAccount(String password) = _DeleteAccount;
  const factory ProfileEvent.refresh() = _Refresh;
  const factory ProfileEvent.reset() = _Reset;
}
