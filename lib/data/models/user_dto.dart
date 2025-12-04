import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/user.dart';

part 'user_dto.freezed.dart';
part 'user_dto.g.dart';

// ignore_for_file: invalid_annotation_target,
// ignore_for_file: non_abstract_class_inherits_abstract_member

/// Data transfer object for User.
@freezed
class UserDTO with _$UserDTO {
  const factory UserDTO({
    required String id,
    required String email,
    @JsonKey(name: 'display_name') required String? displayName,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _UserDTO;

  factory UserDTO.fromJson(Map<String, dynamic> json) =>
      _$UserDTOFromJson(json);
}

extension UserDTOX on UserDTO {
  User toDomain() => User(
        id: id,
        email: email,
        displayName: displayName,
        createdAt: createdAt,
      );
}

extension UserX on User {
  UserDTO toDTO() => UserDTO(
        id: id,
        email: email,
        displayName: displayName,
        createdAt: createdAt,
      );
}
