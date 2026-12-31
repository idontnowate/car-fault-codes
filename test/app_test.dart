import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kashif_aatal/data/store.dart';
import 'package:kashif_aatal/obd/platform.dart';
import 'package:kashif_aatal/obd/simulator.dart';
import 'package:kashif_aatal/ui/code_page.dart';
import 'package:kashif_aatal/ui/makes_page.dart';
import 'package:kashif_aatal/ui/scan_page.dart';
import 'package:kashif_aatal/ui/search_page.dart';
import 'package:kashif_aatal/ui/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(prepare);

  Finder key(String label) => find.bySemanticsLabel(label);

  group('finding a code', () {
    testWidgets('typing it on the pad opens the explanation', (tester) async {
      final semantics = tester.ensureSemantics();
      await start(tester);
      await tester.tap(key('P، المحرك والگير'));
      await tester.pumpAndSettle();
      for (final d in ['0', '4', '2', '0']) {
        await tester.tap(key(d));
        await tester.pumpAndSettle();
      }
      expect(find.byType(CodePage), findsOneWidget);
      expect(find.text(db.entry('generic', 'P0420')!.title), findsWidgets);
      expect(find.text('وين العطل؟'), findsOneWidget);
      await tester.drag(find.byType(CodePage), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.text('ليش ظهر هذا الكود؟'), findsOneWidget);
      expect(store.history, ['generic:P0420']);
      semantics.dispose();
    });

    testWidgets('keys that cannot come next do nothing', (tester) async {
      final semantics = tester.ensureSemantics();
      await start(tester);
      await tester.tap(key('P، المحرك والگير'));
      await tester.pumpAndSettle();
      await tester.tap(key('7'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('الكود P'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('a code that does not exist is reported on the start screen', (tester) async {
      final semantics = tester.ensureSemantics();
      await start(tester);
      expect(db.lookup('P3FFF', null).isEmpty, isTrue);
      await tester.tap(key('P، المحرك والگير'));
      await tester.pumpAndSettle();
      for (final d in ['3', 'F', 'F', 'F']) {
        await tester.tap(key(d));
        await tester.pumpAndSettle();
      }
      expect(find.byType(CodePage), findsNothing);
      expect(find.text('P3FFF مو موجود بالقاعدة'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('searching by words', (tester) async {
      await start(tester, home: const SearchPage());
      await tester.enterText(find.byType(TextField), 'دبة التلوث');
      await tester.pumpAndSettle();
      expect(find.text('P0420'), findsOneWidget);
      await tester.tap(find.text('P0420'));
      await tester.pumpAndSettle();
      expect(find.byType(CodePage), findsOneWidget);
    });

    testWidgets('no result explains what to do', (tester) async {
      await start(tester, home: const SearchPage());
      await tester.enterText(find.byType(TextField), 'قلقاسية');
      await tester.pumpAndSettle();
      expect(find.textContaining('ماكو نتيجة'), findsOneWidget);
    });
  });

  group('make-specific codes', () {
    testWidgets('without a car the meanings are offered side by side', (tester) async {
      await start(tester, home: const CodePage(code: 'P1135'));
      expect(find.text('هذا كود خاص، معناه حسب ماركة السيارة'), findsOneWidget);
      expect(find.text('تويوتا / لكزس'), findsOneWidget);
    });

    testWidgets('with a car its own meaning is shown', (tester) async {
      await start(tester, home: const CodePage(code: 'P1135'), saved: {'make': 'toyota'}, size: const Size(390, 1600));
      expect(find.text(db.entry('toyota', 'P1135')!.title), findsOneWidget);
      expect(find.text('ليش ظهر هذا الكود؟'), findsOneWidget);
    });

    testWidgets('choosing the car is remembered', (tester) async {
      await start(tester);
      await tester.tap(find.text('كل السيارات'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'كيا');
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(MakeGrid), matching: find.text('كيا')).last);
      await tester.pumpAndSettle();
      expect(store.makeId, 'kia');
      expect((await UserStore.open()).makeId, 'kia');
      expect(find.text('تبديل السيارة'), findsOneWidget);
    });

    testWidgets('a make without a public list says so', (tester) async {
      await start(tester, home: MakePage(make: db.make('chery')!));
      expect(find.textContaining('ماكو قائمة مفتوحة منشورة'), findsOneWidget);
    });
  });

  testWidgets('saving a code and finding it again', (tester) async {
    await start(tester);
    openCode(tester.element(find.byType(Scaffold).first), 'P0171');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('احفظ الكود'));
    await tester.pumpAndSettle();
    expect(store.favourites, ['generic:P0171']);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المحفوظ'));
    await tester.pumpAndSettle();
    expect(find.text('كودات حفظتها'), findsOneWidget);
    expect(find.text('P0171'), findsWidgets);
  });

  testWidgets('a long explanation is built while it is read, and an opened cause stays open', (tester) async {
    await start(tester);
    openCode(tester.element(find.byType(Scaffold).first), 'P0420');
    await tester.pumpAndSettle();
    final cause = db.causes[db.entry('generic', 'P0420')!.causes.first ~/ 3];
    final list = find.descendant(of: find.byType(CodePage), matching: find.byType(Scrollable)).first;
    expect(find.text('معنى خانات الكود', skipOffstage: false), findsNothing, reason: 'the end is far below the screen');
    await tester.scrollUntilVisible(find.text(cause.text), 200, scrollable: list);
    await tester.pumpAndSettle();
    await tester.tap(find.text(cause.text));
    await tester.pumpAndSettle();
    expect(find.text(cause.tip), findsOneWidget);
    await tester.scrollUntilVisible(find.text('معنى خانات الكود'), 400, scrollable: list);
    await tester.pumpAndSettle();
    expect(find.text(cause.tip), findsNothing);
    await tester.scrollUntilVisible(find.text(cause.tip), -400, scrollable: list);
    expect(find.text(cause.tip), findsOneWidget);
  });

  testWidgets('a tab is built when it is first opened, and keeps what was typed', (tester) async {
    await start(tester);
    expect(find.byType(MakesPage, skipOffstage: false), findsNothing);
    await tester.tap(find.text('الماركات'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'كيا');
    await tester.pumpAndSettle();
    await tester.tap(find.text('المحفوظ'));
    await tester.pumpAndSettle();
    expect(find.byType(MakesPage), findsNothing);
    await tester.tap(find.text('الماركات'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'كيا'), findsOneWidget);
  });

  testWidgets('damaged saved data does not stop the app', (tester) async {
    await start(tester, saved: {
      'make': 'no-such-make',
      'favourites': ['generic:P0171', 'generic:P9999', 'nonsense', ''],
      'scans': ['{bad json', '{"t":"not a date"}', '[]'],
    });
    await tester.tap(find.text('المحفوظ'));
    await tester.pumpAndSettle();
    expect(find.text('P0171'), findsOneWidget);
    expect(find.text('كل السيارات'), findsNothing);
  });

  test('works without storage', () {
    final store = UserStore(null)
      ..setMake('toyota')
      ..toggleFavourite('generic:P0171')
      ..opened('generic:P0171')
      ..saveWifiAddress('10.0.0.1', 1)
      ..addScan(ScanRecord(time: DateTime(2026), makeId: null, vin: null, stored: const ['P0171'], pending: const [], permanent: const []));
    expect((store.makeId, store.favourites.length, store.history.length, store.scans.length), ('toyota', 1, 1, 1));
    expect(store.wifiAddress, ('192.168.0.10', 35000));
  });

  group('reading the car', () {
    late MockStreamHandlerEventSink bytes;
    void answer(Future<Object?> Function(MethodCall call) handler) {
      const channel = MethodChannel('app.kashif/link');
      const input = EventChannel('app.kashif/link/input');
      binding.defaultBinaryMessenger
        ..setMockMethodCallHandler(channel, handler)
        ..setMockStreamHandler(input, MockStreamHandler.inline(
              onListen: (_, sink) {
                bytes = sink;
              },
            ));
      addTearDown(() {
        binding.defaultBinaryMessenger
          ..setMockMethodCallHandler(channel, null)
          ..setMockStreamHandler(input, null);
      });
    }

    testWidgets('the pretend car, reading and clearing', (tester) async {
      await start(tester, home: const ScanPage());
      await tester.tap(find.text('جرّب على سيارة وهمية'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('الاتصال بالقطعة'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      expect(find.text('هاي تجربة على سيارة وهمية، مو سيارتك.'), findsOneWidget);
      expect(find.text('P0301'), findsOneWidget);
      expect(find.text('رقم الشاصي يدل على تويوتا'), findsOneWidget);
      expect(store.scans, isEmpty, reason: 'a pretend reading is not kept');
      await tester.scrollUntilVisible(find.text('امسح الكودات'), 300);
      await tester.ensureVisible(find.text('امسح الكودات'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('امسح الكودات'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'امسح الكودات'));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      expect(find.text('P0301'), findsNothing);
    });

    testWidgets('no paired adapter', (tester) async {
      answer((c) async => c.method == 'bluetoothState' ? 'ready' : (c.method == 'pairedDevices' ? <Object>[] : null));
      await start(tester, home: const ScanPage());
      await tester.tap(find.text('قطعة بلوتوث'));
      await tester.pumpAndSettle();
      expect(find.text('ماكو أجهزة مقترنة'), findsOneWidget);
    });

    testWidgets('permission refused', (tester) async {
      final calls = <String>[];
      answer((c) async {
        calls.add(c.method);
        return c.method == 'bluetoothState' ? 'denied' : (c.method == 'askPermission' ? false : null);
      });
      await start(tester, home: const ScanPage());
      await tester.tap(find.text('قطعة بلوتوث'));
      await tester.pumpAndSettle();
      expect(calls, ['bluetoothState', 'askPermission']);
      expect(find.text('التطبيق ما عنده إذن البلوتوث'), findsOneWidget);
    });

    testWidgets('adapter out of reach', (tester) async {
      answer((c) async => switch (c.method) {
            'bluetoothState' => 'ready',
            'pairedDevices' => [
                {'name': 'Headset', 'address': '00:00:00:00:00:02'},
                {'name': 'OBDII', 'address': '00:00:00:00:00:01'},
              ],
            'connect' => throw PlatformException(code: 'connect', message: 'read failed, socket might closed'),
            _ => null,
          });
      await start(tester, home: const ScanPage());
      await tester.tap(find.text('قطعة بلوتوث'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('OBDII')).dy, lessThan(tester.getTopLeft(find.text('Headset')).dy), reason: 'likely adapters come first');
      await tester.tap(find.text('OBDII'));
      await tester.pumpAndSettle();
      expect(find.text('ما گدرنا نتصل بالقطعة'), findsOneWidget);
      expect(find.text('حاول مرة ثانية'), findsOneWidget);
    });

    testWidgets('over Bluetooth, and the reading is kept', (tester) async {
      final car = SimulatedAdapter(ecus: [SimulatedEcu(0x10, stored: ['P0128'], vin: 'JTD00000000000001')]);
      var plugged = true;
      answer((c) async {
        switch (c.method) {
          case 'bluetoothState':
            return 'ready';
          case 'pairedDevices':
            return [
              {'name': 'OBDII', 'address': '00:00:00:00:00:01'},
            ];
          case 'connect':
            if (!plugged) throw PlatformException(code: 'connect');
            car.input.listen((b) => bytes.success(Uint8List.fromList(b)));
          case 'write':
            await car.write(c.arguments as Uint8List);
        }
        return null;
      });
      await start(tester);
      await tester.tap(find.text('قراءة السيارة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('قطعة بلوتوث'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OBDII'));
      await tester.pumpAndSettle();
      expect(find.text('P0128'), findsWidgets);
      expect(store.scans.single.stored, ['P0128']);
      expect(store.scans.single.makeId, 'toyota', reason: 'taken from the chassis number');
      expect((await UserStore.open()).scans, hasLength(1));
      // the adapter is unplugged, then the car is read again: the app tries to connect anew
      plugged = false;
      bytes.error(code: 'lost');
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('اقرا مرة ثانية'), 300, scrollable: find.byType(Scrollable).hitTestable().first);
      await tester.tap(find.text('اقرا مرة ثانية'));
      await tester.pumpAndSettle();
      expect(find.text('ما گدرنا نتصل بالقطعة'), findsOneWidget);
    });

    testWidgets('cancelled while connecting, then tried again', (tester) async {
      final car = SimulatedAdapter(ecus: [SimulatedEcu(0x10, stored: ['P0128'])]);
      final calls = <String>[];
      final first = Completer<Object?>();
      var attempts = 0;
      answer((c) async {
        if (c.method == 'connect' || c.method == 'disconnect') calls.add('${c.method} ${c.arguments}');
        switch (c.method) {
          case 'bluetoothState':
            return 'ready';
          case 'pairedDevices':
            return [
              {'name': 'OBDII', 'address': 'A'},
            ];
          case 'connect':
            if (++attempts == 1) return first.future; // out of reach: the phone keeps trying
            car.input.listen((b) => bytes.success(Uint8List.fromList(b)));
            return 7;
          case 'disconnect':
            if (!first.isCompleted) first.completeError(PlatformException(code: 'cancelled'));
          case 'write':
            await car.write(c.arguments as Uint8List);
        }
        return null;
      });
      Future<void> choose() async {
        await tester.tap(find.text('قطعة بلوتوث'));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tap(find.text('OBDII'));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));
      }

      await start(tester, home: const ScanPage());
      await choose();
      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();
      expect(calls, ['connect A', 'disconnect null'], reason: 'the phone is told to stop trying');
      expect(find.text('قطعة بلوتوث'), findsOneWidget);
      await choose();
      await tester.pumpAndSettle();
      expect(find.text('P0128'), findsWidgets, reason: 'the second connection receives the answers');
      await tester.tap(find.text('قطع الاتصال'));
      await tester.pumpAndSettle();
      expect(calls.last, 'disconnect 7');
    });

    test('adapter names', () {
      for (final n in ['OBDII', 'V-LINK', 'Vgate iCar', 'CAR SCANNER', 'ELM327']) {
        expect(PairedDevice(n, '').looksLikeAdapter, isTrue, reason: n);
      }
      expect(const PairedDevice('Galaxy Buds', '').looksLikeAdapter, isFalse);
    });
  });

  test('counting words follow Arabic grammar', () {
    expect([for (final n in [1, 2, 3, 10, 11, 100, 9625]) codesCount(n)], ['كود واحد', 'كودين', '3 كودات', '10 كودات', '11 كود', '100 كود', '9,625 كود']);
  });
}
