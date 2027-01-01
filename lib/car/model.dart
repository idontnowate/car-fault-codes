import 'dart:math' as math;
import 'dart:typed_data';

import 'shape.dart';

/// What a surface looks like. ui/car_look.dart has the colours of each.
enum Stuff { shell, glass, steel, alloy, iron, dark, rubber, seat, copper, gold, red, blue, green, amber, orange, lamp, tail, white, paper, board, grey, cut }

/// Cars come with different equipment: these pieces are shown only when a code is about them.
/// The [lid] is what was cut out of a part to look inside.
enum Extra { turbo, diesel, gas, allWheel, air, smog, lid }

/// How a piece moves while the engine runs.
abstract class Motion {
  const Motion(this.at, this.axis);

  /// where the crankshaft stands as long as nothing runs
  static const rest = .7;

  /// the line it turns around
  final V at, axis;

  /// how far it has moved and turned when the crankshaft is at [angle]
  (V, double) pose(double angle);

  /// where a place on the piece is then, and [back] to where that was in the model
  V moved(V p, double angle) {
    final (move, turn) = pose(angle);
    return at + (p - at).turned(axis, turn) + move;
  }

  V back(V p, double angle) {
    final (move, turn) = pose(angle);
    return at + (p - move - at).turned(axis, -turn);
  }

  /// the same movement in a model that was made [by] times as large and moved by [to]
  Motion placed(double by, V to);
}

/// Turns [speed] times as fast as the crankshaft.
class Spin extends Motion {
  const Spin(super.at, super.axis, [this.speed = 1]);
  final double speed;

  @override
  (V, double) pose(double angle) => (V.zero, angle * speed);

  @override
  Spin placed(double by, V to) => Spin(at * by + to, axis, speed);
}

/// Goes to and fro along [axis], or turns to and fro around it with [Sway], once in each turn of the engine or [speed] times.
/// A piece that is switched on and off is [hard]: it jumps and waits.
class Slide extends Motion {
  const Slide(V way, this.far, {this.speed = 1, this.late = 0, this.hard = false}) : super(V.zero, way);
  final double far, speed, late;
  final bool hard;

  @override
  (V, double) pose(double angle) => (axis * (far * Sway.part(angle, speed, late, hard)), 0);

  @override
  Slide placed(double by, V to) => Slide(axis, far * by, speed: speed, late: late, hard: hard);
}

class Sway extends Motion {
  const Sway(super.at, super.axis, this.far, {this.speed = 1, this.late = 0, this.hard = false});
  final double far, speed, late;
  final bool hard;

  /// 0 at home and 1 at the other end
  static double part(double angle, double speed, double late, bool hard) {
    final t = .5 - .5 * math.cos((angle - .7) * speed - late);
    if (!hard) return t;
    final s = ((t - .30) / .24).clamp(0.0, 1.0);
    return s * s * (3 - 2 * s);
  }

  @override
  (V, double) pose(double angle) => (V.zero, far * part(angle, speed, late, hard));

  @override
  Sway placed(double by, V to) => Sway(at * by + to, axis, far, speed: speed, late: late, hard: hard);
}

/// A piston, or the rod under it: [at] is the pin between them when the piston is at the top.
class Stroke extends Motion {
  const Stroke(super.at, super.axis, this.up, this.fire, {this.crank = .043, this.rod = .152, this.swings = false});

  /// the way to the top
  final V up;

  /// angle of the crankshaft with the piston at the top
  final double fire;
  final double crank, rod;
  final bool swings;

  @override
  (V, double) pose(double angle) {
    final s = crank * math.sin(angle - fire);
    return (up * (crank * math.cos(angle - fire) + math.sqrt(rod * rod - s * s) - crank - rod), swings ? -math.asin(s / rod) : 0);
  }

  @override
  Stroke placed(double by, V to) => Stroke(at * by + to, axis, up, fire, crank: crank * by, rod: rod * by, swings: swings);
}

/// A valve that is pushed open once in two turns, most of all at [open].
class Push extends Motion {
  const Push(V way, this.open, [this.far = .010]) : super(V.zero, way);
  final double open, far;

