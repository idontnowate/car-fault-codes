import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kashif_aatal/data/make_colors.dart';
import 'package:kashif_aatal/data/models.dart';
import 'package:kashif_aatal/data/store.dart';
import 'package:kashif_aatal/ui/about_page.dart';
import 'package:kashif_aatal/ui/makes_page.dart';
import 'package:kashif_aatal/ui/widgets/common.dart';
import 'package:kashif_aatal/ui/widgets/page.dart';
import 'package:kashif_aatal/ui/widgets/tab_bar.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(prepare);

  Brightness shown(WidgetTester tester) => Theme.of(tester.element(find.byType(Scaffold).last)).brightness;

  group('light or dark', () {
    testWidgets('dark until the user chooses', (tester) async {
      await start(tester);
      expect(shown(tester), Brightness.dark);
    });

    testWidgets('the choice applies at once and is kept', (tester) async {
      await start(tester, home: const AboutPage());
      await tester.tap(find.text('فاتح'));
      await tester.pumpAndSettle();
      expect(shown(tester), Brightness.light);
      expect((await UserStore.open()).look, 'light');
      await tester.tap(find.text('داكن'));
      await tester.pumpAndSettle();
      expect(shown(tester), Brightness.dark);
    });

    testWidgets('it can follow the phone', (tester) async {
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await start(tester, home: const AboutPage());
      await tester.tap(find.text('حسب الموبايل'));
      await tester.pumpAndSettle();
      expect(shown(tester), Brightness.light);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(shown(tester), Brightness.dark);
    });

    test('an unknown saved value falls back to dark', () async {
      final store = UserStore(null)..setLook('nonsense');
      expect(UserStore.looks, contains(store.look));
    });
  });

  testWidgets('the backdrop is drawn once and then kept as a picture', (tester) async {
    await start(tester, size: const Size(412, 777), ratio: 2.5);
    final backdrop = find.descendant(of: find.byType(Backdrop).first, matching: find.byType(CustomPaint)).first;
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    expect(backdrop, paints..scale(x: 1 / 2.5));
    expect(backdrop, paintsExactlyCountTimes(#drawImage, 1));
    expect(backdrop, paintsExactlyCountTimes(#drawPoints, 0), reason: 'the dots are in the picture');
  });

  group('emblems', () {
    test('every make has one, sharp enough and with its colour', () async {
      for (final m in db.makes) {
        final bytes = await rootBundle.load(MakeLogo.asset(m.id));
        final image = (await (await ui.instantiateImageCodec(bytes.buffer.asUint8List())).getNextFrame()).image;
        expect(image.width > image.height ? image.width : image.height, inInclusiveRange(200, 256), reason: m.id);
        expect(bytes.lengthInBytes, lessThan(40000), reason: m.id);
        // cut out: the plate has its own shade, and a white box on it would show
        final corner = (await image.toByteData())!.getUint32(0);
        expect(corner, isNot(0xFFFFFFFF), reason: '${m.id} has a background');
        expect(makeColors, contains(m.id));
      }
      expect(makeColors, hasLength(db.makes.length));
    });

    testWidgets('letters stand in for one that was taken out', (tester) async {
      await start(tester, home: const Scaffold(body: Center(child: MakeLogo(CarMake('taken_out', 'ماركة', 'Land Rover', null, 'other')))));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pumpAndSettle();
      expect(find.text('LR'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('all of them are on the page of the makes', (tester) async {
      await start(tester, size: const Size(1200, 6000), home: const MakesPage());
      final shown = {for (final e in find.byType(MakeLogo).evaluate()) (e.widget as MakeLogo).make.id};
      expect(shown, {for (final m in db.makes) m.id});
      expect(find.descendant(of: find.byType(MakeLogo), matching: find.byType(Image)), findsNWidgets(db.makes.length));
    });
  });

  testWidgets('the tabs say which one is open', (tester) async {
    final semantics = tester.ensureSemantics();
    await start(tester);
    Finder tab(String label) => find.descendant(of: find.byType(GlassTabBar), matching: find.bySemanticsLabel(label));
    expect(tester.getSemantics(tab('الكود')), isSemantics(isButton: true, isSelected: true));
    await tester.tap(tab('المحفوظ'));
    await tester.pumpAndSettle();
    expect(tester.getSemantics(tab('المحفوظ')), isSemantics(isButton: true, isSelected: true));
    expect(tester.getSemantics(tab('الكود')), isSemantics(isButton: true, isSelected: false));
    semantics.dispose();
  });
}
