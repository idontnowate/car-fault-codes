import 'bay.dart';
import 'body.dart';
import 'cabin.dart';
import 'chassis.dart';
import 'driveline.dart';
import 'engine.dart';
import 'kit.dart';
import 'model.dart';

/// Which engine is under the bonnet.
enum Layout { inline, hybrid, v6, v8, v12 }

/// Puts the whole car together. It is made of numbers only, so the app has no model files to carry.
CarModel buildCar(Layout layout) {
  final kit = Kit(), body = <Piece>[];
  _work(kit, body, layout).forEach((_) {});
  return CarModel([...body, ...kit.done()], ways: kit.ways)..ready();
}

/// The same with a [rest] every few milliseconds, for browsers: they draw and calculate on one thread.
Future<CarModel> buildCarSlowly(Layout layout, Future<void> Function() rest) async {
  final kit = Kit(), body = <Piece>[], watch = Stopwatch()..start();
  Future<void> work(Iterable<void> steps) async {
    for (final _ in steps) {
      if (watch.elapsedMilliseconds < 4) continue;
      await rest();
      watch.reset();
    }
  }

  await work(_work(kit, body, layout));
  final pieces = [...body, ...kit.done()];
  await work(pieces.map((p) => p.refine()));
  final model = CarModel(pieces, ways: kit.ways);
  await rest();
  return model..ready();
}

Iterable<void> _work(Kit kit, List<Piece> body, Layout layout) sync* {
  final hybrid = layout == Layout.hybrid;
  final each = switch (layout) { Layout.v6 => 3, Layout.v8 => 4, Layout.v12 => 6, _ => 0 }, twin = each > 0;
  yield* bodyPieces(body);
  yield null;
  kit.grain = .14;
  yield* twin ? vEngine(kit, each) : inlineEngine(kit);
  yield null;
  twin ? longGearbox(kit, 1.690 - (each - 1) * .100 - .082) : transaxle(kit, hybrid: hybrid);
  if (!twin) rearTakeOff(kit);
  yield null;
  kit.grain = .3;
  chassis(kit);
  yield null;
  underbody(kit, twin: twin);
  yield null;
  kit.grain = .14;
  engineBay(kit, twin: twin, hybrid: hybrid);
  yield null;
  kit.grain = .3;
  cabin(kit, hybrid: hybrid);
  yield null;
}
