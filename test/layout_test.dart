import 'package:flutter_test/flutter_test.dart';
import 'package:kashif_aatal/data/lamps.dart';
import 'package:kashif_aatal/data/store.dart';
import 'package:kashif_aatal/ui/about_page.dart';
import 'package:kashif_aatal/ui/car/car_page.dart';
import 'package:kashif_aatal/ui/car/gallery.dart';
import 'package:kashif_aatal/ui/car/inside_page.dart';
import 'package:kashif_aatal/ui/code_page.dart';
import 'package:kashif_aatal/ui/lamps_page.dart';
import 'package:kashif_aatal/ui/lists_page.dart';
import 'package:kashif_aatal/ui/makes_page.dart';
import 'package:kashif_aatal/ui/scan_page.dart';
import 'package:kashif_aatal/ui/scan_result_page.dart';
import 'package:kashif_aatal/ui/search_page.dart';
import 'package:kashif_aatal/ui/widgets/tab_bar.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(prepare);

  // An overflow or a layout error fails these by itself.
  group('fits', () {
    final scan = {
      'scans': ['{"t":"2026-01-05T10:20:00","m":"toyota","v":"JTD00000000000001","s":["P0301","P1135"],"p":["P0442"],"a":[]}'],
      'favourites': ['generic:P0171', 'toyota:P1135'],
      'history': ['generic:P0420', 'generic:P2A17'],
    };
    final screens = <String, Widget? Function()>{
      'start': () => null,
      'code': () => const CodePage(code: 'P0301'),
      'long title': () => CodePage(code: (db.tables['generic']!.toList()..sort((a, b) => b.ar.length - a.ar.length)).first.code),
      'choice': () => const CodePage(code: 'P1135'),
      'unknown code': () => const CodePage(code: 'P3FFF'),
      'makes': () => const MakesPage(),
      'make': () => MakePage(make: db.make('mercedes')!),
      'parts': () => const PartsPage(),
      'part': () => const PartPage(part: 3),
      'search': () => const SearchPage(initial: 'حساس'),
      'search with lamps': () => const SearchPage(initial: 'بريك'),
      'lamps': () => const LampsPage(),
      'lamp': () => LampPage(lamp: lamps.firstWhere((l) => l.id == 'engine')),
      'lamp with the longest text': () => LampPage(lamp: lamps.reduce((a, b) => a.meaning.length + a.todo.length > b.meaning.length + b.todo.length ? a : b)),
      'earlier reading': () => ScanResultPage(record: ScanRecord(time: DateTime(2026, 1, 5, 10, 20), makeId: 'toyota', vin: 'JTD00000000000001', stored: const ['P0301', 'P1135'], pending: const ['P0442'], permanent: const ['P0420'])),
      'scan': () => const ScanPage(),
      'about': () => const AboutPage(),
      'car': () => const CarPage(),
      'car with a code': () => CarPage(entries: [db.entry('generic', 'P0171')!], explain: false),
      'car with many codes': () => CarPage(entries: [for (final c in ['P0301', 'P0171', 'P0420', 'P0442', 'C0035', 'B0001', 'U0100', 'P0700']) db.lookup(c, null).entry!], first: 1),
      'car with a part': () => CarPage(part: db.parts.indexWhere((p) => p.id == 'maf')),
      'parts from inside': () => const GalleryPage(),
      'part from inside': () => const InsidePage(id: 'valve_body'),
      'part from inside with a code': () => InsidePage(id: 'spark', entry: db.entry('generic', 'P0301')!),
      'part from inside with a piece': () => const InsidePage(id: 'hv_battery', piece: 5),
    };
    for (final (name, size, text, look) in const [
      ('small phone', Size(320, 568), 1.0, 'dark'),
      ('large text', Size(360, 740), 1.6, 'light'),
      ('largest text', Size(390, 844), 2.0, 'dark'),
      ('landscape', Size(780, 360), 1.0, 'light'),
      ('tablet', Size(1280, 800), 1.0, 'dark'),
    ]) {
      testWidgets(name, (tester) async {
        for (final MapEntry(key: screen, value: build) in screens.entries) {
          await start(tester, home: build(), size: size, text: text, saved: {...scan, 'look': look});
          expect(tester.takeException(), isNull, reason: '$screen on $name');
          final scrollable = find.byType(Scrollable).evaluate().isEmpty ? null : find.byType(Scrollable).first;
          if (scrollable != null) {
            for (var i = 0; i < 12; i++) {
              await tester.drag(scrollable, const Offset(0, -500), warnIfMissed: false);
              await tester.pump(const Duration(milliseconds: 50));
              expect(tester.takeException(), isNull, reason: '$screen on $name, scrolled');
            }
            await tester.pumpAndSettle();
          }
        }
        // the tabs and the keypad
        await start(tester, size: size, text: text, saved: {...scan, 'look': look});
        for (final tab in ['اللمبات', 'قراءة السيارة', 'الماركات', 'المحفوظ', 'الكود']) {
          await tester.tap(find.descendant(of: find.byType(GlassTabBar), matching: find.text(tab)));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'tab $tab on $name');
        }
      });
    }
  });

  // Phones common in the market, with the status bar and the three-button bar.
  for (final (name, size, bars, text) in const [
    ('320 x 568', Size(320, 568), (20.0, 0.0), 1.0),
    ('360 x 640', Size(360, 640), (24.0, 0.0), 1.0),
    ('360 x 640 with buttons', Size(360, 640), (24.0, 48.0), 1.0),
    ('360 x 720 with buttons', Size(360, 720), (24.0, 48.0), 1.0),
    ('360 x 780 with buttons', Size(360, 780), (24.0, 48.0), 1.0),
    ('360 x 800, larger text', Size(360, 800), (24.0, 24.0), 1.3),
  ]) {
    testWidgets('typing a code without scrolling: $name', (tester) async {
      await start(tester, size: size, bars: bars, text: text);
      Finder key(String label) => find.descendant(of: find.bySemanticsLabel(label), matching: find.byType(InkWell));
      final bottom = tester.getTopLeft(find.byType(GlassTabBar)).dy;
      for (final letter in const ['P، المحرك والگير', 'U، شبكة الكمبيوترات']) {
        expect(tester.getBottomLeft(key(letter)).dy, lessThanOrEqualTo(bottom), reason: 'letters are in view');
      }
      await tester.tap(key('P، المحرك والگير'));
      await tester.pumpAndSettle();
      final zero = tester.getRect(key('0'));
      expect(zero.bottom, lessThanOrEqualTo(bottom), reason: 'the last row of keys is in view');
      expect(tester.getRect(key('1')).height, greaterThanOrEqualTo(48));
      await tester.tap(key('0'));
      await tester.pumpAndSettle();
      expect(tester.getRect(key('0')), zero, reason: 'keys stay in place while typing');
      expect(tester.getBottomLeft(find.text('P0001').hitTestable()).dy, lessThan(zero.top - 3 * 48), reason: 'a code that fits is in view');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('every meaning of every hand-explained code can be shown', (tester) async {
    final seen = <int>{};
    final sample = [for (final e in db.all) if (e.why >= 0 && seen.add(e.why)) e];
    expect(sample.length, db.explanations.length);
    for (final e in sample.take(60)) {
      await start(tester, home: CodePage(code: e.code, table: e.table), size: const Size(390, 1800));
      expect(tester.takeException(), isNull, reason: e.id);
      expect(find.text(db.why(e)), findsOneWidget, reason: e.id);
    }
  });
}
