import 'dart:async';
import 'dart:io';

import 'platform.dart';
import 'transport.dart';

/// Wi-Fi adapters open their own network and answer on one TCP port, usually 192.168.0.10:35000.
Future<ObdTransport> connectWifi(String host, int port) async {
  await CarLink.useWifi(true);
  try {
    final socket = await Socket.connect(host, port, timeout: const Duration(seconds: 7));
    socket.setOption(SocketOption.tcpNoDelay, true);
    return _WifiTransport(socket);
  } on SocketException catch (e) {
    await CarLink.useWifi(false);
    throw ObdException(ObdProblem.noAdapter, e.osError?.message ?? e.message);
  }
}

class _WifiTransport implements ObdTransport {
  _WifiTransport(this._socket) {
    unawaited(_socket.done.then((_) {}, onError: (_) {})); // write errors also reach the input stream
  }
  final Socket _socket;

  @override
  Stream<List<int>> get input => _socket;

  @override
  Future<void> write(List<int> bytes) async => _socket.add(bytes);

  @override
  Future<void> close() async {
    _socket.destroy();
    await CarLink.useWifi(false);
  }
}
