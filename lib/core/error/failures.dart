/// User-facing failures surfaced from the Domain layer to the Presentation
/// layer. Unlike [Exception]s, a [Failure] carries a clean message that is safe
/// to show in the UI.
library;

abstract class Failure {
  final String message;
  const Failure(this.message);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Could not reach the server.']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Could not access local storage.']);
}
