import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../car/build.dart';
import '../../car/focus.dart';
import '../../car/model.dart';
import '../../car/names.dart';
import '../../car/places.dart';
import '../../car/scene.dart';

/// A car that is ready to be shown.
class Car {
  Car(this.layout, this.model) : focus = CarFocus(model);
  final Layout layout;
  final CarModel model;
  final CarFocus focus;

  /// one for all views: each of them works out its picture right before it is drawn
  late final CarScene scene = CarScene(model);

  bool get twin => isTwin(layout);
  String name(int piece) => nameOf(model.pieces[piece].id, twin: twin);
}

/// Builds the cars and keeps the last ones.
abstract final class Garage {
  static final _ready = <Layout, Car>{};
  static final _coming = <Layout, Future<Car>>{};

  /// for tests: a car is there at once, and nothing in it moves by itself
  static bool atOnce = false;

  /// nothing moves by itself: the user has turned movement off in the settings of the phone
  static bool still(BuildContext context) => atOnce || MediaQuery.disableAnimationsOf(context);

  static Car? ready(Layout layout) => atOnce ? _keep(_ready[layout] ?? Car(layout, buildCar(layout))) : _ready[layout];

  static Future<Car> get(Layout layout) => _coming[layout] ??= _build(layout);

  static Future<Car> _build(Layout layout) async {
    if (_ready[layout] case final car?) return car;
    // a phone has a second thread for this, a browser does it in small steps between two pictures
    final model = kIsWeb ? await buildCarSlowly(layout, () => Future<void>.delayed(const Duration(milliseconds: 4))) : await compute(buildCar, layout);
    return _keep(Car(layout, model));
  }

  static Car _keep(Car car) {
    _ready
      ..remove(car.layout)
      ..[car.layout] = car;
    // two are enough: the usual engine, and the one that was looked at last
    while (_ready.length > 2) {
      final old = _ready.keys.firstWhere((l) => l != Layout.inline);
      _ready.remove(old);
      _coming.remove(old);
    }
    return car;
  }
}
