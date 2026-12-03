sealed class Failure {
  final String message;

  const Failure(this.message);
}

final class BleFailure extends Failure {
  const BleFailure(super.message);
}

final class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message);
}
