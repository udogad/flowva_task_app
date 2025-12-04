import 'package:freezed_annotation/freezed_annotation.dart';

part 'result.freezed.dart';

// ignore_for_file: non_abstract_class_inherits_abstract_member

/// Result type for modeling success and failure outcomes.
@freezed
abstract class Result<T> with _$Result<T> {
  const factory Result.success(T data) = Success<T>;
  const factory Result.failure(String message, {String? code}) = Failure<T>;

  T? getOrNull() => when(
      success: (data) => data,
      failure: (_, __) => null,
    );

  String? getErrorOrNull() => when(
      success: (_) => null,
      failure: (message, _) => message,
    );
}
