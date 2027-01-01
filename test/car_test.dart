import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:kashif_aatal/car/build.dart';
import 'package:kashif_aatal/car/fails.dart';
import 'package:kashif_aatal/car/look.dart';
import 'package:kashif_aatal/car/model.dart';
import 'package:kashif_aatal/car/names.dart';
import 'package:kashif_aatal/car/places.dart';
import 'package:kashif_aatal/car/scene.dart';
import 'package:kashif_aatal/car/shape.dart';
import 'package:kashif_aatal/car/systems.dart';
import 'package:kashif_aatal/data/lamps.dart';
import 'package:kashif_aatal/data/store.dart';
import 'package:kashif_aatal/ui/car/car_page.dart';
import 'package:kashif_aatal/ui/car/garage.dart';
import 'package:kashif_aatal/ui/car/place_card.dart';
import 'package:kashif_aatal/ui/car/view.dart';
import 'package:kashif_aatal/ui/code_page.dart';
import 'package:kashif_aatal/ui/lamps_page.dart';
import 'package:kashif_aatal/ui/lists_page.dart';
import 'package:kashif_aatal/ui/scan_result_page.dart';
import 'package:kashif_aatal/ui/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

late final Map<Layout, Car> cars;

/// Without the signs that only keep a number beside its word.
String plain(String s) => s.replaceAll('\u00A0', ' ').replaceAll(RegExp('[\u2066-\u2069]'), '');

