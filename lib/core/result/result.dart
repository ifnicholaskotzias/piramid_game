import 'failure.dart';

sealed class Result<T> {
  const Result();

  const factory Result.success(T data) = ResultSuccess<T>;
  const factory Result.failure(Failure failure) = ResultError<T>;

  bool get isSuccess => this is ResultSuccess<T>;
  bool get isFailure => this is ResultError<T>;

  T? get dataOrNull => switch (this) {
        ResultSuccess<T>(:final data) => data,
        ResultError<T>() => null,
      };

  Failure? get failureOrNull => switch (this) {
        ResultSuccess<T>() => null,
        ResultError<T>(:final failure) => failure,
      };

  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(Failure failure) onFailure,
  }) {
    return switch (this) {
      ResultSuccess<T>(:final data) => onSuccess(data),
      ResultError<T>(:final failure) => onFailure(failure),
    };
  }
}

final class ResultSuccess<T> extends Result<T> {
  final T data;
  const ResultSuccess(this.data);
}

final class ResultError<T> extends Result<T> {
  final Failure failure;
  const ResultError(this.failure);
}
