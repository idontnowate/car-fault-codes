import 'dart:math' as math;

import 'model.dart';
import 'shape.dart';

/// Collects the pieces while the car is put together.
class Kit {
  final pieces = <Piece>[];

  /// Ways through the car that something flows along: air, exhaust, fuel, water, current.
  final ways = <String, List<List<V>>>{};

  /// When the car is taken apart, a piece moves by [base], and away from [hub] by [spread] times its distance.
  V hub = V.zero, base = V.zero;
  double spread = 1;

  /// how finely the next pieces are cut, see [Piece.grain]
  double grain = .3;

  Piece call(String id, {Extra? only, bool inside = false, Motion? motion, List<(List<V>, double)> line = const [], V? away}) {
    final p = Piece(id, only: only, inside: inside, motion: motion, line: line, away: away, grain: grain);
    _homes[p] = (hub, base, spread);
    pieces.add(p);
    return p;
  }

  final _homes = <Piece, (V, V, double)>{};

  /// The pieces with their way out.
  List<Piece> done() {
    for (final MapEntry(key: p, value: (hub, base, spread)) in _homes.entries) {
      p.away ??= base + (p.centre - hub) * spread;
    }
    return pieces;
  }

  Piece operator [](String id) => pieces.firstWhere((p) => p.id == id);

  /// A sensor that is screwed in at [at] and looks out along [out], with its plug.
  Piece sensor(String id, V at, V out, {double size = 1, Stuff body = Stuff.blue, Extra? only, V? away}) {
    final d = out.unit, p = call(id, only: only, away: away);
    p.of(Stuff.steel)
      ..cylinder(at - d * (.012 * size), at + d * (.006 * size), .006 * size, cut: 0, sides: 8)
      ..cylinder(at + d * (.004 * size), at + d * (.016 * size), .0125 * size, sides: 6);
    p.of(body).cylinder(at + d * (.016 * size), at + d * (.036 * size), .0098 * size, cut: 0, sides: 10);
    p.of(Stuff.dark).turned(at + d * (.034 * size), d, [(0, 0), (0, .0165 * size), (.022 * size, .0165 * size), (.022 * size, 0)], sides: 4, sharp: -1);
    return p;
  }

  /// An oxygen sensor or another long probe in the exhaust.
  Piece probe(String id, V at, V out, {Stuff body = Stuff.steel, Extra? only}) {
    final d = out.unit, p = call(id, only: only);
    p.of(body)
      ..cylinder(at - d * .02, at + d * .004, .0075, cut: 0, sides: 8)
      ..cylinder(at + d * .002, at + d * .014, .0145, sides: 6)
      ..cylinder(at + d * .014, at + d * .058, .0105, r2: .0095, cut: 0, sides: 10);
    p.of(Stuff.blue).cylinder(at + d * .056, at + d * .066, .0085, cut: 0, sides: 8);
    p.of(Stuff.dark).pipe([at + d * .06, at + d * .085 + V.up * .004, at + d * .10 + V.up * .03], .0042, sides: 5, steps: 5);
    return p;
  }

  /// An electric valve: a coil with a plug on a small body.
  Piece valve(String id, V at, V out, {double size = 1, Stuff body = Stuff.dark, Extra? only}) {
    final d = out.unit, p = call(id, only: only);
    p.of(Stuff.steel).cylinder(at - d * (.012 * size), at + d * (.012 * size), .012 * size, sides: 10);
    p.of(body).cylinder(at + d * (.010 * size), at + d * (.046 * size), .0175 * size, sides: 12);
    p.of(Stuff.dark).turned(at + d * (.044 * size), d, [(0, 0), (0, .015 * size), (.018 * size, .015 * size), (.018 * size, 0)], sides: 4, sharp: -1);
    return p;
  }

  /// A thin wire or a hose.
  void hose(Piece p, Stuff stuff, List<V> way, double r, {int sides = 7, int? steps}) => p.of(stuff).pipe(way, r, sides: sides, steps: steps);
}

/// One row of cylinders: the line of the crankshaft and the three directions along it, to the top and to the intake.
class Bank {
  const Bank(this.id, this.root, this.axis, this.up, this.side, this.cylinders);
  final int id;
  final V root, axis, up, side;

  /// number, place along the crankshaft, and the angle of the crankshaft when it fires
  final List<(int, double, double)> cylinders;

  V at(double along, double high, double out) => root + axis * along + up * high + side * out;
  (V, V, V) get axes => (axis, up, side);
}

double degrees(double d) => d * math.pi / 180;
