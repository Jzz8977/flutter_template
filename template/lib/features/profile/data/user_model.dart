import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

enum Gender {
  @JsonValue('male')
  male,
  @JsonValue('female')
  female,
  @JsonValue('other')
  other,
}

extension GenderX on Gender {
  String label(String maleLabel, String femaleLabel, String otherLabel) {
    return switch (this) {
      Gender.male => maleLabel,
      Gender.female => femaleLabel,
      Gender.other => otherLabel,
    };
  }
}

@freezed
abstract class User with _$User {
  const factory User({
    required String id,
    required String username,
    String? nickname,
    String? avatar,
    String? email,
    String? phone,
    Gender? gender,
    DateTime? birthday,
    String? bio,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}
