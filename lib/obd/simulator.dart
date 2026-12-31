import 'dart:async';
import 'dart:math';

import 'transport.dart';

/// One computer of a pretend car.
class SimulatedEcu {
  SimulatedEcu(this.address, {List<String> stored = const [], List<String> pending = const [], List<String> permanent = const [], this.vin})
      : stored = [...stored],
        pending = [...pending],
        permanent = [...permanent];

  /// last byte of the sender's address: 0x10 engine, 0x18 gearbox
  final int address;
  final List<String> stored;
  final List<String> pending;
  final List<String> permanent;
  final String? vin;
}

/// Behaves like an ELM327 plugged into a car. Used for "try it without a car" and for the tests.
class SimulatedAdapter implements ObdTransport {
  SimulatedAdapter({required this.ecus, this.protocol = '6', this.ignitionOn = true, this.engineRunning = false, this.pace = Duration.zero, this.splitAnswers = false});

  /// The car shown to people who want to look around before buying an adapter.
  factory SimulatedAdapter.demo() => SimulatedAdapter(
        pace: const Duration(milliseconds: 260),
        ecus: [
          SimulatedEcu(0x10, stored: ['P0301', 'P0171', 'P0420'], pending: ['P0442'], permanent: ['P0420'], vin: 'JTD00000000000001'),
          SimulatedEcu(0x18),
        ],
      );

  final List<SimulatedEcu> ecus;

  /// ELM327 protocol digit: 3 ISO 9141, 6 CAN 11 bit, 7 CAN 29 bit
  final String protocol;
  bool ignitionOn;
  bool engineRunning;
  final Duration pace;

  /// hand the answer over in small random pieces, the way a radio link does
  final bool splitAnswers;

  final _out = StreamController<List<int>>();
  final _random = Random(7);
  final received = <String>[];
  String _line = '';
  bool _echo = true, _feeds = true, _spaces = true, _headers = false;
  bool _searched = false;

  bool get _can => '6789'.contains(protocol);

  /// Seconds the pretend car has been driving. It goes on with every value asked for, so that tests
  /// always see the same drive.
  double _seconds = 0;

  @override
  Stream<List<int>> get input => _out.stream;

  @override
  Future<void> write(List<int> bytes) async {
    for (final b in bytes) {
      if (b != 13) {
        _line += String.fromCharCode(b);
        continue;
      }
      final command = _line.replaceAll(' ', '').toUpperCase();
      _line = '';
      received.add(command);
      final echo = _echo ? '$command\r' : '';
      final lines = _answer(command);
      final end = _feeds ? '\r\n' : '\r';
      // a single value comes back much faster than a list of codes
      _say('$echo${lines.map((l) => '$l$end').join()}$end>', _drive.containsKey(command) ? pace ~/ 6 : pace);
    }
  }

  Future<void> _say(String text, Duration wait) async {
    if (wait > Duration.zero) await Future<void>.delayed(wait);
    if (_out.isClosed) return;
    var rest = text.codeUnits;
    while (splitAnswers && rest.length > 1) {
      final n = 1 + _random.nextInt(min(9, rest.length - 1));
      _out.add(rest.sublist(0, n));
      rest = rest.sublist(n);
      await Future<void>.delayed(Duration.zero);
      if (_out.isClosed) return;
    }
    _out.add(rest);
  }

  List<String> _answer(String c) {
    if (c.startsWith('AT')) return _setting(c.substring(2));
    if (!RegExp(r'^[0-9A-F]+$').hasMatch(c)) return ['?'];
    if (!ignitionOn) return ['SEARCHING...', 'UNABLE TO CONNECT'];
    final lines = [
      if (!_searched) _can ? 'SEARCHING...' : 'BUS INIT: OK',
      for (final e in ecus)
        for (final data in _service(e, c)) ...(_can ? _canLines(e, data) : [_print([0x48, 0x6B, e.address, ...data], checksum: true)]),
    ];
    final answered = lines.length > (_searched ? 0 : 1);
    _searched = true;
    return answered ? lines : ['NO DATA'];
  }

  List<String> _setting(String c) {
    switch (c) {
      case 'Z' || 'WS':
        _echo = _feeds = _spaces = true;
        _headers = _searched = false;
        return ['', 'ELM327 v1.5'];
      case 'I':
        return ['ELM327 v1.5'];
      case 'E0' || 'E1':
        _echo = c == 'E1';
      case 'L0' || 'L1':
        _feeds = c == 'L1';
      case 'S0' || 'S1':
        _spaces = c == 'S1';
      case 'H0' || 'H1':
        _headers = c == 'H1';
      case 'SP0':
        _searched = false;
      case 'DPN':
        return ['A$protocol'];
      case 'RV':
        return [engineRunning ? '14.1V' : '12.4V'];
      default:
        return ['?'];
    }
    return ['OK'];
  }