  @override
  (V, double) pose(double angle) {
    const turn = 4 * math.pi, half = math.pi * .66;
    final d = (angle - open + turn / 2) % turn - turn / 2;
    return (d.abs() > half ? V.zero : axis * (far * math.pow(math.cos(d / half * math.pi / 2), 2)), 0);
  }

  @override
  Push placed(double by, V to) => Push(axis, open, far * by);
}

/// One piece of the car that has a name, can glow and can be touched.
class Piece {
  Piece(this.id, {this.only, this.inside = false, this.motion, this.line = const [], this.away, this.grain = .3});

  final String id;
  final Extra? only;

  /// hidden inside another piece: drawn only when the view is close to it
  final bool inside;
  Motion? motion;

  /// edges drawn as thin lines, with their width in millimetres
  final List<(List<V>, double)> line;

  /// where it goes when the car is taken apart
  V? away;

  /// the part of it that matters, when it has a cable or a hose
  V? heart;

  /// a place on it that is seen, for its number and its name to point at
  V? mark;

  /// where that place is when the crankshaft is at [angle]
  V markAt(double angle) => motion?.moved(mark ?? spot, angle) ?? mark ?? spot;

  /// the longest edge of a triangle; pieces that stand close together need short ones to be sorted well
  final double grain;

  final skins = <(Stuff, double), Mesh>{};

  /// The shape made of [stuff]. Details on a larger surface get a [lift], in metres: they are sorted as if they
  /// were that much closer, so the surface does not cover them.
  Mesh of(Stuff stuff, [double lift = 0]) => skins[(stuff, lift)] ??= Mesh();

  late final (V, double) _bounds = () {
    final lo = [1e9, 1e9, 1e9], hi = [-1e9, -1e9, -1e9];
    void take(int axis, double v) {
      if (v < lo[axis]) lo[axis] = v;
      if (v > hi[axis]) hi[axis] = v;
    }

    for (final m in skins.values) {
      for (var i = 0; i < m.points.length; i++) {
        take(i % 3, m.points[i]);
      }
    }
    for (final (way, _) in line) {
      for (final p in way) {
        take(0, p.x);
        take(1, p.y);
        take(2, p.z);
      }
    }
    final a = V(lo[0], lo[1], lo[2]), b = V(hi[0], hi[1], hi[2]);
    return (V.mix(a, b, .5), (b - a).length / 2);
  }();

  /// Makes it [by] times as large and moves it by [to], as long as it is not in a model yet.
  void place(double by, V to) {
    final old = Map.of(skins);
    skins.clear();
    for (final MapEntry(key: (stuff, lift), value: m) in old.entries) {
      final p = m.points.all, shift = [to.x, to.y, to.z];
      for (var i = 0; i < p.length; i++) {
        p[i] = p[i] * by + shift[i % 3];
      }
      skins[(stuff, lift * by)] = m;
    }
    away = away == null ? null : away! * by;
    heart = heart == null ? null : heart! * by + to;
    motion = motion?.placed(by, to);
  }

  bool _fine = false;

  /// Cuts long triangles into short ones, see [grain].
  void refine() {
    if (_fine) return;
    _fine = true;
    for (final MapEntry(key: (stuff, _), value: m) in skins.entries) {
      if (stuff != Stuff.shell && stuff != Stuff.glass) m.refine(grain);
    }
  }

  /// The shapes are in the arrays of the model now, only the size is still needed.
  void freeze() {
    _bounds;
    skins.clear();
  }

  V get centre => _bounds.$1;
  double get radius => _bounds.$2;

  /// where to point at, and how large it is there
  V get spot => heart ?? centre;
  double get reach => heart == null ? radius : math.min(radius, .045);
}

/// Triangles that share a piece and a look, next to each other in the arrays of the model.
class Run {
  const Run(this.piece, this.stuff, this.lift, this.from, this.to, this.first, this.last);
  final int piece;
  final Stuff stuff;
  final double lift;

  /// corners, and triangles
  final int from, to, first, last;
}

