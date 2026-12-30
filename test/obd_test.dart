import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kashif_aatal/obd/elm327.dart';
import 'package:kashif_aatal/obd/protocol.dart';
import 'package:kashif_aatal/obd/simulator.dart';
import 'package:kashif_aatal/obd/transport.dart';
import 'package:kashif_aatal/obd/wifi_io.dart';

Matcher problem(ObdProblem p) => throwsA(isA<ObdException>().having((e) => e.problem, 'problem', p));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized(); // the Wi-Fi link asks the Android side first
  group('code bytes', () {
    final cases = {(0x03, 0x01): 'P0301', (0x01, 0x33): 'P0133', (0x04, 0x20): 'P0420', (0x2B, 0xAD): 'P2BAD', (0x41, 0x23): 'C0123', (0x92, 0x34): 'B1234', (0xC1, 0x00): 'U0100', (0x0A, 0x80): 'P0A80', (0xFF, 0xFF): 'U3FFF', (0, 0): null};
    cases.forEach((bytes, code) => test('$code', () => expect(decodeDtc(bytes.$1, bytes.$2), code)));
  });

  group('answers as printed in the ELM327 data sheet', () {
    test('J1850: one code', () {
      final r = parseReply('48 6B 10 43 01 33 00 00 00 00 C2\r\n\r\n>', '2');
      expect(readDtcs(r, 3, '2'), ['P0133']);
    });

    test('J1850: chassis number in five pieces', () {
      final r = parseReply('''
87 F1 10 49 02 01 00 00 00 31 00
87 F1 10 49 02 02 44 34 47 50 00
87 F1 10 49 02 03 30 30 52 35 00
87 F1 10 49 02 04 35 42 31 32 00
87 F1 10 49 02 05 33 34 35 36 00''', '5');
      expect(readVin(r), '1D4GP00R55B123456');
    });

    test('CAN: chassis number in three frames', () {
      final r = parseReply('7E8 10 14 49 02 01 31 44 34\r7E8 21 47 50 30 30 52 35 35\r7E8 22 42 31 32 33 34 35 36\r\r', '6');
      expect(r.incomplete, isFalse);
      expect(readVin(r), '1D4GP00R55B123456');
    });
  });

  group('CAN answers', () {
    test('no codes', () {
      final r = parseReply('7E8024300\r7E9024300', '6');
      expect(r.messages, hasLength(2));
      expect(readDtcs(r, 3, '6'), isEmpty);
    });

    test('filler bytes after the codes are not codes', () {
      final r = parseReply('7E80443010301AAAA', '6');
      expect(readDtcs(r, 3, '6'), ['P0301']);
    });

    test('two computers with mixed up lines', () {
      final r = parseReply('7E8100C43050301 0302\r7E91008430307000701\r7E821030303040420\r7E92107310000000000', '6');
      expect(r.incomplete, isFalse);
      expect(readDtcs(r, 3, '6'), ['P0301', 'P0302', 'P0303', 'P0304', 'P0420', 'P0700', 'P0701', 'P0731']);
    });

    test('29-bit addresses', () {
      final r = parseReply('18DAF110 06 43 02 01 71 04 20 00', '7');
      expect(r.messages.single.ecu, '18DAF110');
      expect(readDtcs(r, 3, '7'), ['P0171', 'P0420']);
    });

    test('a lost frame is noticed', () {
      expect(parseReply('7E8101049020131\r7E822303030303030', '6').incomplete, isTrue);
      expect(parseReply('7E8100C430503010302', '6').incomplete, isTrue);
      expect(readDtcs(parseReply('7E8100C430503010302', '6'), 3, '6'), isEmpty);
    });

    test('long answers count past fifteen frames', () {
      final codes = [for (var i = 0; i < 60; i++) 'P${(0x300 + i).toRadixString(16).toUpperCase().padLeft(4, '0')}'];
      final elm = SimulatedAdapter(ecus: [SimulatedEcu(0x10, stored: codes)]);
      return _reading(elm).then((r) => expect(r.stored, codes));
    });
  });

  test('messages that are not data', () {
    expect(parseReply('SEARCHING...\rUNABLE TO CONNECT\r', null).error, 'UNABLE TO CONNECT');
    expect(parseReply('NO DATA', '6').noData, isTrue);
    expect(parseReply('BUS INIT: ...ERROR', null).error, 'BUS INIT: ...ERROR');
    expect(parseReply('?', null).error, '?');
    expect(parseReply('7E8 06 41 00 BE <DATA ERROR', '6').error, 'DATA ERROR');
    expect(parseReply('SEARCHING...\r7E8064100BE3EA81300', null).messages.single.data.first, 0x41);
    expect(parseReply('', '6').messages, isEmpty);
    expect(parseReply('garbage\u0001 7E', '6').messages, isEmpty);
  });

  test('broken text never throws', () {
    const pieces = ['7E8', '10', '2', '43', '0', 'FF', ' ', '\r', '18DAF110', '<', 'NO DATA', '486B10', ':', 'X'];
    for (var seed = 0; seed < 4000; seed++) {
      var n = seed;
      final text = StringBuffer();
      for (var i = 0; i < 9; i++) {
        n = (n * 1103515245 + 12345) & 0x7fffffff;
        text.write(pieces[n ~/ 65536 % pieces.length]);
      }
      for (final p in const [null, '3', '6', '7']) {
        final r = parseReply('$text', p);
        readDtcs(r, 3, p);
        readVin(r);
        readMonitor(r);
      }
    }
  });

  group('reading a simulated car', () {
    for (final (protocol, name) in const [('6', 'CAN 11/500'), ('7', 'CAN 29/500'), ('3', 'ISO 9141-2')]) {
      test('$name, answers in small pieces', () async {
        final r = await _reading(SimulatedAdapter(
          protocol: protocol,
          splitAnswers: true,
          ecus: [
            SimulatedEcu(0x10, stored: ['P0301', 'P0171', 'P0420', 'C0035', 'U0100'], pending: ['P0442', 'P0301'], permanent: ['P0420'], vin: 'JTD00000000000001'),
            SimulatedEcu(0x18, stored: ['P0700', 'P0171']),
          ],
        ));
        expect(r.stored, ['P0301', 'P0171', 'P0420', 'C0035', 'U0100', 'P0700']);
        expect(r.pending, ['P0442'], reason: 'codes that are already stored are not listed twice');
        expect(r.permanent, protocol == '3' ? null : ['P0420']);
        expect(r.lamp, isTrue);
        expect(r.incomplete, isFalse);
        expect(r.vin, 'JTD00000000000001');
        expect(r.voltage, '12.4');
        expect(r.protocol, name);
        expect(r.adapter, 'ELM327 v1.5');
      });

      test('$name, no codes', () async {
        final r = await _reading(SimulatedAdapter(protocol: protocol, ecus: [SimulatedEcu(0x10)]));
        expect(r.stored, isEmpty);
        expect(r.pending, isEmpty);
        expect(r.lamp, isFalse);
        expect(r.vin, isNull);
      });
    }

    test('clearing', () async {
      final link = SimulatedAdapter(ecus: [SimulatedEcu(0x10, stored: ['P0301'], permanent: ['P0420'])]);
      final elm = Elm327(link);
      expect((await elm.read()).stored, ['P0301']);
      await elm.clear();
      final after = await elm.read();
      expect(after.stored, isEmpty);
      expect(after.permanent, ['P0420'], reason: 'permanent codes stay');
      expect(link.received.where((c) => c == 'ATZ'), hasLength(1), reason: 'the second reading does not reset the adapter');
      await elm.close();
    });

    test('the car refuses to clear while the engine runs', () async {
      final elm = Elm327(SimulatedAdapter(engineRunning: true, ecus: [SimulatedEcu(0x10, stored: ['P0301'])]));
      await elm.read();
      await expectLater(elm.clear(), problem(ObdProblem.clearRefused));
      await elm.close();
    });

    test('ignition off', () => expectLater(_reading(SimulatedAdapter(ignitionOn: false, ecus: [SimulatedEcu(0x10)])), problem(ObdProblem.noCar)));

    test('steps are reported in order', () async {
      final steps = <ReadStep>[];
      final elm = Elm327(SimulatedAdapter(ecus: [SimulatedEcu(0x10)]));
      await elm.read(onStep: steps.add);
      expect(steps, ReadStep.values);
      await elm.close();
    });
  });

  group('trouble with the link', () {
    test('something that never answers', () async {
      final elm = Elm327(_Scripted((_) => null), timeout: const Duration(milliseconds: 50));
      await expectLater(elm.read(), problem(ObdProblem.notElm));
      await elm.close();
    }, timeout: const Timeout(Duration(seconds: 40)));

    test('the link breaks during a request', () async {
      late _Scripted link;
      link = _Scripted((c) {
        if (c != '0100') return c == 'ATZ' ? 'ELM327 v2.1' : 'OK';
        scheduleMicrotask(link.breakDown);
        return null;
      });
      final elm = Elm327(link);
      await expectLater(elm.read(), problem(ObdProblem.lostLink));
      await expectLater(elm.send('03'), problem(ObdProblem.lostLink));
      await elm.close();
    });

    test('an adapter without headers is refused', () async {
      final elm = Elm327(_Scripted((c) => c == 'ATZ' ? 'ELM327 v2.1' : (c == 'ATH1' ? '?' : 'OK')));
      await expectLater(elm.read(), problem(ObdProblem.notElm));
      await elm.close();
    });

    test('a request that hangs is interrupted, then repeated', () async {
      var asked = 0;
      final link = _Scripted((c) => switch (c) {
            'ATZ' || 'ATI' => 'ELM327 v1.5',
            '0100' => '7E8064100BE3EA81300',
            'ATDPN' => 'A6',
            '0101' => '7E8064101810765E500',
            '03' => ++asked == 1 ? null : '7E804430103010000',
            '07' => '7E8024700',
            '0A' || '0902' => 'NO DATA',
            _ => 'OK',
          });
      final elm = Elm327(link, timeout: const Duration(milliseconds: 60));
      final r = await elm.read();
      expect(r.stored, ['P0301']);
      expect(r.pending, isEmpty);
      expect(r.permanent, isNull);
      expect(link.commands, isNot(contains('')), reason: 'a bare return would repeat the last command');
      await elm.close();
    });

    test('fewer codes than the car says', () async {
      final elm = Elm327(_Scripted((c) => switch (c) {
            'ATZ' => 'ELM327 v1.5',
            '0100' => '7E8064100BE3EA81300',
            'ATDPN' => 'A6',
            '0101' => '7E8064101830765E500',
            '03' => '7E804430103010000',
            _ => 'NO DATA OK',
          }));
      expect((await elm.read()).incomplete, isTrue);
      await elm.close();
    });
  });

  test('over a real network connection', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((socket) {
      final adapter = SimulatedAdapter(splitAnswers: true, ecus: [SimulatedEcu(0x10, stored: ['P0128', 'P1135'], vin: 'JTD00000000000001')]);
      adapter.input.listen(socket.add);
      socket.listen(adapter.write, onDone: socket.destroy);
    });
    final elm = Elm327(await connectWifi('127.0.0.1', server.port));
    final r = await elm.read();
    expect(r.stored, ['P0128', 'P1135']);
    expect(r.vin, 'JTD00000000000001');
    await elm.close();
    await server.close();
  });

  test('no adapter at the address', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = server.port;
    await server.close();
    await expectLater(connectWifi('127.0.0.1', port), problem(ObdProblem.noAdapter));
  });
}

Future<CarReading> _reading(ObdTransport link) async {
  final elm = Elm327(link);
  try {
    return await elm.read();
  } finally {
    await elm.close();
  }
}

/// Answers each command from a function; null means silence.
class _Scripted implements ObdTransport {
  _Scripted(this.answer);
  final String? Function(String command) answer;
  final commands = <String>[];
  final _out = StreamController<List<int>>();

  void breakDown() => _out.addError('connection reset');

  @override
  Stream<List<int>> get input => _out.stream;

  @override
  Future<void> write(List<int> bytes) async {
    final c = String.fromCharCodes(bytes).trim();
    commands.add(c);
    final a = answer(c);
    if (a != null) scheduleMicrotask(() => _out.add('$a\r\r>'.codeUnits));
  }

  @override
  Future<void> close() async => unawaited(_out.close());
}
