import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../car/build.dart';
import '../../car/focus.dart';
import '../../car/inside/parts.dart';
import '../../car/inside/work.dart' show Bit, Inside;
import '../../car/model.dart';
import '../../car/names.dart';
import '../../car/places.dart';
import '../../car/scene.dart';

/// A 3D model that is ready to be shown: a whole car, or one part of it that was opened.
abstract class Shown {
  Shown(this.model) : focus = CarFocus(model);
  final CarModel model;
  final CarFocus focus;

  /// one for all views: each of them works out its picture right before it is drawn
  late final CarScene scene = CarScene(model);

  String name(int piece);
}

class Car extends Shown {
  Car(this.layout, super.model);
  final Layout layout;

  bool get twin => isTwin(layout);

  @override
  String name(int piece) => nameOf(model.pieces[piece].id, twin: twin);
}

/// A part with what is inside it.
class Opened extends Shown {
  Opened(this.part, super.model, this.bits, this.owner);
  final Inside part;

  /// its inner pieces in words; the first ones of the model are the same in the same order
  final List<Bit> bits;

  /// for each piece of the model the inner piece it belongs to: what was cut out belongs to the one it was cut from
  final List<int> owner;

  @override
  String name(int piece) => bits[owner[piece]].name;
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

/// Opens the parts, and keeps the last ones.
abstract final class Workshop {
  static final _ready = <String, Opened>{};
  static final _coming = <String, Future<Opened>>{};

  static Opened? ready(String id) => Garage.atOnce ? _keep(_ready[id] ?? _shown(id, buildPart(id))) : _ready[id];

  static Future<Opened> get(String id) => _coming[id] ??= _build(id);

  static Future<Opened> _build(String id) async => _ready[id] ?? _keep(_shown(id, kIsWeb ? buildPart(id) : await compute(buildPart, id)));

  static Opened _shown(String id, (CarModel, List<Bit>, List<int>) made) => Opened(insides[id]!, made.$1, made.$2, made.$3);

  static Opened _keep(Opened part) {
    _ready
      ..remove(part.part.id)
      ..[part.part.id] = part;
    while (_ready.length > 6) {
      final old = _ready.keys.first;
      _ready.remove(old);
      _coming.remove(old);
    }
    return part;
  }
}
