import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';

// ignore_for_file: non_abstract_class_inherits_abstract_member

/// User entity representing an authenticated user.
@freezed
class User with _$User {
  const factory User({
    required String id,
    required String email,
    required String? displayName,
    required DateTime createdAt,
  }) = _User;
}
