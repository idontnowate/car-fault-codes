import 'transport.dart';

/// Browsers cannot open plain network connections.
Future<ObdTransport> connectWifi(String host, int port) async => throw const ObdException(ObdProblem.noAdapter, 'not available here');