/// All pieces in flat arrays, ready to be turned and drawn many times a second.
class CarModel {
  CarModel(this.pieces, {this.ways = const {}}) {
    var corners = 0, triangles = 0;
    for (final p in pieces) {
      p.refine();
      for (final m in p.skins.values) {
        corners += m.count;
        triangles += m.corners.length ~/ 3;
      }
      for (final (way, _) in p.line) {
        lineDots += way.length;
      }
    }
    points = Float32List(corners * 3);
    normals = Float32List(corners * 3);
    faces = Uint16List(triangles * 3);
    var at = 0, t = 0;
    for (final (i, p) in pieces.indexed) {
      index[p.id] = i;
      for (final MapEntry(key: (stuff, lift), value: m) in p.skins.entries) {
        for (var k = 0, o = at * 3; k < m.points.length; k++) {
          points[o + k] = m.points[k];
          normals[o + k] = m.normals[k];
        }
        for (var k = 0, o = t * 3; k < m.corners.length; k++) {
          faces[o + k] = m.corners[k];
        }
        runs.add(Run(i, stuff, lift, at, at + m.count, t, t + m.corners.length ~/ 3));
        at += m.count;
        t += m.corners.length ~/ 3;
      }
      p.freeze();
    }
  }

  final List<Piece> pieces;

  /// ways through the car that something flows along
  final Map<String, List<List<V>>> ways;
  final index = <String, int>{};
  final runs = <Run>[];

  /// x, y and z of every corner, and the direction it faces
  late final Float32List points, normals;

  /// three corners for each triangle, counted from the first corner of its run
  late final Uint16List faces;
  int lineDots = 0;

  /// The triangles in each small box of the space that the car takes, to find quickly what lies along a line.
  static const _box = .06, _wide = 81, _high = 28, _deep = 37, _left = -2.48, _low = -.03, _back = -1.11;
  late final (Int32List, Int32List, Uint16List) _boxes = _sortIntoBoxes();

  /// Does the work for [crossed] that is needed only once.
  void ready() => _boxes;

  static int _cell(double at, double low, int most) {
    final i = ((at - low) * (1 / _box)).toInt();
    return i < 0 ? 0 : (i >= most ? most - 1 : i);
  }

  static int _first(int a, int b, int c) => a < b ? (a < c ? a : c) : (b < c ? b : c);
  static int _last(int a, int b, int c) => a > b ? (a > c ? a : c) : (b > c ? b : c);

  /// Where the triangles of each box begin in the second list, the triangles, and the run that each one belongs to.
  (Int32List, Int32List, Uint16List) _sortIntoBoxes() {
    final xs = Uint8List(cornerCount), ys = Uint8List(cornerCount), zs = Uint8List(cornerCount);
    for (var i = 0; i < xs.length; i++) {
      xs[i] = _cell(points[3 * i], _left, _wide);
      ys[i] = _cell(points[3 * i + 1], _low, _high);
      zs[i] = _cell(points[3 * i + 2], _back, _deep);
    }
    final starts = Int32List(_wide * _high * _deep + 1), owner = Uint16List(triangleCount);
    void each(Int32List? inside) {
      for (var k = 0; k < runs.length; k++) {
        final run = runs[k], base = run.from;
        if (run.stuff == Stuff.shell || run.stuff == Stuff.glass) continue;
        for (var t = run.first; t < run.last; t++) {
          final a = faces[3 * t] + base, b = faces[3 * t + 1] + base, c = faces[3 * t + 2] + base;
          final x1 = _last(xs[a], xs[b], xs[c]), y0 = _first(ys[a], ys[b], ys[c]), y1 = _last(ys[a], ys[b], ys[c]), z0 = _first(zs[a], zs[b], zs[c]), z1 = _last(zs[a], zs[b], zs[c]);
          owner[t] = k;
          for (var x = _first(xs[a], xs[b], xs[c]); x <= x1; x++) {
            for (var y = y0; y <= y1; y++) {
              for (var z = z0; z <= z1; z++) {
                final box = (x * _high + y) * _deep + z;
                inside == null ? starts[box + 1]++ : inside[starts[box]++] = t;
              }
            }
          }
        }
      }
    }

    each(null);
    for (var i = 1; i < starts.length; i++) {
      starts[i] += starts[i - 1];
    }
    final inside = Int32List(starts.last);
    each(inside);
    // each start has moved to the end of its box
    for (var i = starts.length - 2; i > 0; i--) {
      starts[i] = starts[i - 1];
    }
    starts[0] = 0;
    return (starts, inside, owner);
  }

