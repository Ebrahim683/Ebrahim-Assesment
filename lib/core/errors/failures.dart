import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

/// Typed failures produced by the data layer and surfaced to presentation.
///
/// Kept free of Flutter, Dio, and Riverpod so it can cross layer boundaries.
@freezed
sealed class Failure with _$Failure {
  /// Network connectivity or request failure (e.g. no internet, timeout).
  const factory Failure.network([String? message]) = NetworkFailure;

  /// Server returned an error response (e.g. 5xx, invalid payload).
  const factory Failure.server([String? message]) = ServerFailure;

  /// Local cache/storage failure (e.g. SharedPreferences write error).
  const factory Failure.cache([String? message]) = CacheFailure;

  /// Unclassified or unexpected failure.
  const factory Failure.unknown([String? message]) = UnknownFailure;
}
