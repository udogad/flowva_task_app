import 'package:freezed_annotation/freezed_annotation.dart';

part 'task.freezed.dart';

// ignore_for_file: non_abstract_class_inherits_abstract_member

/// Task entity representing a user's task.
@freezed
class Task with _$Task {
  const factory Task({
    required String id,
    required String title,
    required String description,
    required bool completed,
    required String ownerId,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? attachmentUrl,
  }) = _Task;
}
