import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kashif_aatal/data/models.dart';
import 'package:kashif_aatal/obd/elm327.dart';
import 'package:kashif_aatal/obd/live.dart';
import 'package:kashif_aatal/obd/protocol.dart';
import 'package:kashif_aatal/obd/scan_controller.dart';
import 'package:kashif_aatal/obd/simulator.dart';
import 'package:kashif_aatal/obd/transport.dart';
import 'package:kashif_aatal/ui/live_page.dart';
import 'package:kashif_aatal/ui/scan_page.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(prepare);

  double? read(Live item, String line, [String? protocol = '6']) => readLive(parseReply(line, protocol), item);

  group('decoding', () {
    // examples from the standard and from well-known data sheets
    final cases = <(Live, String, double)>[
      (Live.rpm, '7E804410C1AF8', 1726),
      (Live.speed, '7E803410D64', 100),
      (Live.coolant, '7E80341057B', 83),
      (Live.coolant, '7E803410500', -40),
      (Live.load, '7E8034104FF', 100),
      (Live.throttle, '7E803411180', 50.196),
      (Live.intake, '7E803410F41', 25),
      (Live.pressure, '7E803410B65', 101),
      (Live.airflow, '7E804411001A4', 4.2),
      (Live.fuelLevel, '7E803412F80', 50.196),
      (Live.voltage, '7E804414236B0', 14),
      (Live.timing, '7E803410E94', 10),
      (Live.shortTrim, '7E803410680', 0),
      (Live.longTrim, '7E8034107A0', 25),
      (Live.longTrim, '7E803410760', -25),
      (Live.oilTemp, '7E803415C82', 90),
    ];
    for (final (item, line, want) in cases) {
      test('${item.name} $want', () => expect(read(item, line), closeTo(want, .01)));
    }
    test('older protocols', () => expect(read(Live.rpm, '486B10410C1AF80A', '3'), 1726));
    test('the engine computer comes first when two answer', () => expect(read(Live.speed, '7E803410D50\n7E903410D51'), 80));
    test('nothing, and something else', () {
      expect(read(Live.rpm, 'NO DATA'), isNull);
      expect(read(Live.rpm, '7E803410D64'), isNull);
      expect(read(Live.rpm, '7E803410C1A'), isNull, reason: 'one byte is missing');
      expect(read(Live.rpm, '7E8037F0112'), isNull);
    });
    test('the list of known values', () {
      // the example of the standard: BE 1F A8 13
      final known = readSupported(parseReply('7E8064100BE1FA81300', '6'), 0);
      expect(known, {1, 3, 4, 5, 6, 7, 12, 13, 14, 15, 16, 17, 19, 21, 28, 31, 32});
    });
    test('requests', () => expect([Live.rpm.request, Live.coolant.request, Live.fuelLevel.request, Live.voltage.request], ['010C', '0105', '012F', '0142']));
  });

  test('what is worth a warning', () {
    (Severity, String)? j(Live i, double v, [bool running = true]) => i.judge(v, running: running);
    expect(j(Live.coolant, 92), isNull);
    expect(j(Live.coolant, 113)!.$1, Severity.high);
    expect(j(Live.coolant, 121)!.$1, Severity.critical);
    expect(j(Live.voltage, 14.1), isNull);
    expect(j(Live.voltage, 12.1)!.$2, 'الشحن واطي');
    expect(j(Live.voltage, 12.1, false), isNull, reason: 'normal while the engine is off');
    expect(j(Live.longTrim, 17)!.$2, 'خليط فقير');
    expect(j(Live.longTrim, -14)!.$2, 'خليط غني');
    expect(j(Live.shortTrim, 14), isNull, reason: 'it swings by itself');
  });

  test('the graph has round ends and does not blow up noise', () {
    expect(graphScale(Live.rpm, const []), (0, 8000));
    expect(graphScale(Live.rpm, const [775, 790]), (0, 1000));
    expect(graphScale(Live.rpm, const [790, 2900]), (0, 3000), reason: 'an amount begins at zero');
    expect(graphScale(Live.fuelLevel, const [45, 46]), (0, 60));
    expect(graphScale(Live.coolant, const [74, 91]), (70, 100));
    expect(graphScale(Live.shortTrim, const [-4, 4]), (-5, 5));
    for (final i in Live.values) {
      for (final v in [i.min, (i.min + i.max) / 2, i.max]) {
        final (low, high) = graphScale(i, [v]);
        expect(low <= v && high >= v && high > low, isTrue, reason: '${i.name} $v: $low to $high');
        if (i.amount) expect(low, 0, reason: i.name);
      }
    }
  });

  group('the pretend car', () {
    test('knows its values and drives a sensible round', () async {
      final elm = Elm327(SimulatedAdapter(ecus: [SimulatedEcu(0x10), SimulatedEcu(0x18)]));
      await elm.read();
      final known = await elm.supported();
      expect([for (final i in Live.values) if (!known.contains(i.pid)) i], [Live.airflow, Live.oilTemp], reason: 'many cars have a pressure sensor instead of the first, and few report the second');
      final seen = {for (final i in Live.values) i: <double>[]};
      for (var n = 0; n < 1200; n++) {
        for (final i in const [Live.rpm, Live.speed]) {
          seen[i]!.add((await elm.value(i))!);
        }
        final i = Live.values[n % Live.values.length];
        final v = await elm.value(i);
        known.contains(i.pid) ? seen[i]!.add(v!) : expect(v, isNull);
      }
      for (final MapEntry(key: i, value: v) in seen.entries) {
        for (final x in v) {
          expect(x, inInclusiveRange(i.min, i.max), reason: i.name);
        }
      }
      expect(seen[Live.speed]!.first, 0);
      expect(seen[Live.speed]!.reduce((a, b) => a > b ? a : b), inInclusiveRange(90, 100));
      expect(seen[Live.rpm]!.reduce((a, b) => a < b ? a : b), inInclusiveRange(700, 850));
      expect(seen[Live.rpm]!.reduce((a, b) => a > b ? a : b), inInclusiveRange(2200, 4000));
      expect(Live.longTrim.judge(seen[Live.longTrim]!.last, running: true)!.$2, 'خليط فقير', reason: 'fits its code P0171');
      await elm.close();
    });
  });

  group('the feed', () {
    Future<void> until(bool Function() what) async {
      for (var i = 0; i < 400 && !what(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      expect(what(), isTrue);
    }

    test('asks for one thing at a time, and lets go of the line for the next reading', () async {
      final car = _Counting(SimulatedAdapter(pace: const Duration(milliseconds: 12), ecus: [SimulatedEcu(0x10, stored: ['P0301'])]));
      final scan = _controller(car);
      await scan.read();
      final feed = scan.openLive()!;
      await until(() => feed.values.length > 5);
      expect(feed.running, isTrue);
      // back to the codes in the middle of a question
      await scan.read();
      expect(scan.phase, ScanPhase.done);
      expect(scan.reading!.stored, ['P0301']);
      final asked = car.commands.length;
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(car.commands.length, asked, reason: 'the gauges have stopped');
      // and the gauges again, twice in a row
      scan.openLive();
      final again = scan.openLive()!;
      await until(() => again.values.length > 3);
      await scan.clear();
      expect(scan.problem, isNull);
      expect(scan.reading!.stored, isEmpty);
      expect(car.most, 1, reason: 'never two questions at once');
      scan.dispose();
    });

    test('a value that does not come is left out', () async {
      final car = SimulatedAdapter(ecus: [SimulatedEcu(0x10)]);
      final elm = Elm327(_Edited(car, (c) => c == '0100' ? 'NO DATA' : (c == '010D' ? 'NO DATA' : null)));
      await elm.open();
      final feed = LiveFeed(elm)..start();
      await until(() => feed.ready && !feed.items.contains(Live.speed) && !feed.items.contains(Live.oilTemp));
      expect(feed.items, containsAll([Live.rpm, Live.coolant, Live.voltage]), reason: 'a car that does not list its values is asked for each');
      await feed.stop();
      await elm.close();
    });

    test('a broken link is reported once, and reading again connects anew', () async {
      final cars = <_Counting>[];
      final scan = ScanController();
      ScanControllerProbe.connect(scan, () async {
        cars.add(_Counting(SimulatedAdapter(pace: const Duration(milliseconds: 6), ecus: [SimulatedEcu(0x10, stored: ['P0128'])])));
        return cars.last;
      });
      await scan.read();
      final feed = scan.openLive()!;
      var told = 0;
      feed.addListener(() => told += feed.problem == null ? 0 : 1);
      await until(() => feed.values.length > 3);
      cars.last.breakDown();
      await until(() => feed.problem != null);
      expect(feed.problem!.problem, ObdProblem.lostLink);
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(told, 1);
      expect(scan.phase, ScanPhase.done, reason: 'the codes stay on the screen');
      await scan.read();
      expect(cars, hasLength(2));
      expect(scan.reading!.stored, ['P0128']);
      scan.dispose();
    });

    test('leaving while a question is on its way does not hold up the next connection', () async {
      final scan = ScanController();
      var silent = false;
      ScanControllerProbe.connect(scan, () async => _Edited(SimulatedAdapter(ecus: [SimulatedEcu(0x10)]), (c) => silent ? '' : null));
      await scan.read();
      final feed = scan.openLive()!;
      await until(() => feed.values.isNotEmpty);
      silent = true;
      await Future<void>.delayed(const Duration(milliseconds: 150));
      final t = Stopwatch()..start();
      await scan.stop();
      silent = false;
      await scan.tryWithoutCar();
      expect(scan.phase, ScanPhase.done);
      expect(t.elapsed, lessThan(const Duration(seconds: 6)), reason: 'it does not wait for the answer that never comes');
      scan.dispose();
    });

    test('keeps the last half minute', () async {
      final elm = Elm327(SimulatedAdapter(ecus: [SimulatedEcu(0x10)]));
      await elm.read();
      final time = _Time();
      LiveFeed.newClock = () => time;
      addTearDown(() => LiveFeed.newClock = Stopwatch.new);
      final feed = LiveFeed(elm)..start();
      feed.addListener(() => time.at += const Duration(seconds: 1));
      await until(() => time.at > const Duration(seconds: 45));
      await feed.stop();
      final past = feed.past(Live.rpm);
      expect(feed.now - past[1].$1, lessThanOrEqualTo(LiveFeed.span + const Duration(seconds: 2)));
      expect(past.length, inInclusiveRange(28, 34));
      await elm.close();
    }, timeout: const Timeout(Duration(seconds: 40)));
  });

  group('the page', () {
    Future<void> demo(WidgetTester tester, {Size size = const Size(390, 844), double text = 1, String look = 'dark'}) async {
      LiveFeed.newClock = tester.binding.clock.stopwatch;
      addTearDown(() => LiveFeed.newClock = Stopwatch.new);
      await start(tester, home: const ScanPage(), size: size, text: text, saved: {'look': look});
      await tester.scrollUntilVisible(find.text('جرّب على سيارة وهمية'), 200, scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('جرّب على سيارة وهمية'));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      await tester.scrollUntilVisible(find.text('العدادات المباشرة'), 200, scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(find.text('العدادات المباشرة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('العدادات المباشرة'));
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> leave(WidgetTester tester) async {
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 300)); // the last answer
    }

    testWidgets('the gauges move, a reading can be picked, and going back leaves the codes', (tester) async {
      final semantics = tester.ensureSemantics();
      await demo(tester);
      expect(find.byType(LivePage), findsOneWidget);
      expect(find.text('سيارة وهمية: السواقة والأرقام محاكاة.'), findsOneWidget);
      String speed() => tester.getSemantics(find.bySemanticsLabel(RegExp('^السرعة '))).label;
      final before = speed();
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(speed(), isNot(before));
      await tester.ensureVisible(find.text('حرارة المحرك'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('حرارة المحرك'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('حرارة المحرك'), findsNWidgets(2), reason: 'in its field and above the graph');
      expect(find.text(Live.coolant.about), findsOneWidget);
      await tester.scrollUntilVisible(find.text('خليط فقير'), 200, scrollable: find.byType(Scrollable).hitTestable().first);
      await leave(tester);
      expect(find.byType(LivePage), findsNothing);
      expect(find.text('العدادات المباشرة'), findsOneWidget);
      semantics.dispose();
    });

    for (final (name, size, text, look) in const [
      ('small phone', Size(320, 568), 1.0, 'dark'),
      ('large text', Size(360, 740), 1.6, 'light'),
      ('largest text', Size(390, 844), 2.0, 'dark'),
      ('landscape', Size(780, 360), 1.0, 'light'),
      ('tablet', Size(1280, 800), 1.0, 'dark'),
    ]) {
      testWidgets('fits: $name', (tester) async {
        await demo(tester, size: size, text: text, look: look);
        expect(tester.takeException(), isNull);
        for (var i = 0; i < 8; i++) {
          await tester.drag(find.byType(Scrollable).hitTestable().first, const Offset(0, -300), warnIfMissed: false);
          await tester.pump(const Duration(milliseconds: 120));
          expect(tester.takeException(), isNull, reason: 'scrolled');
        }
        await leave(tester);
      });
    }

    testWidgets('rests while the app is in the background', (tester) async {
      await demo(tester);
      final feed = tester.state(find.byType(LivePage));
      void go(List<AppLifecycleState> states) => states.forEach(tester.binding.handleAppLifecycleStateChanged);
      go(const [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.transientCallbackCount, 0, reason: 'nothing moves');
      go(const [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(feed.mounted, isTrue);
      expect(find.text('انقطع الاتصال'), findsNothing);
      await leave(tester);
    });

    testWidgets('without a link it says so', (tester) async {
      final scan = ScanController();
      await start(tester, home: LivePage(scan: scan));
      expect(find.text('ماكو اتصال بالسيارة'), findsOneWidget);
    });

    testWidgets('the screen stays on only while the gauges are shown', (tester) async {
      final calls = <Object?>[];
      const channel = MethodChannel('app.kashif/link');
      binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (c) async {
        if (c.method == 'keepAwake') calls.add(c.arguments);
        return null;
      });
      addTearDown(() => binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
      await demo(tester);
      expect(calls, [true]);
      await leave(tester);
      expect(calls, [true, false]);
    });
  });
}

ScanController _controller(ObdTransport link) {
  final scan = ScanController();
  ScanControllerProbe.connect(scan, () async => link);
  return scan;
}

/// Counts how many commands are under way at the same time.
class _Counting implements ObdTransport {
  _Counting(this._car) {
    _car.input.listen((b) {
      if (b.contains(0x3E)) _open--;
      if (!_out.isClosed) _out.add(b);
    });
  }
  final SimulatedAdapter _car;
  final _out = StreamController<List<int>>();
  final commands = <String>[];
  int _open = 0;
  int most = 0;

  void breakDown() => _out.addError('connection reset');

  @override
  Stream<List<int>> get input => _out.stream;

  @override
  Future<void> write(List<int> bytes) {
    commands.add(String.fromCharCodes(bytes).trim());
    if (++_open > most) most = _open;
    return _car.write(bytes);
  }

  @override
  Future<void> close() async {
    await _car.close();
    unawaited(_out.close());
  }
}

/// The pretend car with some answers changed; an empty text means silence.
class _Edited implements ObdTransport {
  _Edited(this._car, this.answer) {
    _car.input.listen(_out.add, onDone: _out.close);
  }
  final SimulatedAdapter _car;
  final String? Function(String command) answer;
  final _out = StreamController<List<int>>();

  @override
  Stream<List<int>> get input => _out.stream;

  @override
  Future<void> write(List<int> bytes) async {
    final a = answer(String.fromCharCodes(bytes).trim());
    if (a == null) return _car.write(bytes);
    if (a.isNotEmpty) scheduleMicrotask(() => _out.add('$a\r\r>'.codeUnits));
  }

  @override
  Future<void> close() => _car.close();
}

class _Time implements Stopwatch {
  Duration at = Duration.zero;

  @override
  Duration get elapsed => at;

  @override
  void start() {}

  @override
  void stop() {}

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
