import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kashif_aatal/data/database.dart';
import 'package:kashif_aatal/data/store.dart';
import 'package:kashif_aatal/main.dart';
import 'package:kashif_aatal/ui/home_page.dart';
import 'package:kashif_aatal/ui/intro.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(prepare);

  final whole = Intro.length + Intro.leaving + const Duration(milliseconds: 100);

  Future<Completer<(CodeDatabase, UserStore)>> open(WidgetTester tester, {bool still = false}) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: still);
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    });
    final loading = Completer<(CodeDatabase, UserStore)>();
    await tester.pumpWidget(Start(load: () => loading.future));
    return loading;
  }

  Future<void> run(WidgetTester tester, Duration time) async {
    for (var t = Duration.zero; t < time; t += const Duration(milliseconds: 50)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('the animation plays once and gives way to the app', (tester) async {
    final loading = await open(tester);
    expect(find.byType(Intro), findsOneWidget);
    loading.complete((db, UserStore(null)));
    await run(tester, const Duration(milliseconds: 1000));
    expect(find.byType(HomePage), findsNothing, reason: 'the app is not built while the sign is drawn');
    await run(tester, const Duration(milliseconds: 800));
    expect(find.byType(HomePage), findsOneWidget, reason: 'the app is ready underneath before the picture goes');
    expect(find.byType(Intro), findsOneWidget);
    await run(tester, whole - const Duration(milliseconds: 1800));
    expect(find.byType(Intro), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('اكتب كود العطل'), findsOneWidget);
  });

  for (final look in ['dark', 'light']) {
    testWidgets('the picture reaches behind the buttons of the phone from the first screen on: $look', (tester) async {
      final colours = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (c) async {
        if (c.method == 'SystemChrome.setSystemUIOverlayStyle') colours.add((c.arguments as Map)['systemNavigationBarColor']);
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      SharedPreferences.setMockInitialValues({'look': look});
      final saved = await UserStore.open();
      final loading = await open(tester);
      loading.complete((db, saved));
      await run(tester, whole);
      await tester.pumpAndSettle();
      expect(find.byType(HomePage), findsOneWidget);
      expect(colours, isNotEmpty);
      expect(colours, everyElement(0), reason: 'see-through');
    });
  }

  testWidgets('it waits when reading the codes takes longer', (tester) async {
    final loading = await open(tester);
    await run(tester, whole * 2);
    expect(find.byType(Intro), findsOneWidget);
    expect(find.text('كاشف الأعطال'), findsOneWidget);
    loading.complete((db, UserStore(null)));
    await run(tester, Intro.leaving + const Duration(milliseconds: 200));
    expect(find.byType(Intro), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('a tap skips it', (tester) async {
    final loading = await open(tester);
    loading.complete((db, UserStore(null)));
    await run(tester, const Duration(milliseconds: 200));
    await tester.tap(find.byType(Intro));
    await run(tester, Intro.leaving + const Duration(milliseconds: 100));
    expect(find.byType(Intro), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('a tap before the codes are read is remembered', (tester) async {
    final loading = await open(tester);
    await run(tester, const Duration(milliseconds: 200));
    await tester.tap(find.byType(Intro));
    await run(tester, const Duration(milliseconds: 300));
    expect(find.byType(Intro), findsOneWidget);
    loading.complete((db, UserStore(null)));
    await run(tester, Intro.leaving + const Duration(milliseconds: 200));
    expect(find.byType(Intro), findsNothing);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('without animations the sign stands still', (tester) async {
    final loading = await open(tester, still: true);
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('كاشف الأعطال'), findsOneWidget);
    loading.complete((db, UserStore(null)));
    await tester.pumpAndSettle();
    expect(find.byType(Intro), findsNothing);
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('codes that cannot be read are reported, and can be tried again', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var attempts = 0;
    await tester.pumpWidget(Start(load: () async => ++attempts == 1 ? throw StateError('damaged') : (db, UserStore(null))));
    await run(tester, const Duration(milliseconds: 200));
    expect(find.text('ما انفتحت قاعدة الكودات'), findsOneWidget);
    await tester.tap(find.text('حاول مرة ثانية'));
    await run(tester, whole + const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(find.byType(HomePage), findsOneWidget);
  });
}
