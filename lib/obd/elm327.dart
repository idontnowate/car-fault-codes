import 'dart:async';

import 'live.dart';
import 'protocol.dart';
import 'transport.dart';

/// Steps shown while a car is read.
enum ReadStep { adapter, car, codes, vin }

/// Result of one reading.
class CarReading {
  const CarReading({
    required this.stored,
    required this.pending,
    required this.permanent,
    required this.lamp,
    required this.vin,
    required this.voltage,
    required this.protocol,
    required this.adapter,
    required this.incomplete,
  });
  final List<String> stored;

  /// null when the car did not answer this request (older cars often do not know it)
  final List<String>? pending;
  final List<String>? permanent;

  /// check-engine lamp commanded on, null when unknown
  final bool? lamp;

  final String? vin;
  final String? voltage;
  final String protocol;
  final String adapter;

  /// an answer was cut off even after a second try, or the car says it has more codes than arrived
  final bool incomplete;
}

/// Talks to an ELM327 adapter: one command at a time, each answer ends with ">".
class Elm327 {
  Elm327(this._link, {this.timeout = const Duration(seconds: 6), this.searchTimeout = const Duration(seconds: 25)}) {
    _sub = _link.input.listen(_received, onError: (Object e) => _broken('$e'), onDone: () => _broken('closed'), cancelOnError: true);
  }

  final ObdTransport _link;

  /// for a normal command
  final Duration timeout;

  /// for the first request, while the adapter tries one protocol after the other
  final Duration searchTimeout;

  late final StreamSubscription<List<int>> _sub;
  final _buffer = StringBuffer();
  Completer<String>? _waiting;
  bool _lost = false;
  String _adapter = '';
  String? _protocol;

  /// Everything sent and received, to help when a reading fails.
  final log = <String>[];

  void _note(String line) {
    log.add(line);
    if (log.length > 600) log.removeRange(200, 400); // the gauges ask without end; the beginning says most
  }

  String? get protocol => _protocol;
  bool get lost => _lost;

  void _received(List<int> bytes) {
    for (final b in bytes) {
      if (b == 0 || b > 127) continue; // noise the data sheet says to ignore
      if (b == 0x3E) {
        final text = _buffer.toString();
        _buffer.clear();
        final w = _waiting;
        _waiting = null;
        w?.complete(text);
      } else {
        _buffer.writeCharCode(b);
      }
    }
  }

  void _broken(String why) {
    if (_lost) return;
    _lost = true;
    _note('! $why');
    final w = _waiting;
    _waiting = null;
    w?.completeError(ObdException(ObdProblem.lostLink, why));
  }

  /// Sends one command and returns the text up to the prompt.
  Future<String> send(String command, {Duration? wait}) async {
    if (_lost) throw const ObdException(ObdProblem.lostLink);
    assert(_waiting == null, 'one command at a time');
    _buffer.clear();
    final done = _waiting = Completer<String>()..future.ignore(); // the link may break before anyone waits for it
    _note('> $command');
    try {
      await _link.write('$command\r'.codeUnits);
    } catch (e) {
      _broken('$e');
    }
    final String text;
    try {
      text = await done.future.timeout(wait ?? timeout);
    } on TimeoutException {
      _waiting = null;
      _note('! no answer');
      rethrow;
    }
    var clean = text.replaceAll(RegExp(r'[\r\n]+'), '\n').trim();
    // the echo, until ATE0 has been accepted
    if (clean.toUpperCase().startsWith(command.toUpperCase())) clean = clean.substring(command.length).trim();
    _note(clean.isEmpty ? '(empty)' : clean);
    return clean;
  }

  /// Resets the adapter and sets the output format. Throws [ObdProblem.notElm] when nothing sensible answers.
  Future<void> open() async {
    var hello = '';
    for (var attempt = 0; attempt < 3 && !hello.toUpperCase().contains('ELM'); attempt++) {
      try {
        hello = await send(attempt == 1 ? 'ATWS' : 'ATZ', wait: timeout * 2 ~/ 3);
        if (!hello.toUpperCase().contains('ELM')) hello = await send('ATI', wait: timeout ~/ 3);
      } on TimeoutException {
        // some adapters swallow the first command after connecting
      }
    }
    if (hello.isEmpty) throw const ObdException(ObdProblem.notElm);
    for (final c in const ['ATE0', 'ATL0', 'ATS0', 'ATH1', 'ATSP0']) {
      final String answer;
      try {
        answer = await send(c);
      } on TimeoutException {
        throw ObdException(ObdProblem.notElm, c);
      }
      // the parser copes with spaces and line feeds, but it needs the headers
      if (c == 'ATH1' && !answer.toUpperCase().contains('OK')) throw ObdException(ObdProblem.notElm, '$c: $answer');
    }
    _adapter = RegExp(r'ELM\s?327[^\n]*', caseSensitive: false).firstMatch(hello)?[0]?.trim() ?? hello.split('\n').last;
  }

