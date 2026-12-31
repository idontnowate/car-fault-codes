import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kashif_aatal/app.dart';
import 'package:kashif_aatal/data/database.dart';
import 'package:kashif_aatal/data/store.dart';
import 'package:kashif_aatal/ui/car/garage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

late CodeDatabase db;
late UserStore store;

/// Loads the real database and the real letter shapes: the square test font would report
/// overflows that no phone shows.
Future<void> prepare() async {
  Garage.atOnce = true;
  db = await CodeDatabase.load();
  for (final (family, files) in const [
    ('PlexArabic', ['IBMPlexSansArabic-Regular', 'IBMPlexSansArabic-Medium', 'IBMPlexSansArabic-SemiBold', 'IBMPlexSansArabic-Bold']),
    ('PlexMono', ['IBMPlexMono-Medium', 'IBMPlexMono-SemiBold']),
  ]) {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(rootBundle.load('assets/fonts/$f.ttf'));
    }
    await loader.load();
  }
}

/// Opens the app, or only [home], on a screen of the given size.
/// [bars] is the height of the phone's own bars above and below.
Future<void> start(WidgetTester tester, {Widget? home, Size size = const Size(390, 844), (double, double) bars = (0, 0), double text = 1, double ratio = 1, Map<String, Object> saved = const {}}) async {
  final insets = FakeViewPadding(top: bars.$1 * ratio, bottom: bars.$2 * ratio);
  tester.view
    ..physicalSize = size * ratio
    ..devicePixelRatio = ratio
    ..padding = insets
    ..viewPadding = insets;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
  SharedPreferences.setMockInitialValues(saved);
  store = await UserStore.open();
  await tester.pumpWidget(KashifApp(key: UniqueKey(), db: db, store: store, home: home));
  await tester.pumpAndSettle();
}
