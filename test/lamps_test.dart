import 'package:flutter_test/flutter_test.dart';
import 'package:kashif_aatal/data/lamps.dart';
import 'package:kashif_aatal/data/models.dart';
import 'package:kashif_aatal/ui/lamp_picture.dart';
import 'package:kashif_aatal/ui/lamps_page.dart';
import 'package:kashif_aatal/ui/code_page.dart';
import 'package:kashif_aatal/ui/search_page.dart';
import 'package:kashif_aatal/ui/widgets/tab_bar.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(prepare);

  group('the list', () {
    test('every lamp is complete', () {
      final arabic = RegExp('[\u0621-\u064A]');
      expect(lamps.length, greaterThan(25));
      expect({for (final l in lamps) l.id}.length, lamps.length);
      expect({for (final l in lamps) l.name}.length, lamps.length);
      for (final l in lamps) {
        for (final text in [if (l.id != 'abs') l.name, l.drive, l.meaning, l.todo, ?l.blink]) {
          expect(arabic.hasMatch(text), isTrue, reason: l.id);
        }
        // green and blue say that something is on, red and yellow that something is wrong
        expect(l.severity == null, l.light == LampLight.green || l.light == LampLight.blue, reason: l.id);
      }
    });

    test('every lamp has a drawing, and no drawing is left over', () {
      expect({for (final l in lamps) l.id}, lampDrawings);
    });

    test('codes of the lamps are in the database', () {
      for (final l in lamps) {
        for (final c in l.codes) {
          expect(db.lookup(c, null).entry, isNotNull, reason: '${l.id} $c');
        }
      }
    });

    test('lamps that can ruin the car or cost a life say stop', () {
      for (final id in ['oil', 'heat', 'brake']) {
        final l = lamps.firstWhere((l) => l.id == id);
        expect((l.light, l.severity), (LampLight.red, Severity.critical), reason: id);
        expect(l.drive, startsWith('لا'), reason: id);
      }
    });
  });

  group('searching', () {
    List<String> found(String q) => [for (final l in searchLamps(q)) l.id];
    test('by the names people use', () {
      expect(found('لمبة الزيت'), contains('oil'));
      expect(found('ضغط الزيت'), ['oil']);
      expect(found('التشيك'), contains('engine'));
      expect(found('check engine'), ['engine']);
      expect(found('ABS'), ['abs']);
      expect(found('بطارية'), contains('battery'));
      expect(found('دينمو'), ['battery']);
      expect(found('ايرباك'), ['airbag']);
      expect(found('إيرباگ'), ['airbag']);
      expect(found('بنچر'), ['tyre']);
      expect(found('إطار'), ['tyre']);
      expect(found('گير'), ['gearbox']);
      expect(found('بانزين'), ['fuel']);
    });
    test('words about parts bring no lamps', () {
      for (final q in ['حساس الكرنك', 'بخاخ', 'حساس الزيت', 'كتلايزر', 'x', '']) {
        expect(found(q), isEmpty, reason: q);
      }
    });
    test('only the word lamp shows the most important ones', () => expect(found('لمبة'), ['oil', 'heat', 'brake', 'battery']));
  });

  testWidgets('from the tab to a lamp, to a code', (tester) async {
    await start(tester);
    await tester.tap(find.descendant(of: find.byType(GlassTabBar), matching: find.text('اللمبات')));
    await tester.pumpAndSettle();
    expect(find.text('لمبات الطبلون'), findsOneWidget);
    expect(tester.widget<LampPlate>(find.byType(LampPlate).first).lit, 1, reason: 'the lamps have lit up');
    await tester.tap(find.text('ضغط الزيت'));
    await tester.pumpAndSettle();
    expect(find.byType(LampPage), findsOneWidget);
    expect(find.text('لا، وقّف حالاً'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('P0524'), 300, scrollable: find.byType(Scrollable).hitTestable().first);
    await tester.ensureVisible(find.text('P0524'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('P0524'));
    await tester.pumpAndSettle();
    expect(find.byType(CodePage), findsOneWidget);
  });

  testWidgets('the lamps light up when the tab is opened, not before', (tester) async {
    await start(tester);
    await tester.pump(const Duration(seconds: 5));
    await tester.tap(find.descendant(of: find.byType(GlassTabBar), matching: find.text('اللمبات')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.widget<LampPlate>(find.byType(LampPlate).first).lit, 0);
    await tester.pumpAndSettle();
    expect(tester.widget<LampPlate>(find.byType(LampPlate).first).lit, 1);
  });

  testWidgets('choosing a colour', (tester) async {
    await start(tester, home: const LampsPage());
    await tester.tap(find.text('خضرة وزرگة'));
    await tester.pumpAndSettle();
    expect(find.text('ضغط الزيت'), findsNothing);
    expect(find.text('اللايت العالي'), findsOneWidget);
    await tester.tap(find.text('حمرة'));
    await tester.pumpAndSettle();
    expect(find.text('ضغط الزيت'), findsOneWidget);
    expect(find.text('ABS'), findsNothing);
  });

  testWidgets('steady and flashing are explained apart', (tester) async {
    final engine = lamps.firstWhere((l) => l.id == 'engine');
    await start(tester, home: LampPage(lamp: engine));
    expect(find.text(engine.meaning), findsOneWidget);
    await tester.tap(find.text('تغمز'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(engine.blink!), findsOneWidget);
    expect(find.text(engine.meaning), findsNothing);
    double lit() => tester.widget<LampPlate>(find.byType(LampPlate)).lit;
    final seen = <double>{};
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      seen.add(lit());
    }
    expect(seen, {0.0, 1.0}, reason: 'it goes on and off');
    await tester.tap(find.text('شاعلة ثابتة'));
    await tester.pumpAndSettle();
    expect(lit(), 1);
  });

  testWidgets('a lamp comes up in the search by words, above the codes', (tester) async {
    await start(tester, home: const SearchPage());
    await tester.enterText(find.byType(TextField), 'ضغط الزيت');
    await tester.pumpAndSettle();
    expect(find.text('لمبة ضغط الزيت'), findsOneWidget);
    expect(tester.getTopLeft(find.text('لمبة ضغط الزيت')).dy, lessThan(tester.getTopLeft(find.text('P0524')).dy));
    await tester.enterText(find.byType(TextField), 'فلشر');
    await tester.pumpAndSettle();
    expect(find.text('لمبة الإشارة'), findsOneWidget);
    await tester.tap(find.text('لمبة الإشارة'));
    await tester.pumpAndSettle();
    expect(find.byType(LampPage), findsOneWidget);
  });
}
