import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kashif_aatal/data/report.dart';
import 'package:kashif_aatal/data/store.dart';
import 'package:kashif_aatal/ui/code_page.dart';
import 'package:kashif_aatal/ui/scan_page.dart';
import 'package:kashif_aatal/ui/scan_result_page.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(prepare);

  final record = ScanRecord(time: DateTime(2026, 12, 31, 9, 5), makeId: 'toyota', vin: 'JTD00000000000001', stored: const ['P0301', 'P1135', 'P3FFF'], pending: const ['P0442'], permanent: const ['P0301', 'P0420']);

  /// what was handed to other apps and to the clipboard
  final shared = <String>[], copied = <String>[];
  void phone({bool canShare = true}) {
    shared.clear();
    copied.clear();
    const channel = MethodChannel('app.kashif/link');
    binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(channel, (c) async {
        if (c.method != 'share') return null;
        if (!canShare) throw PlatformException(code: 'open');
        shared.add(c.arguments as String);
        return null;
      })
      ..setMockMethodCallHandler(SystemChannels.platform, (c) async {
        if (c.method == 'Clipboard.setData') copied.add((c.arguments as Map)['text'] as String);
        return null;
      });
    addTearDown(() => binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(channel, null)
      ..setMockMethodCallHandler(SystemChannels.platform, null));
  }

  group('the text', () {
    test('of a code', () {
      final e = db.entry('generic', 'P0420')!;
      final t = codeText(db, e);
      expect(t, startsWith('كود P0420: ${e.ar}\n'));
      expect(t, contains(db.why(e)));
      expect(t, contains('الخطورة: ${e.severity.label}'));
      expect(t, contains('\nالمكان: الكتلايزر (دبة التلوث). '));
      for (final c in e.causes) {
        expect(t, contains(db.causes[c ~/ 3].text));
      }
      expect(t, endsWith('من تطبيق كاشف الأعطال'));
    });

    test('of a reading, without the chassis number', () {
      final t = scanText(db, record);
      expect(t, startsWith('تقرير فحص سيارة تويوتا\nالتاريخ: 2026/12/31 الساعة 09:05\n'));
      expect(t, isNot(contains('JTD')));
      for (final c in ['P0301', 'P1135', 'P0442', 'P0420', 'P3FFF']) {
        expect(RegExp(c).allMatches(t), hasLength(1), reason: '$c is listed once');
      }
      expect(t, contains(db.entry('toyota', 'P1135')!.ar), reason: 'the meaning for this make');
      expect(t.indexOf('كودات مؤكدة'), lessThan(t.indexOf('كودات معلّقة')));
      expect(t, isNot(contains('وهمية')));
    });

    test('every line begins in Arabic, so that it reads from right to left', () {
      final first = RegExp('[A-Za-z\u0621-\u064A]');
      for (final text in [scanText(db, record), for (final e in db.all.take(400)) codeText(db, e)]) {
        for (final line in text.split('\n').where((l) => l.isNotEmpty)) {
          expect(RegExp('[A-Za-z]').hasMatch(first.firstMatch(line)![0]!), isFalse, reason: line);
        }
      }
    });

    test('of a car without codes, and of the pretend car', () {
      final none = ScanRecord(time: DateTime(2026), makeId: null, vin: null, stored: const [], pending: const [], permanent: const []);
      expect(scanText(db, none), contains('ما مخزّن أي كود'));
      expect(scanText(db, none), startsWith('تقرير فحص السيارة\n'));
      expect(scanText(db, record, demo: true), startsWith('تجربة على سيارة وهمية\n'), reason: 'nobody may take it for a real car');
    });
  });

  testWidgets('a code goes to the apps of the phone', (tester) async {
    phone();
    await start(tester, home: const CodePage(code: 'P0420'));
    await tester.tap(find.byTooltip('مشاركة الشرح'));
    await tester.pumpAndSettle();
    expect(shared.single, codeText(db, db.entry('generic', 'P0420')!));
    expect(copied, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('where that is not possible it is copied', (tester) async {
    phone(canShare: false);
    await start(tester, home: const CodePage(code: 'P0420'));
    await tester.tap(find.byTooltip('مشاركة الشرح'));
    await tester.pumpAndSettle();
    expect(copied.single, codeText(db, db.entry('generic', 'P0420')!));
    expect(find.text('انتسخ. تگدر تلصقه بالواتساب.'), findsOneWidget);
  });

  testWidgets('copying', (tester) async {
    phone();
    await start(tester, home: const CodePage(code: 'P0420'));
    await tester.tap(find.byTooltip('نسخ الشرح'));
    await tester.pumpAndSettle();
    expect((copied.length, shared.length), (1, 0));
  });

  testWidgets('the report of a new reading and of a kept one', (tester) async {
    phone();
    await start(tester, home: const ScanPage());
    await tester.tap(find.text('جرّب على سيارة وهمية'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.scrollUntilVisible(find.text('دز التقرير للفيتر'), 300, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.text('دز التقرير للفيتر'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('دز التقرير للفيتر'));
    await tester.pumpAndSettle();
    expect(shared.single, startsWith('تجربة على سيارة وهمية\n'));
    expect(shared.single, contains('P0171'));
    shared.clear();
    await start(tester, home: ScanResultPage(record: record));
    await tester.tap(find.byTooltip('مشاركة التقرير'));
    await tester.pumpAndSettle();
    expect(shared.single, scanText(db, record));
  });
}
