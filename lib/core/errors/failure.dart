/// Base type for known, expected failures (as opposed to uncaught exceptions).
/// Repositories return `Result<T>` (see result.dart) rather than throwing,
/// so the presentation layer can render errors instead of crashing.
sealed class Failure {
  final String message;
  const Failure(this.message);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Local storage error occurred.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'The requested item was not found.']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unexpected error occurred.']);
}
