import 'package:freezed_annotation/freezed_annotation.dart';

part 'ranking_response_model.freezed.dart';
part 'ranking_response_model.g.dart';

@freezed
sealed class RankingUser with _$RankingUser {
  const factory RankingUser({
    required String id,
    required String email,
    required String firstName,
    required String lastName,
    String? avatar,
  }) = _RankingUser;

  const RankingUser._();

  factory RankingUser.fromJson(Map<String, dynamic> json) =>
      _$RankingUserFromJson(json);
}

@freezed
sealed class RankingItem with _$RankingItem {
  const factory RankingItem({
    required int rank,
    required String id,
    required String userId,
    required RankingUser user,
    @Default(0) int practiceListeningScore,
    @Default(0) int practiceReadingScore,
    @Default(0) int practiceWritingScore,
    @Default(0) int practiceSpeakingScore,
    @Default(0) int totalPracticeScore,
    @Default(0) int rankingScore,
  }) = _RankingItem;

  const RankingItem._();

  factory RankingItem.fromJson(Map<String, dynamic> json) =>
      _$RankingItemFromJson(json);

  // Helper methods
  String get fullName => '${user.firstName} ${user.lastName}';

  String get initials {
    final first = user.firstName.isNotEmpty ? user.firstName[0] : '';
    final last = user.lastName.isNotEmpty ? user.lastName[0] : '';
    return '$first$last'.toUpperCase();
  }
}

@freezed
sealed class RankingResponse with _$RankingResponse {
  const factory RankingResponse({required List<RankingItem> rankings}) =
      _RankingResponse;

  const RankingResponse._();

  factory RankingResponse.fromJson(Map<String, dynamic> json) {
    final List<dynamic> data = json['data'] ?? [];
    return RankingResponse(
      rankings:
          data
              .map((item) => RankingItem.fromJson(item as Map<String, dynamic>))
              .toList(),
    );
  }
}