  /// Finds the car's protocol. Throws [ObdProblem.noCar] when no computer answers.
  Future<void> findCar() async {
    var reply = const ObdReply([]);
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        reply = parseReply(await send('0100', wait: searchTimeout), null);
      } on TimeoutException {
        await _wake();
        continue;
      }
      if (reply.messages.any((m) => m.data.isNotEmpty && m.data[0] == 0x41)) break;
    }
    if (!reply.messages.any((m) => m.data.isNotEmpty && m.data[0] == 0x41)) {
      throw ObdException(ObdProblem.noCar, reply.error ?? '');
    }
    try {
      final p = (await send('ATDPN')).toUpperCase();
      final m = RegExp(r'^A?([1-9A-C])$').firstMatch(p.split('\n').last.trim());
      _protocol = m?[1];
    } on TimeoutException {
      _protocol = null; // the parser then tells by the shape of the lines
    }
  }

  /// Any character interrupts a request that takes too long. A bare return would repeat the last
  /// command, so a harmless one is sent, and what is left of both answers is thrown away.
  Future<void> _wake() async {
    try {
      await send('ATI', wait: timeout ~/ 2);
    } on TimeoutException {
      throw const ObdException(ObdProblem.lostLink, 'no answer');
    }
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }

  Future<ObdReply> _ask(String request) async {
    var reply = const ObdReply([]);
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        reply = parseReply(await send(request, wait: timeout * 2), _protocol);
      } on TimeoutException {
        await _wake();
        continue;
      }
      final busy = reply.messages.any((m) => m.data.length > 2 && m.data[0] == 0x7F && m.data[2] == 0x78);
      final retry = busy && reply.messages.length == 1 || reply.incomplete || const ['DATA ERROR', 'RX ERROR', 'BUFFER FULL', 'STOPPED', 'BUS BUSY', 'CAN ERROR', 'BUS ERROR'].contains(reply.error);
      if (!retry) break;
    }
    return reply;
  }

  /// Reads everything there is to know about the faults.
  Future<CarReading> read({void Function(ReadStep step)? onStep}) async {
    onStep?.call(ReadStep.adapter);
    if (_adapter.isEmpty) await open();
    onStep?.call(ReadStep.car);
    if (_protocol == null) await findCar();
    onStep?.call(ReadStep.codes);
    var incomplete = false;
    var received = 0;
    final monitor = readMonitor(await _ask('0101'));

    Future<List<String>?> codes(int service) async {
      final reply = await _ask(service.toRadixString(16).toUpperCase().padLeft(2, '0'));
      incomplete |= reply.incomplete;
      final answered = reply.messages.any((m) => m.data.isNotEmpty && m.data[0] == service + 0x40);
      if (!answered) return null;
      final list = readDtcs(reply, service, _protocol);
      if (service == 3) received = list.length;
      return list.toSet().toList(); // two computers can report the same code
    }

    final stored = await codes(3);
    if (stored == null && monitor == null) throw const ObdException(ObdProblem.noCar, 'no answer to 03');
    final pending = await codes(7);
    final permanent = await codes(10);
    onStep?.call(ReadStep.vin);
    final vin = readVin(await _ask('0902'));
    final volts = RegExp(r'\d+\.\d+').firstMatch(await _optional('ATRV'))?[0];
    return CarReading(
      stored: stored ?? const [],
      pending: pending?.where((c) => !(stored ?? const []).contains(c)).toList(),
      permanent: permanent,
      lamp: monitor?.lamp,
      vin: vin,
      voltage: volts,
      protocol: protocolName(_protocol),
      adapter: _adapter,
      incomplete: incomplete || (monitor?.count ?? 0) > received,
    );
  }

  /// The numbers of the values this car can report while it runs. Each answer covers 32 of them
  /// and says whether there are more.
  Future<Set<int>> supported() async {
    final known = <int>{};
    for (var from = 0; from == 0 || from < 0x60 && known.contains(from); from += 0x20) {
      known.addAll(readSupported(await _ask('01${from.toRadixString(16).padLeft(2, '0')}'), from));
    }
    return known;
  }

  /// One value as it is now, or null when the car does not give it.
  Future<double?> value(Live item) async => readLive(await _ask(item.request), item);

  Future<String> _optional(String command) async {
    try {
      return await send(command);
    } on TimeoutException {
      return '';
    }
  }

  /// Erases the codes and switches the lamp off (service 04).
  Future<void> clear() async {
    final reply = await _ask('04');
    if (!reply.messages.any((m) => m.data.isNotEmpty && m.data[0] == 0x44)) {
      throw ObdException(ObdProblem.clearRefused, reply.messages.isEmpty ? (reply.error ?? '') : '${reply.messages.first}');
    }
  }

  Future<void> close() async {
    _broken('closed'); // also ends a question that still waits
    unawaited(_sub.cancel()); // closing the link must not depend on it
    await _link.close();
  }
}
