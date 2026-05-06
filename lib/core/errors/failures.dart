// lib/core/errors/failures.dart

abstract class Failure {
  final String message;
  const Failure(this.message);
}

class LocalDbFailure extends Failure {
  const LocalDbFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class DuplicateEntryFailure extends Failure {
  const DuplicateEntryFailure(super.message);
}

class CapacityExceededFailure extends Failure {
  const CapacityExceededFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

class FirebaseFailure extends Failure {
  const FirebaseFailure(super.message);
}
