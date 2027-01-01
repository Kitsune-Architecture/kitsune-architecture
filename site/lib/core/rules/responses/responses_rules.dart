/// Composite barrel of the `responses/` structure: the universal response
/// of the system and the typed failures (§4.3, §5.2).
library;

import 'failures/failures_responses_rules.dart';

export 'failures/failures_responses_rules.dart';

/// What every service use returns. It is consumed only with [resolve].
sealed class ResponseRule<T> {
  const ResponseRule();

  bool get isSuccess;

  bool get isFailure => !isSuccess;

  /// The only way to read a response: by its two branches.
  R resolve<R>({
    required R Function(T data, String? message) onSuccess,
    required R Function(FailuresResponseRule failure) onFailure,
  });

  /// Asks for the next operation **only if this one went well**; if not, its
  /// failure passes as it is and the next one is not called.
  Future<ResponseRule<R>> andThen<R>(
    Future<ResponseRule<R>> Function(T data) next,
  );

  /// The same response with other data; a failure stays the same.
  ResponseRule<R> map<R>(R Function(T data) convert);
}

/// A successful operation, with its data.
final class SuccessResponseRule<T> extends ResponseRule<T> {
  const SuccessResponseRule({required this.data, this.message});

  final T data;
  final String? message;

  @override
  bool get isSuccess => true;

  @override
  R resolve<R>({
    required R Function(T data, String? message) onSuccess,
    required R Function(FailuresResponseRule failure) onFailure,
  }) => onSuccess(data, message);

  @override
  Future<ResponseRule<R>> andThen<R>(
    Future<ResponseRule<R>> Function(T data) next,
  ) => next(data);

  @override
  ResponseRule<R> map<R>(R Function(T data) convert) =>
      SuccessResponseRule(data: convert(data), message: message);
}

/// A failed operation, with its typed failure.
final class FailureResponseRule<T> extends ResponseRule<T> {
  const FailureResponseRule({required this.failure});

  final FailuresResponseRule failure;

  @override
  bool get isSuccess => false;

  @override
  R resolve<R>({
    required R Function(T data, String? message) onSuccess,
    required R Function(FailuresResponseRule failure) onFailure,
  }) => onFailure(failure);

  @override
  Future<ResponseRule<R>> andThen<R>(
    Future<ResponseRule<R>> Function(T data) next,
  ) async => FailureResponseRule(failure: failure);

  @override
  ResponseRule<R> map<R>(R Function(T data) convert) =>
      FailureResponseRule(failure: failure);
}

/// The value of an operation that returns no data (R20): writing a file
/// answers `ResponseRule<Unit>`. It replaces `void`.
final class Unit {
  const Unit._();
}

/// The only instance of [Unit].
const unit = Unit._();
