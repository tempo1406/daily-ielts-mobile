import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_model.freezed.dart';

part 'auth_model.g.dart';

@freezed
sealed class Auth with _$Auth {
  const factory Auth({
    @Default('') String accessToken,
    @Default('') String refreshToken,
  }) = _Auth;

  const Auth._();

  factory Auth.fromJson(Map<String, dynamic> json) => _$AuthFromJson(json);
}
