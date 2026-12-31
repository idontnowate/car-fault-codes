import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'transport.dart';

class PairedDevice {
  const PairedDevice(this.name, this.address);
  final String name;
  final String address;

  /// names that ELM327 adapters usually carry
  bool get looksLikeAdapter => RegExp(r'obd|elm|v-?link|vgate|icar|scan|car|kw90|diag|viecar|konnwei', caseSensitive: false).hasMatch(name);
}

enum BluetoothState { unsupported, off, denied, ready }

/// The Android side (CarLink.kt): Bluetooth serial connection, and using a Wi-Fi that has no internet.
abstract final class CarLink {
  static const _calls = MethodChannel('app.kashif/link');

  /// One stream for the life of the app: with a new one for each connection, closing the old
  /// connection would also cut the new one off.
  static final _input = const EventChannel('app.kashif/link/input').receiveBroadcastStream();

  static bool get hasBluetooth => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static bool get hasWifi => !kIsWeb;

  static Future<BluetoothState> bluetoothState() async {
    if (!hasBluetooth) return BluetoothState.unsupported;
    return BluetoothState.values.byName(await _calls.invokeMethod<String>('bluetoothState') ?? 'unsupported');
  }

  /// Asks for the "nearby devices" permission. False when the user refuses.
  static Future<bool> askPermission() async => await _calls.invokeMethod<bool>('askPermission') ?? false;

  static Future<List<PairedDevice>> pairedDevices() async {
    final list = await _calls.invokeListMethod<Map<Object?, Object?>>('pairedDevices') ?? const [];
    final out = [for (final d in list) PairedDevice(d['name'] as String? ?? '', d['address']! as String)];
    out.sort((a, b) => a.looksLikeAdapter == b.looksLikeAdapter ? a.name.compareTo(b.name) : (a.looksLikeAdapter ? -1 : 1));
    return out;
  }

  /// Shows the phone's list of apps to send [text] with. False where there is none.
  static Future<bool> share(String text) async {
    if (!hasBluetooth) return false;
    try {
      await _calls.invokeMethod<void>('share', text);
      return true;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false; // unit tests
    }
  }

  /// Keeps the screen on while the gauges are shown.
  static Future<void> keepAwake(bool on) async {
    if (!hasBluetooth) return;
    try {
      await _calls.invokeMethod<void>('keepAwake', on);
    } on MissingPluginException {
      // unit tests
    }
  }

  static Future<void> openBluetoothSettings() => _calls.invokeMethod('openBluetoothSettings');
  static Future<void> openAppSettings() => _calls.invokeMethod('openAppSettings');

  /// Adapters' Wi-Fi has no internet, so Android would send the connection over mobile data.
  /// This ties the app to the Wi-Fi while a car is read.
  static Future<void> useWifi(bool on) async {
    if (!hasBluetooth) return;
    try {
      await _calls.invokeMethod<bool>('useWifi', on);
    } on PlatformException {
      // the connection attempt that follows reports the problem
    } on MissingPluginException {
      // unit tests
    }
  }

  static Future<ObdTransport> connectBluetooth(PairedDevice device) async {
    final input = StreamController<List<int>>();
    final sub = _input.listen((e) => input.add(e as Uint8List), onError: input.addError, onDone: input.close);
    try {
      return _BluetoothTransport(await _calls.invokeMethod<int>('connect', device.address), input, sub);
    } on PlatformException catch (e) {
      unawaited(sub.cancel());
      unawaited(input.close());
      throw ObdException(e.code == 'denied' ? ObdProblem.bluetoothDenied : (e.code == 'off' ? ObdProblem.bluetoothOff : ObdProblem.noAdapter), e.message ?? '');
    }
  }

  /// Ends a connection attempt that is still running; it can take half a minute otherwise.
  static Future<void> abortBluetooth() => _calls.invokeMethod('disconnect');
}

class _BluetoothTransport implements ObdTransport {
  _BluetoothTransport(this._id, this._controller, this._sub);
  final int? _id;
  final StreamController<List<int>> _controller;
  final StreamSubscription<Object?> _sub;

  @override
  Stream<List<int>> get input => _controller.stream;

  @override
  Future<void> write(List<int> bytes) => CarLink._calls.invokeMethod('write', Uint8List.fromList(bytes));

  @override
  Future<void> close() async {
    await CarLink._calls.invokeMethod<void>('disconnect', _id);
    unawaited(_sub.cancel());
    if (!_controller.isClosed) unawaited(_controller.close());
  }
}
