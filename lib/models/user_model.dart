import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
sealed class UserRole with _$UserRole {
  const factory UserRole({
    required String id,
    required String name,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _UserRole;

  const UserRole._();

  factory UserRole.fromJson(Map<String, dynamic> json) =>
      _$UserRoleFromJson(json);
}

@freezed
sealed class UserModel with _$UserModel {
  const factory UserModel({
    required String id,
    required String email,
    required String firstName,
    required String lastName,
    String? avatar,
    String? bio,
    String? phone,
    DateTime? dateOfBirth,
    String? address,
    String? country,
    required UserRole role,
    required String provider,
    @Default(0) int currentStreak,
    @Default(0) int longestStreak,
    DateTime? lastCheckInDate,
    DateTime? currentStreakStartDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _UserModel;

  const UserModel._();

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  // Helper methods
  String get fullName => '$firstName $lastName';

  String get initials {
    final first = firstName.isNotEmpty ? firstName[0] : '';
    final last = lastName.isNotEmpty ? lastName[0] : '';
    return '$first$last'.toUpperCase();
  }

  bool get hasAvatar => avatar != null && avatar!.isNotEmpty;

  bool get hasStreak => currentStreak > 0;
}

@freezed
sealed class UpdateUserRequest with _$UpdateUserRequest {
  const factory UpdateUserRequest({
    String? firstName,
    String? lastName,
    String? avatar,
    String? bio,
    String? phone,
    DateTime? dateOfBirth,
    String? address,
    String? country,
  }) = _UpdateUserRequest;

  const UpdateUserRequest._();

  factory UpdateUserRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateUserRequestFromJson(json);

  // Helper để convert sang Map chỉ với các field không null
  Map<String, dynamic> toJsonNonNull() {
    final json = <String, dynamic>{};
    if (firstName != null) json['firstName'] = firstName;
    if (lastName != null) json['lastName'] = lastName;
    if (avatar != null) json['avatar'] = avatar;
    if (bio != null) json['bio'] = bio;
    if (phone != null) json['phone'] = phone;
    if (dateOfBirth != null)
      json['dateOfBirth'] = dateOfBirth!.toIso8601String();
    if (address != null) json['address'] = address;
    if (country != null) json['country'] = country;
    return json;
  }
}
