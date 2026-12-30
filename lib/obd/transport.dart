import 'dart:async';

/// A byte pipe to the adapter. Everything above it is the same for Bluetooth and Wi-Fi.
abstract class ObdTransport {
  Stream<List<int>> get input;
  Future<void> write(List<int> bytes);
  Future<void> close();
}

/// What went wrong, in a form the screen can explain.
enum ObdProblem {
  /// Bluetooth is switched off or not allowed
  bluetoothOff,
  bluetoothDenied,

  /// the adapter could not be reached
  noAdapter,

  /// connected, but nothing that speaks ELM327 answered
  notElm,

  /// the adapter works, the car's computer does not answer
  noCar,

  /// the link broke in the middle
  lostLink,

  /// the car refused to clear the codes
  clearRefused,
}

class ObdException implements Exception {
  const ObdException(this.problem, [this.detail = '']);
  final ObdProblem problem;
  final String detail;

  @override
  String toString() => 'ObdException(${problem.name}${detail.isEmpty ? '' : ': $detail'})';
}