/// The pieces on a line, found the slow way: with every triangle of the car.
Set<int> crossedSlowly(CarModel m, V start, V way, double apart) {
  final d = way.unit, out = <int>{};
  for (final run in m.runs) {
    if (run.stuff == Stuff.shell || run.stuff == Stuff.glass) continue;
    final from = start - m.pieces[run.piece].away! * apart;
    for (var t = run.first * 3; t < run.last * 3; t += 3) {
      V corner(int k) {
        final c = 3 * (m.faces[t + k] + run.from);
        return V(m.points[c], m.points[c + 1], m.points[c + 2]);
      }

      final a = corner(0), e = corner(1) - a, f = corner(2) - a, p = d.cross(f), det = e.dot(p);
      if (det.abs() < 1e-12) continue;
      final s = from - a, u = s.dot(p) / det, q = s.cross(e), v = d.dot(q) / det;
      if (u >= 0 && u <= 1 && v >= 0 && u + v <= 1 && f.dot(q) / det > .004) out.add(run.piece);
    }
  }
  return out;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await prepare();
    cars = {for (final l in Layout.values) l: Car(l, buildCar(l))};
  });

  group('the model', () {
    test('has whole shapes', () {
      for (final car in cars.values) {
        final m = car.model;
        expect(m.points.every((v) => v.isFinite && v.abs() < 2.7), isTrue, reason: 'nothing lies next to the car');
        for (var i = 0; i < m.normals.length; i += 3) {
          final l = m.normals[i] * m.normals[i] + m.normals[i + 1] * m.normals[i + 1] + m.normals[i + 2] * m.normals[i + 2];
          if ((l - 1).abs() > .02) fail('${car.layout}: a corner that faces nowhere');
        }
        for (final run in m.runs) {
          expect(run.to - run.from, lessThan(65536));
          for (var t = run.first * 3; t < run.last * 3; t++) {
            if (m.faces[t] >= run.to - run.from) fail('${car.layout} ${m.pieces[run.piece].id}: a triangle without a corner');
          }
        }
      }
    });

    test('gives every piece its own id and an Arabic name', () {
      for (final car in cars.values) {
        final ids = [for (final p in car.model.pieces) p.id];
        expect(ids.toSet(), hasLength(ids.length));
        for (var i = 0; i < ids.length; i++) {
          expect(pieceNames, contains(kindOf(ids[i])));
          expect(car.name(i), matches(RegExp('[\u0621-\u064A]')), reason: ids[i]);
        }
        for (final (i, p) in car.model.pieces.indexed) {
          if (p.inside) expect(car.focus.home[i], isNonNegative, reason: '${p.id} is closed in something');
        }
      }
    });

    test('finds what lies on a line, like a search through every triangle', () {
      final chance = math.Random(3);
      for (final car in cars.values) {
        final m = car.model;
        for (var i = 0; i < 40; i++) {
          final from = m.pieces[chance.nextInt(m.pieces.length)].spot, way = V(chance.nextDouble() - .5, chance.nextDouble() - .4, chance.nextDouble() - .5);
          for (final apart in const [.0, .6]) {
            expect(m.crossed(from, way, (_) => true, apart: apart), crossedSlowly(m, from, way, apart));
          }
        }
      }
    });

    test('is the same when it is built with breaks', () async {
      var breaks = 0;
      final m = await buildCarSlowly(Layout.v6, () async => breaks++), other = cars[Layout.v6]!.model;
      expect(breaks, greaterThan(0));
      expect(m.points, orderedEquals(other.points));
      expect(m.faces, orderedEquals(other.faces));
    });

    test('stays below what one picture can hold, and draws something from every side', () {
      for (final car in cars.values) {
        for (final (yaw, pitch, scale) in const [(-.6, .3, 1.0), (2.4, .1, 1.0), (.5, -1.2, 1.0), (1.2, 1.4, 1.0), (-.6, .3, 5.0)]) {
          car.scene.prepare(Eye(Pose(yaw: yaw, pitch: pitch, scale: scale), const Size(390, 300)), CarLook(true), (_) => Show.solid);
          final (corners, triangles) = car.scene.size;
          expect(corners, inInclusiveRange(1000, 65535));
          expect(triangles, greaterThan(1000));
        }
      }
    });
  });

  group('places', () {
    test('every code points to a piece of the car that is shown, and has a movement', () {
      var exact = 0, vague = 0;
      for (final e in db.all) {
        final place = placeOf(db, e), car = cars[place.layout]!;
        if (car.focus.find(place.pieces).isEmpty) fail('${e.id} ${e.ar}: ${place.pieces}');
        if (place.name.isEmpty || place.text.isEmpty) fail('${e.id}: no words for ${place.pieces}');
        if (place.exact) exact++;
        if (place.vague) vague++;
        final fault = Fault(db, e);
        if (!car.model.index.containsKey(fault.unit)) fail('${e.id} is wired to ${fault.unit}, which this car does not have');
      }
      expect(exact, greaterThan(11000));
      expect(vague, lessThan(200));
    });

    test('of well known codes', () {
      for (final (code, piece, name) in const [
        ('P0301', 'cylinder_1', 'السلندر 1'),
        ('P0304', 'cylinder_4', 'السلندر 4'),
        ('P0171', 'o2_1', 'حساس الأوكسجين الأمامي'),
        ('P0420', 'cat_1', 'الكتلايزر (دبة التلوث)'),
        ('P0102', 'maf', 'حساس تدفق الهواء (MAF)'),
        ('P0118', 'ect', 'حساس حرارة المحرك (ECT)'),
        ('P0335', 'ckp', 'حساس الكرنك (CKP)'),
        ('P0562', 'battery', 'البطارية'),
        ('C0035', 'wss_fr', 'حساس سرعة العجلة (ABS) (أمام يمين)'),
        ('C0530', 'abs_pump', 'مضخة الـABS'),
      ]) {
        final place = placeOf(db, db.lookup(code, null).entry!);
        expect(place.pieces.map(kindOf), contains(kindOf(piece)), reason: code);
        if (piece != kindOf(piece)) expect(place.pieces, contains(piece), reason: code);
        expect(plain(place.name), name, reason: code);
      }
      // a car with that many cylinders is shown
      expect(placeOf(db, db.lookup('P0306', null).entry!).layout, Layout.v6);
      expect(placeOf(db, db.lookup('P0308', null).entry!).layout, Layout.v8);
      expect(placeOf(db, db.lookup('P0312', null).entry!).layout, Layout.v12);
      expect(placeOf(db, db.lookup('P0A80', null).entry!).layout, Layout.hybrid);
      expect(placeOf(db, db.lookup('P0304', null).entry!).layout, Layout.inline);
    });

    test('every part of the database is somewhere in the car, and every piece leads to a part', () {
      for (final p in db.parts) {
        final place = placeIn(p.id, '', '');
        expect(cars[place.layout]!.focus.find(place.pieces), isNotEmpty, reason: p.id);
      }
      final ids = {for (final p in db.parts) p.id}, kinds = {for (final c in cars.values) ...c.focus.kinds};
      for (final MapEntry(key: kind, value: part) in partOfKind.entries) {
        expect(kinds, contains(kind));
        expect(ids, contains(part));
      }
    });

    test('every system has its pieces and its ways', () {
      for (final car in cars.values) {
        for (final s in CarSystem.values.where((s) => s != CarSystem.all && (s.layout == null || s.layout == car.layout))) {
          final there = s.kinds.where(car.focus.kinds.contains);
          expect(there.length, greaterThan(s.kinds.length ~/ 2), reason: '${s.name} in ${car.layout}');
          for (final way in s.ways.keys) {
            expect(car.model.ways, contains(way), reason: '${s.name} in ${car.layout}');
          }
        }
      }
    });
  });

  group('the view', () {
    test('of the whole car fits into every size', () {
      for (final car in cars.values) {
        for (final size in const [Size(320, 236), Size(390, 500), Size(1200, 300), Size(120, 400)]) {
          for (final (yaw, apart) in const [(-.62, 0.0), (.4, 0.0), (1.6, 0.0), (3.0, 0.0), (-.62, 1.0), (1.6, .4)]) {
            final eye = Eye(car.focus.fit(Pose(yaw: yaw), size, apart: apart), size);
            for (final p in car.model.pieces.where((p) => p.only == null)) {
              final (x, y, _) = eye.see(p.centre + p.away! * apart);
              expect(x, inInclusiveRange(0, size.width), reason: '${p.id} in $size, taken apart by $apart');
              expect(y, inInclusiveRange(0, size.height), reason: '${p.id} in $size, taken apart by $apart');
            }
          }
        }
      }
    });

    test('of a piece has it in the middle, with nothing solid in front of it', () {
      const size = Size(358, 286);
      for (final car in [cars[Layout.inline]!, cars[Layout.v8]!, cars[Layout.hybrid]!]) {
        final m = car.model, focus = car.focus;
        for (var i = 0; i < m.pieces.length; i++) {
          for (final apart in const [.0, 1.0]) {
            final eye = Eye(focus.pose([i], size, apart: apart), size), front = focus.before([i], eye.near, apart: apart);
            final at = m.pieces[i].spot + m.pieces[i].away! * apart;
            final (x, y, _) = eye.see(at);
            expect(Offset(x, y) - size.center(Offset.zero), within(distance: 120, from: Offset.zero), reason: '${m.pieces[i].id}, taken apart by $apart');
            expect(m.crossed(at, eye.near, (k) => k != i && !front.contains(k), apart: apart), isEmpty, reason: '${m.pieces[i].id}, taken apart by $apart');
          }
        }
      }
    });
  });

  /// Where a piece is on the screen.
  Offset on(WidgetTester tester, String piece) {
    final view = tester.state<CarViewState>(find.byType(CarView));
    return tester.getTopLeft(find.byType(CarView)) + view.placeOf(view.widget.car.model.index[piece]!);
  }

  testWidgets('the page of a code shows where the fault is, and the car opens large', (tester) async {
    await start(tester, home: const CodePage(code: 'P0301'), size: const Size(390, 1800));
    expect(find.text('وين العطل؟'), findsOneWidget);
    expect(find.descendant(of: find.byType(PlaceCard), matching: find.text('السلندر\u00A01')), findsOneWidget);
    expect(find.text(Fail.misfire.label), findsOneWidget);
    expect(find.text(Fail.misfire.meaning), findsOneWidget);
    final spot = tester.widget<CarView>(find.byType(CarView)).spot!;
    expect(tester.widget<CarView>(find.byType(CarView)).car.model.pieces[spot.pieces.first].id, 'cylinder_1');

    await tester.tap(find.text('كبّر').first);
    await tester.pumpAndSettle();
    expect(find.byType(CarPage), findsOneWidget);
    expect(find.text('مكان العطل'), findsOneWidget);
    expect(find.textContaining('شرح'), findsNothing, reason: 'the user comes from there');
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.byType(CarPage), findsNothing);
  });

  testWidgets('a code that names no part says so', (tester) async {
    final vague = db.all.firstWhere((e) => placeOf(db, e).vague);
    await start(tester, home: CodePage(code: vague.code, table: vague.table), size: const Size(390, 1800));
    expect(find.descendant(of: find.byType(PlaceCard), matching: find.textContaining('الكود ما يسمّي قطعة معينة')), findsOneWidget);
  });

  testWidgets('the codes of a car are numbered on it', (tester) async {
    final record = ScanRecord(time: DateTime(2026, 12, 31), makeId: 'toyota', vin: null, stored: const ['P0301', 'P0420'], pending: const ['P0442', 'P3FFF'], permanent: const ['P0301']);
    await start(tester, home: ScanResultPage(record: record));
    final view = tester.widget<CarView>(find.byType(CarView));
    expect([for (final p in view.pins) p.number], [1, 2, 3], reason: 'each known code once');
    await tester.tapAt(tester.getTopLeft(find.byType(CarView)) + tester.state<CarViewState>(find.byType(CarView)).pinOf(2));
    await tester.pumpAndSettle();
    expect(find.byType(CarPage), findsOneWidget);
    expect(find.descendant(of: find.byType(CarPage), matching: find.text('الكتلايزر (دبة التلوث)')), findsOneWidget, reason: 'the page begins with the number that was touched');

    await tester.tap(find.descendant(of: find.byType(CarPage), matching: find.text('الكل')).last);
    await tester.pumpAndSettle();
    expect(find.text('كل رقم هو كود من سيارتك'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(CarPage), matching: find.text('P0442')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'شرح ${ltr('P0442')} كامل'));
    await tester.pumpAndSettle();
    expect(tester.widget<CodePage>(find.byType(CodePage)).code, 'P0442');
  });

  testWidgets('a car without known codes has no map', (tester) async {
    await start(tester, home: ScanResultPage(record: ScanRecord(time: DateTime(2026), makeId: null, vin: null, stored: const [], pending: const [], permanent: const [])));
    expect(find.byType(CarView), findsNothing);
  });

  for (final (name, size, bars, pane) in const [
    ('320 x 568', Size(320, 568), (20.0, 0.0), false),
    ('a browser on a phone', Size(390, 664), (0.0, 0.0), true),
    ('360 x 800 with buttons', Size(360, 800), (24.0, 48.0), true),
    ('landscape', Size(780, 360), (24.0, 0.0), true),
    ('a computer', Size(1280, 800), (0.0, 0.0), true),
  ]) {
    testWidgets('the home page leads to the car: $name', (tester) async {
      await start(tester, size: size, bars: bars);
      if (size.height > size.width) expect(find.text('P0420').hitTestable(), findsOneWidget, reason: 'a code stays in view beside it');
      final way = pane ? find.text('مجسم السيارة 3D') : find.byTooltip('مجسم السيارة');
      await tester.ensureVisible(way);
      await tester.pumpAndSettle();
      await tester.tap(way);
      await tester.pumpAndSettle();
      expect(find.byType(CarPage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('looking around in the car', (tester) async {
    await start(tester, size: const Size(390, 844));
    await tester.tap(find.text('مجسم السيارة 3D'));
    await tester.pumpAndSettle();
    CarView view() => tester.widget<CarView>(find.byType(CarView));
    expect(find.text('السيارة من داخل'), findsOneWidget);
    expect((view().spot, view().system, view().running), (null, null, false));

    await tester.tap(find.text('شغّل المحرك'));
    await tester.pump();
    expect(view().running, isTrue);
    expect(view().flows, isNotEmpty, reason: 'air, fuel, exhaust and water flow');
    await tester.tap(find.text('طفّي المحرك'));
    await tester.pump();

    await tester.tap(find.text('V8'));
    await tester.pumpAndSettle();
    expect((view().car as Car).layout, Layout.v8);

    await tester.drag(find.byType(Slider), const Offset(120, 0));
    await tester.pumpAndSettle();
    expect(view().apart, greaterThan(.3));

    for (final s in CarSystem.values) {
      await tester.ensureVisible(find.widgetWithText(Pill, s.label));
      await tester.tap(find.widgetWithText(Pill, s.label));
      await tester.pumpAndSettle();
      expect(find.text(s.works), findsOneWidget, reason: s.name);
      expect(view().system == null, s == CarSystem.all);
      if (s.layout != null) expect((view().car as Car).layout, s.layout);
    }
  });

  testWidgets('a touched piece says what it is, and leads to its codes', (tester) async {
    await start(tester, home: const CarPage());
    await tester.tapAt(on(tester, 'wheel_fr'));
    await tester.pumpAndSettle();
    expect(find.text('العجلة (أمام يمين)'), findsOneWidget);
    await tester.tapAt(on(tester, 'wheel_fr'));
    await tester.pumpAndSettle();

    // the same way the page of a part begins
    final maf = db.parts.indexWhere((p) => p.id == 'maf');
    await start(tester, home: PartPage(part: maf));
    await tester.tap(find.text('وين مكانها؟'));
    await tester.pumpAndSettle();
    final view = tester.widget<CarView>(find.byType(CarView));
    expect(view.car.model.pieces[view.spot!.pieces.single].id, 'maf');
    expect(find.textContaining('كوداتها'), findsNothing, reason: 'the user comes from its codes');
    await tester.tap(find.byTooltip('سد'));
    await tester.pumpAndSettle();
    expect(tester.widget<CarView>(find.byType(CarView)).spot, isNull);
  });

  testWidgets('a piece stays in the middle while the car is taken apart around it', (tester) async {
    await start(tester, home: CarPage(entries: [db.lookup('P0301', null).entry!]));
    Offset middle() => tester.getRect(find.byType(CarView)).topCenter + Offset(0, (tester.getRect(find.byType(CarView)).height - tester.widget<CarView>(find.byType(CarView)).cover.bottom) / 2);
    expect(on(tester, 'cylinder_1'), within(distance: 90, from: middle()));
    await tester.drag(find.byType(Slider), const Offset(-160, 0));
    await tester.pumpAndSettle();
    expect(tester.widget<CarView>(find.byType(CarView)).apart, 1);
    expect(on(tester, 'cylinder_1'), within(distance: 90, from: middle()));

    // the same for one that is touched in the car taken apart
    await start(tester, home: const CarPage());
    await tester.drag(find.byType(Slider), const Offset(-160, 0));
    await tester.pumpAndSettle();
    await tester.tapAt(on(tester, 'wheel_fr'));
    await tester.pumpAndSettle();
    expect(find.text('العجلة (أمام يمين)'), findsOneWidget);
    expect(on(tester, 'wheel_fr'), within(distance: 90, from: middle()));
  });

  testWidgets('the codes of a lamp on the car', (tester) async {
    await start(tester, home: LampPage(lamp: lamps.firstWhere((l) => l.id == 'oil')), size: const Size(390, 2400));
    await tester.tap(find.text('وين مكانها بالسيارة؟'));
    await tester.pumpAndSettle();
    expect(tester.widget<CarView>(find.byType(CarView)).pins.length, greaterThan(1));
  });

  group('the car is no burden:', () {
    setUp(() {
      Garage.ready(Layout.inline); // built once, and there from now on
      Garage.atOnce = false;
    });
    tearDown(() => Garage.atOnce = true);

    testWidgets('it does not move before it is seen, nor when it is out of view, and it rests after a while', (tester) async {
      await start(tester, home: const CodePage(code: 'P0118'), size: const Size(320, 520));
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse, reason: 'the car is below the edge of the screen');

      await tester.drag(find.byType(Scrollable).first, const Offset(0, -420));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isTrue, reason: 'the camera flies to the fault');
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 420));
      expect(await tester.pumpAndSettle(), lessThan(20), reason: 'nothing moves where nobody sees it');

      await tester.drag(find.byType(Scrollable).first, const Offset(0, -420));
      expect(await tester.pumpAndSettle(), inInclusiveRange(100, 260), reason: 'the signs rest after some seconds');
      await tester.drag(find.byType(CarView), const Offset(60, 0));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isTrue, reason: 'a touch wakes them');
      await tester.pumpAndSettle();
    });

    testWidgets('it stands still for people who have turned movement off', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await start(tester, home: const CodePage(code: 'P0118'), size: const Size(390, 1500));
      expect(await tester.pumpAndSettle(), lessThan(5));
      expect(find.byType(CarView), findsOneWidget);
    });
  });
}