  /// The pieces that a straight line from [from] along [way] goes through. The glass of the body does not count,
  /// and neither do pieces that [ask] says no to. In the car taken apart by [apart] every piece has moved.
  Set<int> crossed(V from, V way, bool Function(int piece) ask, {double apart = 0}) {
    if (apart > 0) return _crossedApart(from, way.unit, ask, apart);
    final (starts, inside, owner) = _boxes;
    final d = way.unit, out = <int>{};
    var x = _cell(from.x, _left, _wide), y = _cell(from.y, _low, _high), z = _cell(from.z, _back, _deep);
    // how far along the line the next box begins, and how far it is through one box
    double first(double at, double low, int cell, double d) => d == 0 ? double.infinity : (low + (cell + (d > 0 ? 1 : 0)) * _box - at) / d;
    var nx = first(from.x, _left, x, d.x), ny = first(from.y, _low, y, d.y), nz = first(from.z, _back, z, d.z);
    final sx = (_box / d.x).abs(), sy = (_box / d.y).abs(), sz = (_box / d.z).abs();
    while (true) {
      final box = (x * _high + y) * _deep + z;
      for (var k = starts[box], end = starts[box + 1]; k < end; k++) {
        final t = inside[k], run = runs[owner[t]], i = run.piece;
        if (out.contains(i)) continue;
        if (_hit(from, d, 3 * (faces[3 * t] + run.from), 3 * (faces[3 * t + 1] + run.from), 3 * (faces[3 * t + 2] + run.from)) && ask(i)) out.add(i);
      }
      if (nx <= ny && nx <= nz) {
        x += d.x > 0 ? 1 : -1;
        nx += sx;
        if (x < 0 || x >= _wide) return out;
      } else if (ny <= nz) {
        y += d.y > 0 ? 1 : -1;
        ny += sy;
        if (y < 0 || y >= _high) return out;
      } else {
        z += d.z > 0 ? 1 : -1;
        nz += sz;
        if (z < 0 || z >= _deep) return out;
      }
    }
  }

  // the boxes are of no use when each piece has gone its own way: here only pieces near the line are searched
  Set<int> _crossedApart(V from, V d, bool Function(int piece) ask, double apart) {
    final out = <int>{};
    for (final run in runs) {
      final i = run.piece, p = pieces[i];
      if (run.stuff == Stuff.shell || run.stuff == Stuff.glass || out.contains(i)) continue;
      final o = from - (p.away ?? V.zero) * apart, to = p.centre - o, along = to.dot(d);
      if (along < -p.radius || to.dot(to) - along * along > p.radius * p.radius || !ask(i)) continue;
      for (var t = 3 * run.first; t < 3 * run.last; t += 3) {
        if (_hit(o, d, 3 * (faces[t] + run.from), 3 * (faces[t + 1] + run.from), 3 * (faces[t + 2] + run.from))) {
          out.add(i);
          break;
        }
      }
    }
    return out;
  }

  bool _hit(V o, V d, int a, int b, int c) {
    final ax = points[a], ay = points[a + 1], az = points[a + 2];
    final ex = points[b] - ax, ey = points[b + 1] - ay, ez = points[b + 2] - az;
    final fx = points[c] - ax, fy = points[c + 1] - ay, fz = points[c + 2] - az;
    final px = d.y * fz - d.z * fy, py = d.z * fx - d.x * fz, pz = d.x * fy - d.y * fx;
    final det = ex * px + ey * py + ez * pz;
    if (det.abs() < 1e-12) return false;
    final sx = o.x - ax, sy = o.y - ay, sz = o.z - az;
    final u = (sx * px + sy * py + sz * pz) / det;
    if (u < 0 || u > 1) return false;
    final qx = sy * ez - sz * ey, qy = sz * ex - sx * ez, qz = sx * ey - sy * ex;
    final v = (d.x * qx + d.y * qy + d.z * qz) / det;
    return v >= 0 && u + v <= 1 && (fx * qx + fy * qy + fz * qz) / det > .004;
  }

  int get cornerCount => points.length ~/ 3;
  int get triangleCount => faces.length ~/ 3;
  Piece? operator [](String id) => index.containsKey(id) ? pieces[index[id]!] : null;
}
