import 'dart:async';

import 'package:flutter/foundation.dart';

import 'elm327.dart';
import 'live.dart';
import 'platform.dart';
import 'simulator.dart';
import 'transport.dart';
import 'wifi.dart';

enum ScanPhase { idle, working, done, failed }

/// Runs a reading from choosing the adapter to the list of codes, and keeps the link open
/// so that the car can be read again or cleared.
class ScanController extends ChangeNotifier {
  ScanPhase phase = ScanPhase.idle;
  ReadStep step = ReadStep.adapter;
  CarReading? reading;
  DateTime? readAt;
  ObdException? problem;

  /// the pretend car is shown, not a real one
  bool demo = false;

  /// the last connection was tried over Wi-Fi
  bool wifi = false;
  bool clearing = false;

  Elm327? _elm;
  LiveFeed? _live;
  Future<void>? _closing;
  Future<ObdTransport> Function()? _connect;
  Future<void> Function()? _abort;
  bool _connecting = false;
  int _run = 0;
  List<String> _oldLog = const [];

  List<String> get log => _elm?.log ?? _oldLog;
  bool get connected => _elm != null;

  Future<void> bluetooth(PairedDevice device) => _start(() => CarLink.connectBluetooth(device), abort: CarLink.abortBluetooth);

  Future<void> overWifi(String host, int port) => _start(() => connectWifi(host, port), wifi: true);

  Future<void> tryWithoutCar() => _start(() async => SimulatedAdapter.demo(), demo: true);

  Future<void> _start(Future<ObdTransport> Function() connect, {Future<void> Function()? abort, bool demo = false, bool wifi = false}) async {
    await _drop();
    this.demo = demo;
    this.wifi = wifi;
    _connect = connect;
    _abort = abort;
    await read();
  }

  /// Starts reading the values of the running car, or null when there is no link.
  LiveFeed? openLive() {
    final elm = _elm;
    if (elm == null || phase != ScanPhase.done || clearing) return null;
    final before = closeLive();
    return (_live = LiveFeed(elm))..start(before);
  }

  /// The adapter answers one question at a time, so the gauges let go of it first.
  Future<void> closeLive() {
    final live = _live;
    if (live == null) return _closing ?? Future.value(); // the last question may still be on its way
    _live = null;
    return _closing = live.stop().whenComplete(live.dispose);
  }

  /// Reads the car, connecting first when there is no link. Returns true when a new reading is ready.
  Future<bool> read() async {
    final connect = _connect;
    if (connect == null || phase == ScanPhase.working) return false;
    final run = ++_run;
    phase = ScanPhase.working;
    step = ReadStep.adapter;
    problem = null;
    notifyListeners();
    await closeLive();
    if (_elm?.lost ?? false) await _drop(); // it broke meanwhile: connect again
    if (run != _run) return false;
    try {
      var elm = _elm;
      if (elm == null) {
        _connecting = true;
        final link = await connect();
        if (run != _run) {
          await link.close(); // cancelled meanwhile
          return false;
        }
        _connecting = false;
        elm = _elm = Elm327(link);
      }
      final result = await elm.read(
        onStep: (s) {
          if (run != _run) return;
          step = s;
          notifyListeners();
        },
      );
      if (run != _run) return false;
      reading = result;
      readAt = DateTime.now();
      phase = ScanPhase.done;
      notifyListeners();
      return true;
    } catch (e) {
      if (run != _run) return false;
      _connecting = false;
      await _fail(e);
      return false;
    }
  }

  /// Erases the codes and reads again.
  Future<bool> clear() async {
    final elm = _elm;
    if (elm == null || clearing) return false;
    final run = _run;
    clearing = true;
    problem = null;
    notifyListeners();
    try {
      await closeLive();
      await elm.clear();
      // the computers need a moment before they answer again
      await Future<void>.delayed(demo ? Duration.zero : const Duration(seconds: 2));
      clearing = false;
      if (run != _run) return false;
      return await read();
    } on ObdException catch (e) {
      clearing = false;
      if (run != _run) return false;
      if (e.problem == ObdProblem.clearRefused) {
        problem = e; // the reading stays on the screen
        notifyListeners();
      } else {
        await _fail(e);
      }
      return false;
    }
  }

  Future<void> _fail(Object e) async {
    problem = e is ObdException ? e : ObdException(ObdProblem.lostLink, '$e');
    phase = ScanPhase.failed;
    await _drop();
    notifyListeners();
  }

  /// Closes the link, or ends the attempt to open one.
  Future<void> _drop() async {
    final old = _elm, connecting = _connecting;
    _elm = null;
    unawaited(closeLive()); // closing the link ends its last question
    _connecting = false;
    if (old != null) _oldLog = [...old.log];
    try {
      if (old != null) {
        await old.close();
      } else if (connecting) {
        await _abort?.call();
      }
    } catch (_) {
      // the link is gone already
    }
  }

  /// Stops whatever is going on and returns to the start.
  Future<void> stop() async {
    _run++;
    phase = ScanPhase.idle;
    reading = null;
    problem = null;
    clearing = false;
    _connect = null;
    notifyListeners();
    await _drop();
  }

  @override
  void dispose() {
    _run++;
    unawaited(_drop());
    super.dispose();
  }
}

/// Lets the tests put their own car behind the controller.
@visibleForTesting
abstract final class ScanControllerProbe {
  static void connect(ScanController scan, Future<ObdTransport> Function() link) => scan._connect = link;
}
