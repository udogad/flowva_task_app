import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/task.dart';

part 'task_dto.freezed.dart';
part 'task_dto.g.dart';

// ignore_for_file: invalid_annotation_target,
// ignore_for_file: non_abstract_class_inherits_abstract_member

/// Data transfer object for Task.
@freezed
class TaskDTO with _$TaskDTO {
  const factory TaskDTO({
    required String id,
    required String title,
    required String description,
    required bool completed,
    @JsonKey(name: 'owner_id') required String ownerId,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    @JsonKey(name: 'attachment_url') String? attachmentUrl,
  }) = _TaskDTO;

  factory TaskDTO.fromJson(Map<String, dynamic> json) =>
      _$TaskDTOFromJson(json);
}

extension TaskDTOX on TaskDTO {
  Task toDomain() => Task(
        id: id,
        title: title,
        description: description,
        completed: completed,
        ownerId: ownerId,
        createdAt: createdAt,
        updatedAt: updatedAt,
        attachmentUrl: attachmentUrl,
      );
}

extension TaskX on Task {
  TaskDTO toDTO() => TaskDTO(
        id: id,
        title: title,
        description: description,
        completed: completed,
        ownerId: ownerId,
        createdAt: createdAt,
        updatedAt: updatedAt,
        attachmentUrl: attachmentUrl,
      );
}
