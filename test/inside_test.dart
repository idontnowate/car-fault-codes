import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kashif_aatal/car/build.dart';
import 'package:kashif_aatal/car/fails.dart';
import 'package:kashif_aatal/car/inside/contents.dart';
import 'package:kashif_aatal/car/inside/links.dart';
import 'package:kashif_aatal/car/inside/parts.dart';
import 'package:kashif_aatal/car/inside/suspects.dart';
import 'package:kashif_aatal/car/inside/work.dart';
import 'package:kashif_aatal/car/model.dart';
import 'package:kashif_aatal/car/names.dart';
import 'package:kashif_aatal/ui/car/car_page.dart';
import 'package:kashif_aatal/ui/car/gallery.dart';
import 'package:kashif_aatal/ui/car/garage.dart';
import 'package:kashif_aatal/ui/car/inside_card.dart';
import 'package:kashif_aatal/ui/car/inside_page.dart';
import 'package:kashif_aatal/ui/car/place_card.dart';
import 'package:kashif_aatal/ui/car/view.dart';
import 'package:kashif_aatal/ui/code_page.dart';
import 'package:kashif_aatal/ui/lists_page.dart';
import 'package:kashif_aatal/ui/makes_page.dart';
import 'package:kashif_aatal/ui/theme.dart';
import 'package:kashif_aatal/ui/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

late final Map<String, (CarModel, List<Bit>, List<int>)> made;

final _arabic = RegExp('[\u0621-\u064A]');

/// Other words for things that have one name in this app.
final _other = RegExp(r'(^|[\s«(])(ال|لل|بال|وال)?(دهن|گدام|فوگ|صوندة|واگف|يگعد|يوگع|المبردة|مي)(?=[\s».،:)]|$)');

CarView view(WidgetTester tester) => tester.widget<CarView>(find.byType(CarView).last);
CarViewState state(WidgetTester tester) => tester.state<CarViewState>(find.byType(CarView).last);
Offset numberOf(WidgetTester tester, int n) => tester.getTopLeft(find.byType(CarView).last) + state(tester).markOf(n);