  /// Answers of one computer to one request, each starting with the service byte.
  List<List<int>> _service(SimulatedEcu e, String request) {
    switch (request) {
      // which values there are: the engine names those of [_drive] and a few more, the gearbox only the speed
      case '0100':
        return [[0x41, 0, ...(e.address == 0x10 ? const [0xBE, 0x3E, 0xA8, 0x13] : const [0x80, 0x08, 0, 0])]];
      case '0120' when e.address == 0x10:
        return [[0x41, 0x20, 0, 2, 0, 1]];
      case '0140' when e.address == 0x10:
        return [[0x41, 0x40, 0x40, 0, 0, 0]];
      case _ when _drive.containsKey(request) && e.address == 0x10:
        _seconds += .045;
        final value = _drive[request]!(_seconds);
        final pid = int.parse(request.substring(2), radix: 16);
        return [[0x41, pid, if (pid == 0x0C || pid == 0x42) value >> 8, value & 255]];
      case '0101':
        return [[0x41, 1, (e.stored.isEmpty ? 0 : 0x80) | e.stored.length, 7, 0x65, 0]];
      case '03':
        return _codes(0x43, e.stored);
      case '07':
        return _codes(0x47, e.pending);
      case '0A':
        return _can ? _codes(0x4A, e.permanent) : [];
      case '0902':
        final vin = e.vin?.codeUnits;
        if (vin == null) return [];
        if (_can) return [[0x49, 2, 1, ...vin]];
        final padded = [0, 0, 0, ...vin];
        return [for (var i = 0; i < 5; i++) [0x49, 2, i + 1, ...padded.sublist(i * 4, i * 4 + 4)]];
      case '04':
        if (engineRunning) return [[0x7F, 4, 0x22]];
        e.stored.clear();
        e.pending.clear();
        return [[0x44]];
    }
    return [];
  }

  List<List<int>> _codes(int reply, List<String> codes) {
    final bytes = [
      for (final c in codes) ...['PCBU'.indexOf(c[0]) << 6 | int.parse(c.substring(1, 3), radix: 16), int.parse(c.substring(3), radix: 16)],
    ];
    if (_can) return [[reply, codes.length, ...bytes]];
    // older protocols: always three codes per message, filled up with zeros
    return [
      for (var i = 0; i == 0 || i < bytes.length; i += 6) [reply, for (var j = i; j < i + 6; j++) j < bytes.length ? bytes[j] : 0],
    ];
  }

  List<String> _canLines(SimulatedEcu e, List<int> data) {
    List<int> pad(List<int> f) => [...f, for (var i = f.length; i < 8; i++) 0];
    final frames = data.length <= 7
        ? [pad([data.length, ...data])]
        : [
            [0x10 | data.length >> 8, data.length & 255, ...data.take(6)],
            for (var i = 6, n = 1; i < data.length; i += 7, n++) pad([0x20 | n & 15, ...data.skip(i).take(7)]),
          ];
    final eleven = protocol == '6' || protocol == '8';
    return [
      for (final f in frames)
        eleven ? '7E${(e.address & 15).toRadixString(16).toUpperCase() == '0' ? '8' : '9'}${_spaces ? ' ' : ''}${_print(f)}' : _print([0x18, 0xDA, 0xF1, e.address, ...f]),
    ];
  }

  String _print(List<int> bytes, {bool checksum = false}) {
    var all = checksum ? [...bytes, bytes.fold(0, (a, b) => a + b) & 255] : bytes;
    if (!_headers) all = checksum ? all.sublist(3, all.length - 1) : all;
    return all.map((b) => b.toRadixString(16).toUpperCase().padLeft(2, '0')).join(_spaces ? ' ' : '');
  }

  @override
  Future<void> close() async {
    if (!_out.isClosed) unawaited(_out.close());
  }
}

/// One round of the pretend drive, 46 seconds: waiting, up to 95 km/h through five gears, a while
/// on the road, and braking to a stop. It begins shortly before the car moves off, so that nobody has
/// to wait for it. The values are the raw numbers a car would send.
({double speed, double rpm, double pedal, double load}) _moment(double seconds) {
  final t = (seconds + 3) % 46;
  double ease(double x) => x * x * (3 - 2 * x);
  final speed = switch (t) {
    < 5 => 0.0,
    < 23 => 95 * ease((t - 5) / 18),
    < 33 => 95 + 1.5 * sin(t),
    < 43 => 95 * (1 - ease((t - 33) / 10)),
    _ => 0.0,
  };
  final gear = speed < 18 ? 130 : (speed < 38 ? 72 : (speed < 60 ? 48 : (speed < 80 ? 36 : 27)));
  final rpm = max(780 + 18 * sin(seconds * 3), speed * gear);
  final (pedal, load) = switch (t) {
    < 5 => (13.0, 24.0),
    < 23 => (44 + 5 * sin(t), 63 + 4 * sin(t * 1.7)),
    < 33 => (22 + sin(t), 35 + 2 * sin(t * 2)),
    < 43 => (12.0, 9.0),
    _ => (13.0, 24.0),
  };
  return (speed: speed, rpm: rpm, pedal: pedal, load: load);
}

final _drive = <String, int Function(double seconds)>{
  '010C': (s) => (_moment(s).rpm * 4).round(),
  '010D': (s) => _moment(s).speed.round(),
  '0104': (s) => (_moment(s).load * 2.55).round(),
  '0111': (s) => (_moment(s).pedal * 2.55).round(),
  '0105': (s) => 40 + (s < 60 ? 74 + 17 * s / 60 : 91 + sin(s / 9)).round(),
  '010F': (s) => 40 + 36 - (_moment(s).speed / 20).round(),
  '010B': (s) => (18 + _moment(s).load * .85).round(),
  '010E': (s) => ((12 + _moment(s).rpm / 160 + 64) * 2).round(),
  '0106': (s) => 128 + (5 * sin(s * 2.1)).round(),
  '0107': (_) => 150, // +17 %: the lean mixture of its code P0171
  '012F': (_) => 117,
  '0142': (s) => 14100 + (60 * sin(s * 1.3)).round(),
};