/// The part has been seen whole, and has opened.
Future<void> opened(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await prepare();
    made = {for (final id in insides.keys) id: buildPart(id)};
  });

  group('the parts:', () {
    test('every inner piece has a name, a job, a trouble, and a shape', () {
      expect(made.length, greaterThanOrEqualTo(144));
      expect(made.values.fold(0, (n, m) => n + m.$2.length), greaterThanOrEqualTo(2037));
      for (final MapEntry(key: id, value: (model, bits, owner)) in made.entries) {
        expect(bits.length, greaterThanOrEqualTo(8), reason: '$id is worth opening');
        expect(bits.map((b) => b.id).toSet().length, bits.length, reason: '$id: each id once');
        expect(bits.map((b) => b.name).toSet().length, bits.length, reason: '$id: each name once');
        expect(owner.length, model.pieces.length, reason: id);
        for (final (i, b) in bits.indexed) {
          final who = '$id ${b.id}';
          expect(owner[i], i, reason: who);
          expect(model.pieces[i].away, isNotNull, reason: '$who goes somewhere when the part is taken apart');
          expect(model.runs.any((r) => r.piece == i && r.to > r.from), isTrue, reason: '$who can be seen');
          for (final words in [b.name, b.job, b.trouble]) {
            expect(_arabic.hasMatch(words), isTrue, reason: '$who: $words');
            expect(_other.hasMatch(words), isFalse, reason: '$who: $words');
            expect(words.trim(), words, reason: who);
          }
        }
      }
    });

    test('each part says how it works and how it is checked', () {
      for (final MapEntry(key: id, value: part) in insides.entries) {
        expect(part.checks.length, greaterThanOrEqualTo(2), reason: id);
        for (final words in [part.name, part.works, ...part.checks]) {
          expect(_arabic.hasMatch(words), isTrue, reason: '$id: $words');
          expect(_other.hasMatch(words), isFalse, reason: '$id: $words');
        }
      }
      expect(insides.values.map((p) => p.name).toSet().length, insides.length, reason: 'each name once');
      expect([for (final (_, parts) in insideGroups) ...parts].length, insides.length, reason: 'each part in one group');
    });

    test('a phone can draw them', () {
      for (final MapEntry(key: id, value: (model, _, _)) in made.entries) {
        expect(model.cornerCount, lessThan(45000), reason: '$id: one picture holds 65,535 corners');
        for (var i = 0; i < model.cornerCount * 3; i++) {
          if (!model.points[i].isFinite || !model.normals[i].isFinite) fail('$id has a broken corner');
        }
      }
    });

    test('the number of a piece points at the piece', () {
      var seen = 0;
      for (final MapEntry(key: id, value: (model, bits, _)) in made.entries) {
        for (final (i, b) in bits.indexed) {
          final p = model.pieces[i], mark = p.mark;
          if (mark == null) continue; // all of it is hidden behind others
          seen++;
          expect((mark - p.centre).length, lessThan(p.radius * 1.02), reason: '$id ${b.id}');
        }
      }
      expect(seen, greaterThan(1850));
      // a tyre has a hole in its middle
      final (model, bits, _) = made['wheel']!;
      final tread = model.pieces[bits.indexWhere((b) => b.id == 'tread')];
      expect((tread.mark! - tread.centre).length, greaterThan(tread.radius * .5));
      // and the number stays on the tread when the wheel turns
      final turn = tread.motion! as Spin, half = Motion.rest + 3.1416 / turn.speed;
      expect((tread.markAt(half) - tread.markAt(Motion.rest)).length, greaterThan(tread.radius));
      expect((turn.back(turn.moved(tread.mark!, half), half) - tread.mark!).length, lessThan(1e-9));
    });

    test('what was drawn and written down beforehand is up to date', () {
      expect(contents.keys, insides.keys, reason: 'run tool/part_pictures.sh');
      for (final MapEntry(key: id, value: (_, bits, _)) in made.entries) {
        expect(contents[id]!.split('|'), [for (final b in bits) b.name], reason: '$id: run tool/part_pictures.sh');
        for (final look in ['dark', 'light']) {
          expect(File('assets/parts/$look/$id.webp').existsSync(), isTrue, reason: '$id $look: run tool/part_pictures.sh');
        }
      }
      expect(Directory('assets/parts/dark').listSync().length, insides.length, reason: 'no picture of a part that is gone');
    });
  });

  group('from a code to the inner piece:', () {
    test('the table names pieces that are there', () {
      final named = <String>{};
      for (final (who, ids) in guiltyLines) {
        named.add(who);
        final parts = made.containsKey(who) ? [who] : {for (final f in Fail.values) partsFor(who, fail: f).first};
        expect(parts.any((id) => ids.every((bit) => made[id]!.$2.any((b) => b.id == bit))), isTrue, reason: '$who: $ids');
      }
      for (final id in insides.keys) {
        expect(named, contains(id), reason: 'what breaks in $id?');
      }
    });

    test('every code opens a part, and points to pieces in it', () {
      var without = 0;
      for (final e in db.all) {
        final fault = Fault(db, e), comp = db.part(e).id, ids = partsFor(comp, fail: fault.fail, title: e.ar);
        expect(ids.toSet().length, ids.length, reason: e.id);
        for (final id in ids) {
          expect(insides, contains(id), reason: e.id);
        }
        final bits = made[ids.first]!.$2, found = suspects(ids.first, bits, fault.fail, comp: comp, title: e.ar, causes: [for (final c in e.causes) db.causes[c ~/ 3].text]);
        expect(found.length, lessThanOrEqualTo(3), reason: e.id);
        expect(found.toSet().length, found.length, reason: e.id);
        if (found.isEmpty) without++;
      }
      expect(without, lessThan(20), reason: 'only for an engine or a car that ran too fast nothing is to blame');
    });

    test('well-known codes accuse what a mechanic would look at first', () {
      for (final (code, part, bit) in const [
        ('P0301', 'spark', 'ground'),
        ('P0171', 'maf', 'film'),
        ('P0172', 'injector', 'seat'),
        ('P0201', 'injector', 'plug'),
        ('P0335', 'ckp', 'coil'),
        ('P0420', 'cat', 'cell'),
        ('P0442', 'canister', 'hoses'),
        ('P0562', 'battery', 'clamps'),
        ('P0563', 'alternator', 'regulator'),
        ('P0128', 'thermostat', 'plate'),
        ('P0730', 'gears', 'frictions'),
        ('P0299', 'turbo', 'vanes'),
        ('P0A80', 'hv_battery', 'cells'),
        ('C0035', 'wss', 'plug'),
        ('U0100', 'network', 'engine'),
      ]) {
        final e = db.lookup(code, null).entry!, fault = Fault(db, e), comp = db.part(e).id;
        expect(partsFor(comp, fail: fault.fail, title: e.ar).first, part, reason: code);
        final bits = made[part]!.$2, found = suspects(part, bits, fault.fail, comp: comp, title: e.ar, causes: [for (final c in e.causes) db.causes[c ~/ 3].text]);
        expect(bits[found.first].id, bit, reason: '$code: ${[for (final i in found) bits[i].id]}');
      }
    });

    test('every component and every piece of the car leads to a part, and back', () {
      for (final p in db.parts) {
        expect(insides, contains(partsFor(p.id).first), reason: p.id);
      }
      final kinds = {for (final layout in Layout.values) for (final p in buildCar(layout).pieces) kindOf(p.id)};
      for (final id in insides.keys) {
        final comp = compOf(id, (_) => 1);
        // the wheel and the like are found by their piece of the car
        comp == null ? expect(kinds, contains(pieceOf(id)), reason: id) : expect(db.parts.map((p) => p.id), contains(comp), reason: id);
      }
      var none = <String>{};
      for (final layout in Layout.values) {
        for (final piece in buildCar(layout).pieces) {
          final kind = kindOf(piece.id), id = insideOf(kind);
          if (id == null) {
            none.add(kind);
          } else {
            expect(insides, contains(id), reason: piece.id);
          }
        }
      }
      expect(insideOf('roof'), isNull);
      expect(none, isNot(containsAll(['wheel'])));
      expect(none.length, lessThan(25), reason: '$none');
    });
  });

  testWidgets('a part is built beside the page, not on it', (tester) async {
    Garage.atOnce = false;
    addTearDown(() => Garage.atOnce = true);
    final part = await tester.runAsync(() => Workshop.get('horn'));
    expect(part!.bits.map((b) => b.id), made['horn']!.$2.map((b) => b.id), reason: 'it came over from another isolate');
    expect(part.model.cornerCount, made['horn']!.$1.cornerCount);
    expect(Workshop.ready('horn'), same(part));
    expect(part.name(0), part.bits.first.name);
  });

  group('the page of a part:', () {
    testWidgets('it is seen whole, opens, and each number says what the piece is', (tester) async {
      Workshop.ready('injector');
      Garage.atOnce = false;
      addTearDown(() => Garage.atOnce = true);
      final bits = made['injector']!.$2;
      await start(tester, home: const GalleryPage());
      await tester.enterText(find.byType(TextField), insides['injector']!.name);
      await tester.pumpAndSettle();
      await tester.tap(find.byWidgetPredicate((w) => w is PartThumb && w.id == 'injector'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('النوزل من داخل'), findsOneWidget);
      expect((view(tester).closed, view(tester).marks.length), (true, 0));
      await opened(tester);
      expect((view(tester).closed, view(tester).marks.length), (false, bits.length));
      expect(find.text(insides['injector']!.works), findsOneWidget);
      for (final c in insides['injector']!.checks) {
        expect(find.text(c), findsOneWidget);
      }

      await tester.tapAt(numberOf(tester, 5));
      await tester.pumpAndSettle();
      expect(find.text(bits[4].job), findsOneWidget);
      expect(find.text(bits[4].trouble), findsOneWidget);
      expect(view(tester).system, {4}, reason: 'the others turn to glass');
      expect(view(tester).marks.single.number, 5);
      await tester.tap(find.byTooltip('سد'));
      await tester.pumpAndSettle();
      expect(view(tester).system, isNull);

      // the same from the row of names
      await tester.tap(find.widgetWithText(Pill, bits[1].name));
      await tester.pumpAndSettle();
      expect(find.text(bits[1].job), findsOneWidget);
    });

    testWidgets('it is taken apart and put together again, and it works', (tester) async {
      await start(tester, home: const InsidePage(id: 'starter'));
      await opened(tester);
      await tester.tap(find.text('مفككة'));
      await tester.pumpAndSettle();
      expect((view(tester).apart, view(tester).closed), (1, false));
      await tester.tap(find.text('كاملة'));
      await tester.pumpAndSettle();
      expect((view(tester).apart, view(tester).closed, view(tester).marks.length), (0, true, 0));
      await tester.tap(find.text('مقطوعة'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('شغّلها وشوف شلون تشتغل'));
      await tester.tap(find.text('شغّلها وشوف شلون تشتغل'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(view(tester).running, isTrue);
      expect(tester.binding.hasScheduledFrame, isTrue, reason: 'it turns');
      await tester.tap(find.text('وقّفها'));
      await tester.pumpAndSettle();
      expect(view(tester).running, isFalse);
    });

    testWidgets('something moves or flows in every part that is switched on', (tester) async {
      for (final MapEntry(key: id, value: (model, _, _)) in made.entries) {
        expect(model.ways.isNotEmpty || model.pieces.any((p) => p.motion != null), isTrue, reason: id);
      }
    });

    testWidgets('a code lets its first suspect glow, and tells about the others', (tester) async {
      final entry = db.lookup('P0301', null).entry!, bits = made['spark']!.$2;
      await start(tester, home: InsidePage(id: 'spark', entry: entry));
      await opened(tester);
      expect(view(tester).spot!.pieces.single, bits.indexWhere((b) => b.id == 'ground'));
      expect(find.text('هذا العطل غالباً من هذني، ابدي بالأول:'), findsOneWidget);
      expect(find.byType(SuspectRow), findsNWidgets(3));
      expect(view(tester).marks.where((m) => m.color != null).length, 3);
      expect(find.textContaining('كوداتها'), findsNothing, reason: 'the user comes from a code');

      final second = tester.widget<SuspectRow>(find.byType(SuspectRow).at(1));
      await tester.tap(find.byType(SuspectRow).at(1));
      await tester.pumpAndSettle();
      expect(view(tester).spot!.pieces.single, second.number - 1);
      expect(find.text(second.bit.job), findsOneWidget);
    });

    testWidgets('from a part to its place in the car, and to its codes', (tester) async {
      await start(tester, home: const InsidePage(id: 'maf'), size: const Size(390, 1500));
      await opened(tester);
      await tester.ensureVisible(find.text('وين مكانها؟'));
      await tester.tap(find.text('وين مكانها؟'));
      await tester.pumpAndSettle();
      final page = tester.widget<CarPage>(find.byType(CarPage));
      expect(db.parts[page.part!].id, 'maf');
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('كوداتها'));
      await tester.pumpAndSettle();
      expect(db.parts[tester.widget<PartPage>(find.byType(PartPage)).part].id, 'maf');
      // and back again from there
      await tester.tap(find.text('شوفها من داخل'));
      await tester.pumpAndSettle();
      expect(tester.widget<InsidePage>(find.byType(InsidePage).last).id, 'maf');
    });

    testWidgets('a piece of the car opens', (tester) async {
      await start(tester, home: CarPage(part: db.parts.indexWhere((p) => p.id == 'alternator')));
      await tester.tap(find.text('افتحها من داخل'));
      await tester.pumpAndSettle();
      expect(tester.widget<InsidePage>(find.byType(InsidePage)).id, 'alternator');
      await opened(tester);
      expect(find.text('وين مكانها؟'), findsNothing, reason: 'the user has just seen it');
    });

    testWidgets('a wheel opens too, though no component stands for it', (tester) async {
      await start(tester, home: const InsidePage(id: 'wheel'), size: const Size(390, 1500));
      await opened(tester);
      expect(find.textContaining('كوداتها'), findsNothing);
      await tester.ensureVisible(find.text('وين مكانها؟'));
      await tester.tap(find.text('وين مكانها؟'));
      await tester.pumpAndSettle();
      final car = view(tester).car as Car;
      expect(kindOf(car.model.pieces[view(tester).spot!.pieces.single].id), 'wheel');
      await tester.tap(find.text('افتحها من داخل'));
      await tester.pumpAndSettle();
      expect(tester.widget<InsidePage>(find.byType(InsidePage).last).id, 'wheel');
    });

    testWidgets('it rests when nothing is to be seen moving', (tester) async {
      Workshop.ready('injector');
      Garage.atOnce = false;
      addTearDown(() => Garage.atOnce = true);
      await start(tester, home: const InsidePage(id: 'injector'));
      await opened(tester);
      expect(tester.binding.hasScheduledFrame, isFalse);

      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await start(tester, home: const InsidePage(id: 'injector'));
      expect(view(tester).closed, isFalse, reason: 'it is open at once for people who have turned movement off');
    });
  });

  group('on the page of a code:', () {
    testWidgets('the part lies open right below the explanation', (tester) async {
      final entry = db.lookup('P0301', null).entry!, ground = made['spark']!.$2.firstWhere((b) => b.id == 'ground');
      await start(tester, home: const CodePage(code: 'P0301'), size: const Size(390, 2400));
      expect(find.text('القطعة من داخل'), findsOneWidget);
      double top(Finder f) => tester.getTopLeft(f).dy;
      expect(top(find.text('ليش ظهر هذا الكود؟')), lessThan(top(find.text('القطعة من داخل'))), reason: 'first the reason, then the piece');
      expect(top(find.text('القطعة من داخل')), lessThan(top(find.text('الأسباب المحتملة'))));
      final card = find.byType(InsideCard);
      expect(find.descendant(of: card, matching: find.text(ground.name)), findsOneWidget);
      expect(find.descendant(of: card, matching: find.text(ground.trouble)), findsOneWidget);
      expect(find.descendant(of: card, matching: find.byType(CarView)), findsNothing, reason: 'a second 3D view would make the page heavy');
      expect(tester.binding.hasScheduledFrame, isFalse);

      await tester.tap(find.descendant(of: card, matching: find.textContaining('افتحها وشوف')));
      await tester.pumpAndSettle();
      var page = tester.widget<InsidePage>(find.byType(InsidePage));
      expect((page.id, page.entry, page.piece), ('spark', entry, null));
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.descendant(of: card, matching: find.text(ground.name)));
      await tester.pumpAndSettle();
      page = tester.widget<InsidePage>(find.byType(InsidePage));
      expect((page.id, page.piece), ('spark', made['spark']!.$2.indexOf(ground)));
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();

      // what else belongs to the same trouble
      await tester.tap(find.widgetWithText(Pill, insides['coil']!.name));
      await tester.pumpAndSettle();
      page = tester.widget<InsidePage>(find.byType(InsidePage));
      expect((page.id, page.entry), ('coil', entry));
    });

    testWidgets('its picture is drawn once', (tester) async {
      await start(tester, home: const CodePage(code: 'P0420'), size: const Size(390, 844));
      final list = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(find.byType(PartPicture), 300, scrollable: list);
      final first = tester.state(find.byType(PartPicture));
      await tester.drag(list, const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(find.byType(PartPicture), findsNothing);
      await tester.drag(list, const Offset(0, 6000));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.byType(PartPicture), 300, scrollable: list);
      expect(tester.state(find.byType(PartPicture)), same(first));
    });

    testWidgets('a code without anything to blame shows how the part works', (tester) async {
      final e = db.all.firstWhere((e) {
        final fault = Fault(db, e), comp = db.part(e).id, id = partsFor(comp, fail: fault.fail, title: e.ar).first;
        return suspects(id, made[id]!.$2, fault.fail, comp: comp, title: e.ar).isEmpty;
      });
      await start(tester, home: CodePage(code: e.code, table: e.table), size: const Size(390, 2400));
      final card = find.byType(InsideCard);
      expect(find.descendant(of: card, matching: find.byType(SuspectRow)), findsNothing);
      expect(find.descendant(of: card, matching: find.textContaining('افتحها وشوف')), findsOneWidget);
    });
  });

  group('the gallery:', () {
    testWidgets('all parts by system', (tester) async {
      await start(tester, home: const GalleryPage());
      expect(find.textContaining(galleryLine), findsOneWidget);
      expect(find.text(insideGroups.first.$1), findsWidgets);
      final (name, parts) = insideGroups.firstWhere((g) => g.$1 == 'المكيّف');
      final pill = find.widgetWithText(Pill, name);
      await tester.ensureVisible(pill);
      await tester.tap(pill);
      await tester.pumpAndSettle();
      expect(find.text(parts.first.name), findsOneWidget);
      expect(find.text(insideGroups.first.$2.first.name), findsNothing);
      await tester.tap(find.text(parts.first.name));
      await tester.pumpAndSettle();
      expect(tester.widget<InsidePage>(find.byType(InsidePage)).id, parts.first.id);
    });

    testWidgets('the search knows every inner piece', (tester) async {
      await start(tester, home: const GalleryPage());
      await tester.enterText(find.byType(TextField), 'النوزل');
      await tester.pumpAndSettle();
      expect(find.text(insides['injector']!.name), findsWidgets);

      await tester.enterText(find.byType(TextField), 'فحمات');
      await tester.pumpAndSettle();
      expect(tester.widget<PartThumb>(find.byType(PartThumb).first).id, 'caliper', reason: 'a part with this name comes first');
      final starter = find.byWidgetPredicate((w) => w is PartThumb && w.id == 'starter');
      await tester.scrollUntilVisible(starter, 300, scrollable: find.byType(Scrollable).first);
      await tester.tap(starter);
      await tester.pumpAndSettle();
      final page = tester.widget<InsidePage>(find.byType(InsidePage)), brushes = made['starter']!.$2[page.piece!];
      expect(brushes.name, contains('الفحمات'), reason: 'the part opens with the piece that was looked for');
      expect(find.text(brushes.job), findsOneWidget);

      await start(tester, home: const GalleryPage());
      await tester.enterText(find.byType(TextField), 'قلم رصاص أحمر');
      await tester.pumpAndSettle();
      expect(find.text('ماكو نتيجة'), findsOneWidget);
    });

    testWidgets('the pictures of the chosen look', (tester) async {
      for (final look in ['dark', 'light']) {
        await start(tester, home: const GalleryPage(), saved: {'look': look});
        final image = tester.widget<Image>(find.descendant(of: find.byType(PartThumb).first, matching: find.byType(Image))).image as AssetImage;
        expect(image.assetName, contains('/$look/'));
      }
    });

    testWidgets('the ways to it', (tester) async {
      await start(tester);
      await tester.tap(find.text('القطع من داخل'));
      await tester.pumpAndSettle();
      expect(find.byType(GalleryPage), findsOneWidget);

      await start(tester, home: const MakesPage());
      final row = find.widgetWithText(GlassRow, 'القطع من داخل');
      await tester.scrollUntilVisible(row, 400, scrollable: find.byType(Scrollable).first);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(GalleryPage), findsOneWidget);

      await start(tester, home: const CarPage());
      final button = find.text('كل القطع من داخل');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.byType(GalleryPage), findsOneWidget);
    });
  });

  test('the colour of the suspects can be read on both looks', () {
    for (final p in [Palette.darkMode, Palette.lightMode]) {
      final hot = hotColour(p).computeLuminance(), ground = p.dark ? 0.01 : 1.0;
      final (a, b) = hot > ground ? (hot, ground) : (ground, hot);
      expect((a + .05) / (b + .05), greaterThan(4.5));
    }
  });
}
