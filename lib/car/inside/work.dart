import 'dart:math' as math;
import 'dart:typed_data';

import '../kit.dart' show degrees;
import '../model.dart';
import '../shape.dart';

export '../model.dart' show Motion, Push, Sway, Slide, Spin, Stroke, Stuff;
export '../shape.dart' show V, around, evenly, smoothLine;

// short names for what things are made of
const steel = Stuff.steel, alloy = Stuff.alloy, iron = Stuff.iron, dark = Stuff.dark, rubber = Stuff.rubber, copper = Stuff.copper, gold = Stuff.gold;
const red = Stuff.red, blue = Stuff.blue, green = Stuff.green, amber = Stuff.amber, orange = Stuff.orange, glass = Stuff.glass;
const white = Stuff.white, paper = Stuff.paper, board = Stuff.board, grey = Stuff.grey, lamp = Stuff.lamp, seat = Stuff.seat;

/// What an inner piece has to do with trouble: a cut circuit is a matter of wires and coils, a leak one of seals.
enum Role { body, wire, plug, pins, coil, sense, chip, magnet, contact, heater, move, spring, gear, bearing, seal, passage, filter, friction }

/// An inner piece in words: what it is called, what it does and what goes wrong with it.
class Bit {
  const Bit(this.id, this.name, this.job, this.trouble, this.role);
  final String id, name, job, trouble;
  final Role role;
}

/// A part of the car that can be opened.
class Inside {
  const Inside(this.id, this.name, this.build, {required this.works, required this.checks});
  final String id, name;

  /// puts it together
  final void Function(Work k) build;

  /// how it works, in a few sentences
  final String works;

  /// how it is checked, with the usual figures
  final List<String> checks;
}

/// The bench on which one part is put together from its inner pieces, in millimetres. Afterwards it is brought to the
/// size that all parts have in the view.
class Work {
  /// Round shapes stand on [at] along [axis], and their outlines are pairs of (distance from [at], radius).
  V at = V.zero, axis = V.up;

  /// how much is taken off the edges of round shapes
  double soft = .4;

  /// how long an edge may be before it is cut, see [Piece.grain]; parts with many teeth get along with longer ones
  double grain = .12;

  /// ways that something flows along while the part works: fuel, air, exhaust, water, oil, gas, vapour, current
  final ways = <String, List<List<V>>>{};
  final _made = <Made>[];

  /// The eye is there in the first view, so this side is cut open.
  static const eye = V(.55, .30, .78);

  /// To the right of the first view, and level towards the eye. What moves in the plane across [near] is seen best.
  static const side = V(.8173, 0, -.5762), near = V(.5762, 0, .8173);

  /// The light comes from there: a face that was cut leans to it, so it stands out.
  static const _light = V(-.18, .70, .42);

  /// A new inner piece. With [cut] so many degrees of its round shapes are missing on the side of the eye; they are a
  /// lid that can be put back. A piece without round shapes needs any [cut] to have something taken away. When the part is taken apart it goes with the piece [on].
  Made call(String id, String name, String job, String trouble, Role role, {double cut = 0, Motion? motion, V? away, String? on}) {
    final m = Made._(this, Bit(id, name, job, trouble, role), Piece(id, motion: motion, away: away, grain: grain), cut == 0 ? null : Piece('${id}_lid', only: Extra.lid, motion: motion, grain: grain), degrees(cut), on);
    _made.add(m);
    return m;
  }

  Made operator [](String id) => _made.firstWhere((m) => m.bit.id == id);

  /// One more body of the piece [id], with its own [motion]: the second of two flaps, the next piston.
  Made more(String id, Motion motion) {
    final first = this[id], m = Made._(this, first.bit, Piece('$id ${_made.length}', motion: motion, grain: grain), null, 0, id);
    _made.add(m);
    return m;
  }

  bool has(String id) => _made.any((m) => m.bit.id == id);

  void way(String name, List<V> keys) => (ways[name] ??= []).add(keys);

  /// Lines pieces up one after the other when the part is taken apart, [gap] between them. The one called [stays] does
  /// not move.
  void line(List<String> ids, {V? along, double gap = 4, String? stays}) {
    final way = (along ?? axis).unit, shifts = <String, double>{};
    double? end;
    for (final id in ids) {
      var lo = 1e9, hi = -1e9;
      final m = this[id];
      for (final mesh in [...m.piece.skins.values, ...?m.lid?.skins.values]) {
        for (var i = 0; i < mesh.count; i++) {
          final d = mesh.point(i).dot(way);
          lo = math.min(lo, d);
          hi = math.max(hi, d);
        }
      }
      final by = shifts[id] = end == null ? 0 : end + gap - lo;
      end = hi + by;
    }
    final still = shifts[stays] ?? shifts.values.reduce((a, b) => a + b) / shifts.length;
    for (final MapEntry(key: id, value: by) in shifts.entries) {
      this[id].piece.away = (this[id].piece.away ?? V.zero) + way * (by - still);
    }
  }

  /// Moves every piece that has no other place yet away from the middle when the part is taken apart: [by] times as far in
  /// each of the three directions.
  void burst(V by) {
    final spots = {for (final m in _made) if (m.piece.away == null && m.on == null) m: m._middle}, all = spots.values.toList();
    var c = V.zero;
    for (final p in all) {
      c = c + p * (1 / all.length);
    }
    for (final MapEntry(key: m, value: p) in spots.entries) {
      final d = p - c;
      m.piece.away = V(d.x * by.x, d.y * by.y, d.z * by.z);
    }
  }

  /// Everything as one model, [wide] by [high] by [deep] metres at most, with its middle in the middle of the view.
  (CarModel, List<Bit>, List<int>) done({double wide = 3.0, double high = 1.5, double deep = 1.9}) {
    var lo = const V(1e9, 1e9, 1e9), hi = const V(-1e9, -1e9, -1e9);
    final pieces = <Piece>[], owner = <int>[], bits = <Bit>[], first = <Made>[], more = <Made>[];
    // one piece for each name in the order of the names, and after them what else belongs to these
    for (final m in _made) {
      if (bits.contains(m.bit)) {
        more.add(m);
      } else {
        bits.add(m.bit);
        first.add(m);
      }
    }
    for (final m in [...first, ...more]) {
      m.piece.away ??= m.on == null ? V.zero : this[m.on!].piece.away ?? V.zero;
      pieces.add(m.piece);
      owner.add(bits.indexOf(m.bit));
    }
    for (final m in _made) {
      if (m.lid case final lid?) {
        lid.away = m.piece.away! + eye * 14;
        pieces.add(lid);
        owner.add(bits.indexOf(m.bit));
      }
    }
    for (final p in pieces) {
      for (final mesh in p.skins.values) {
        for (var i = 0; i < mesh.count; i++) {
          final v = mesh.point(i);
          lo = V(math.min(lo.x, v.x), math.min(lo.y, v.y), math.min(lo.z, v.z));
          hi = V(math.max(hi.x, v.x), math.max(hi.y, v.y), math.max(hi.z, v.z));
        }
      }
    }
    final size = hi - lo, by = math.min(wide / size.x, math.min(high / size.y, deep / size.z)), to = const V(0, .8, 0) - V.mix(lo, hi, .5) * by;
    for (final p in pieces) {
      p.place(by, to);
    }
    _aim(pieces);
    final ways = {for (final MapEntry(key: name, value: all) in this.ways.entries) name: [for (final way in all) [for (final p in way) p * by + to]]};
    return (CarModel(pieces, ways: ways)..ready(), bits, owner);
  }
}

/// Gives every piece a place on it that is seen when the part lies open, for its number to point at: the middle of a ring is
/// a hole, and the middle of a pipe is hidden. The part is drawn very small for that, and each dot remembers its piece.
void _aim(List<Piece> pieces) {
  const wide = 220;
  final right = Work.side, ahead = Work.eye.unit, up = ahead.cross(right);
  var x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9;
  final flat = <(int, double, Mesh, Float64List)>[];
  for (final glass in [false, true]) {
    for (final (i, p) in pieces.indexed) {
      if (p.only != null) continue;
      for (final MapEntry(key: (stuff, lift), value: mesh) in p.skins.entries) {
        if ((stuff == Stuff.glass) != glass) continue;
        final seen = Float64List(mesh.count * 3);
        for (var n = 0; n < mesh.count; n++) {
          final v = p.motion?.moved(mesh.point(n), Motion.rest) ?? mesh.point(n), x = seen[3 * n] = v.dot(right), y = seen[3 * n + 1] = v.dot(up);
          seen[3 * n + 2] = v.dot(ahead);
          x0 = math.min(x0, x);
          x1 = math.max(x1, x);
          y0 = math.min(y0, y);
          y1 = math.max(y1, y);
        }
        flat.add((i, glass ? -9 : lift, mesh, seen)); // what stands behind glass is seen
      }
    }
  }
  final size = math.max((x1 - x0) / wide, (y1 - y0) / 150) + 1e-9, w = ((x1 - x0) / size).ceil() + 1, h = ((y1 - y0) / size).ceil() + 1;
  final front = Float64List(w * h)..fillRange(0, w * h, -1e9), deep = Float64List(w * h), who = Int32List(w * h)..fillRange(0, w * h, -1);
  for (final (i, lift, mesh, seen) in flat) {
    final c = mesh.corners;
    for (var t = 0; t < c.length; t += 3) {
      final a = c[t] * 3, b = c[t + 1] * 3, d = c[t + 2] * 3;
      final ax = (seen[a] - x0) / size, ay = (seen[a + 1] - y0) / size, bx = (seen[b] - x0) / size, by = (seen[b + 1] - y0) / size, dx = (seen[d] - x0) / size, dy = (seen[d + 1] - y0) / size;
      final area = (bx - ax) * (dy - ay) - (by - ay) * (dx - ax);
      if (area.abs() < 1e-9) continue;
      final low = math.min(ay, math.min(by, dy)).ceil(), high = math.max(ay, math.max(by, dy)).floor(), from = math.min(ax, math.min(bx, dx)).ceil(), to = math.max(ax, math.max(bx, dx)).floor();
      for (var y = low; y <= high; y++) {
        for (var x = from; x <= to; x++) {
          final v = ((x - ax) * (dy - ay) - (y - ay) * (dx - ax)) / area, s = ((bx - ax) * (y - ay) - (by - ay) * (x - ax)) / area;
          if (v < 0 || s < 0 || v + s > 1) continue;
          final z = seen[a + 2] + (seen[b + 2] - seen[a + 2]) * v + (seen[d + 2] - seen[a + 2]) * s, at = y * w + x;
          if (z + lift <= front[at]) continue;
          front[at] = z + lift;
          deep[at] = z;
          who[at] = i;
        }
      }
    }
  }
  final dots = [for (final _ in pieces) <int>[]];
  for (var at = 0; at < who.length; at++) {
    if (who[at] >= 0) dots[who[at]].add(at);
  }
  for (final (i, own) in dots.indexed) {
    if (own.isEmpty) continue;
    final mx = own.fold(0, (sum, at) => sum + at % w) / own.length, my = own.fold(0, (sum, at) => sum + at ~/ w) / own.length;
    var best = own.first, most = -1e9;
    for (final at in own) {
      final x = at % w, y = at ~/ w;
      var room = 0; // not on an edge of it
      for (var v = math.max(0, y - 2); v <= math.min(h - 1, y + 2); v++) {
        for (var u = math.max(0, x - 2); u <= math.min(w - 1, x + 2); u++) {
          if (who[v * w + u] == i) room++;
        }
      }
      final worth = room - math.sqrt((x - mx) * (x - mx) + (y - my) * (y - my)) * .15;
      if (worth <= most) continue;
      most = worth;
      best = at;
    }
    final p = pieces[i], mark = right * (x0 + (best % w) * size) + up * (y0 + (best ~/ w) * size) + ahead * deep[best];
    p.mark = p.motion?.back(mark, Motion.rest) ?? mark;
  }
}

/// An inner piece while it is made. Its shapes are added one after the other.
class Made {
  Made._(this.work, this.bit, this.piece, this.lid, this.cut, this.on);
  final Work work;
  final Bit bit;
  final Piece piece;
  final String? on;

  /// what is missing in front, when the piece is cut open by [cut]
  final Piece? lid;
  final double cut;

  V get _middle {
    var lo = const V(1e9, 1e9, 1e9), hi = const V(-1e9, -1e9, -1e9);
    for (final mesh in piece.skins.values) {
      for (var i = 0; i < mesh.count; i++) {
        final v = mesh.point(i);
        lo = V(math.min(lo.x, v.x), math.min(lo.y, v.y), math.min(lo.z, v.z));
        hi = V(math.max(hi.x, v.x), math.max(hi.y, v.y), math.max(hi.z, v.z));
      }
    }
    return V.mix(lo, hi, .5);
  }

  /// The angles around [axis] where the opening begins and ends.
  (double, double) gap(V axis) {
    final (_, u, w) = around(axis);
    final middle = math.atan2(Work.eye.dot(w), Work.eye.dot(u));
    return (middle - cut / 2, middle + cut / 2);
  }

  /// Turns an outline around the line of the work. An outline that does not begin at the line is closed to a ring.
  void turn(Stuff stuff, List<(double, double)> outline, {V? at, V? axis, int sides = 36, double? soft, double lift = 0, bool whole = false}) {
    final root = at ?? work.at, way = axis ?? work.axis, line = _soft(outline, soft ?? work.soft), loop = line.first.$2 > 1e-6 ? [...line, line.first] : line;
    if (lid == null || whole) return piece.of(stuff, lift).turned(root, way, loop, sides: sides, sharp: .6);
    final (from, to) = gap(way);
    final n = math.max(3, (sides * cut / (2 * math.pi)).round());
    piece.of(stuff, lift).turned(root, way, loop, sides: math.max(4, sides - n), from: to, to: from + 2 * math.pi, sharp: .6);
    lid!.of(stuff, lift).turned(root, way, loop, sides: n, from: from, to: to, sharp: .6);
    for (final (p, a, b) in [(piece, to, from), (lid!, from, to)]) {
      p.of(stuff, lift)
        ..slice(root, way, line, a, light: Work._light)
        ..slice(root, way, line, b, ahead: true, light: Work._light);
    }
  }

  /// A ring or a pipe between two heights and two radii.
  void ring(Stuff stuff, double low, double high, double inner, double outer, {V? at, V? axis, int sides = 36, double? soft, double lift = 0, bool whole = false}) =>
      turn(stuff, [(low, inner), (low, outer), (high, outer), (high, inner)], at: at, axis: axis, sides: sides, soft: soft, lift: lift, whole: whole);

  /// A disc or a rod that stands on the line of the work.
  void disc(Stuff stuff, double low, double high, double r, {double? top, V? at, V? axis, int sides = 36, double? soft, double lift = 0, bool whole = false}) =>
      turn(stuff, [(low, 0), (low, r), (high, top ?? r), (high, 0)], at: at, axis: axis, sides: sides, soft: soft, lift: lift, whole: whole);

  /// The head of a bolt or a nut; [r] reaches to its corners.
  void nut(Stuff stuff, double low, double high, double r, {double hole = 0, int corners = 6, V? at, V? axis, double lift = 0}) {
    final root = at ?? work.at, way = axis ?? work.axis;
    if (lid == null) return piece.of(stuff, lift).nut(root, way, low, high, r, hole: hole, corners: corners);
    final (from, to) = gap(way);
    final line = [(low, hole), (low, r * .93), (high, r * .93), (high, hole)];
    piece.of(stuff, lift)
      ..nut(root, way, low, high, r, hole: hole, corners: corners, from: to, to: from + 2 * math.pi)
      ..slice(root, way, line, to, light: Work._light)
      ..slice(root, way, line, from, ahead: true, light: Work._light);
    lid!.of(stuff, lift).nut(root, way, low, high, r, hole: hole, corners: corners, from: from, to: to);
  }

  /// A rubber ring: [radius] to the middle of its round section of [r].
  void seal(double high, double radius, double r, {Stuff stuff = rubber, V? at, V? axis, int sides = 36, bool whole = false}) => turn(
        stuff,
        [for (var i = 0; i < 9; i++) (high - r * math.cos(2 * math.pi * i / 9), radius + r * math.sin(2 * math.pi * i / 9))],
        at: at, axis: axis, sides: sides, soft: 0, whole: whole,
      );

  /// A wire wound in [layers] around the line, [turns] beside each other. Where it is cut, the wires can be counted.
  void winding(double low, double high, double inner, double outer, {int turns = 14, int layers = 4, Stuff stuff = copper, Stuff between = dark, V? at, V? axis, int sides = 36}) {
    final root = at ?? work.at, way = axis ?? work.axis, step = (high - low) / turns, deep = math.min(step * .30, (outer - inner) * .3);
    final line = <(double, double)>[(low, inner), for (var i = 0; i < turns; i++) ...[(low + step * (i + .08), outer - deep), (low + step * (i + .5), outer), (low + step * (i + .92), outer - deep)], (high, inner)];
    final loop = [...line, line.first];
    if (lid == null) return piece.of(stuff).turned(root, way, loop, sides: sides, sharp: .1);
    final (from, to) = gap(way);
    final n = math.max(3, (sides * cut / (2 * math.pi)).round());
    piece.of(stuff).turned(root, way, loop, sides: math.max(4, sides - n), from: to, to: from + 2 * math.pi, sharp: .1);
    lid!.of(stuff).turned(root, way, loop, sides: n, from: from, to: to, sharp: .1);
    // the wires in the cut: small discs on a dark ground
    final (a, u, w) = around(way);
    final flat = [(low, inner), (low, outer - deep), (high, outer - deep), (high, inner)], thick = (outer - inner - deep) / layers, r = math.min(step, thick) * .42;
    for (final (angle, ahead) in [(to, false), (from, true)]) {
      piece.of(between).slice(root, way, flat, angle, ahead: ahead);
      final out = u * math.cos(angle) + w * math.sin(angle), face = a.cross(out) * (ahead ? 1 : -1), lit = (face + Work._light).unit, m = piece.of(stuff, r * .4);
      for (var i = 0; i < turns; i++) {
        for (var k = 0; k < layers; k++) {
          final c = root + a * (low + step * (i + (k.isEven ? .5 : .5 + (i < turns - 1 ? .35 : 0)))) + out * (inner + thick * (k + .5)) + face * (r * .05), first = m.count;
          for (var s = 0; s < 6; s++) {
            m.vertex(c + a * (r * math.cos(s * math.pi / 3)) + out * (r * math.sin(s * math.pi / 3)), lit);
          }
          for (var s = 1; s < 5; s++) {
            m.face(first, first + s, first + s + 1, face);
          }
        }
      }
    }
  }

  /// A part of a ring, between two angles in degrees. It is not cut open with the piece.
  void arc(Stuff stuff, double low, double high, double inner, double outer, double from, double to, {V? at, V? axis, double? soft, double lift = 0, int? sides}) {
    final root = at ?? work.at, way = axis ?? work.axis, line = _soft([(low, inner), (low, outer), (high, outer), (high, inner)], soft ?? work.soft), a = degrees(from), b = degrees(to);
    piece.of(stuff, lift)
      ..turned(root, way, [...line, line.first], sides: sides ?? math.max(3, ((to - from) / 10).round()), from: a, to: b, sharp: .6)
      ..slice(root, way, line, a, light: Work._light)
      ..slice(root, way, line, b, ahead: true, light: Work._light);
  }

  /// A block. With [gone] it belongs to what was taken away in front, to look inside.
  void box(Stuff stuff, V centre, V size, {double? cut, (V, V, V) axes = (V.front, V.up, V.right), double lift = 0, bool gone = false}) =>
      (gone ? lid! : piece).of(stuff, lift).box(centre, size, axes: axes, cut: cut == 0 ? 0 : math.max(.0021, cut ?? math.min(size.x, math.min(size.y, size.z)) * .12));

  /// A box with walls of [wall]. Its sides that look along one of [gone] are taken away.
  void crate(Stuff stuff, V centre, V size, double wall, {List<V> gone = const [V.up], (V, V, V) axes = (V.front, V.up, V.right)}) {
    final (x, y, z) = axes;
    for (final (n, s) in const [(V.front, 1.0), (V.front, -1.0), (V.up, 1.0), (V.up, -1.0), (V.right, 1.0), (V.right, -1.0)]) {
      final flat = V(n.x > 0 ? wall : size.x, n.y > 0 ? wall : size.y - (n.y > 0 ? 0 : wall * 1.98), n.z > 0 ? wall : size.z), at = V(n.x * s * (size.x - wall) / 2, n.y * s * (size.y - wall) / 2, n.z * s * (size.z - wall) / 2);
      box(stuff, centre + x * at.x + y * at.y + z * at.z, flat, axes: axes, cut: wall * .22, gone: gone.any((g) => g.dot(n * s) > .9));
    }
  }

  void rod(Stuff stuff, V a, V b, double r, {double? r2, int sides = 14, double? cut, double lift = 0}) => piece.of(stuff, lift).cylinder(a, b, r, r2: r2, cut: cut, sides: sides);
  void ball(Stuff stuff, V at, double r, {double flat = 1, V axis = V.up, int sides = 14, double lift = 0}) => piece.of(stuff, lift).ball(at, r, flat: flat, axis: axis, sides: sides);
  void pipe(Stuff stuff, List<V> way, double r, {int sides = 9, int? steps, bool smooth = true, double Function(double t)? radius, double lift = 0}) =>
      piece.of(stuff, lift).pipe(way, r, sides: sides, steps: steps, smooth: smooth, radius: radius);
  void plate(Stuff stuff, List<V> outline, V thick, {bool soft = false, double lift = 0}) => piece.of(stuff, lift).plate(outline, thick, soft: soft);
  void leaf(Stuff stuff, List<List<V>> rows, double thick, {double lift = 0}) => piece.of(stuff, lift).leaf(rows, thick);
  void tile(Stuff stuff, V at, V x, V y, {double lift = .3}) => piece.of(stuff, lift).tile(at, x, y);
  void folds(Stuff stuff, V a, V b, V across, V deep, int count) => piece.of(stuff).folds(a, b, across, deep, count);

  /// [count] blades around [axis] from [inner] to [outer], between the heights [low] and [high]. [sweep] bends them on the way
  /// out and [twist] between their two edges, in degrees. Those in the opening of the piece go with its lid.
  void blades(Stuff stuff, V at, V axis, double inner, double outer, double low, double high, int count, {double sweep = 0, double twist = 0, double thick = 1, double Function(double out)? top, double Function(double out)? foot, double turn = 0, int steps = 4}) {
    final (a, u, w) = around(axis);
    final (from, to) = lid == null ? (0.0, 0.0) : gap(axis);
    for (var i = 0; i < count; i++) {
      final start = 2 * math.pi * i / count + degrees(turn), out = (start + degrees(sweep) / 2 - from) % (2 * math.pi) < to - from;
      (out ? lid! : piece).of(stuff).leaf([
        for (var s = 0; s <= steps; s++)
          [
            for (var h = 0; h <= 2; h++)
              () {
                final t = s / steps, angle = start + degrees(sweep) * t + degrees(twist) * (h / 2 - .5), r = inner + (outer - inner) * t, y0 = foot?.call(t) ?? low, y1 = top?.call(t) ?? high;
                return at + a * (y0 + (y1 - y0) * h / 2) + (u * math.cos(angle) + w * math.sin(angle)) * r;
              }(),
          ],
      ], thick);
    }
  }

  /// A flat ring whose edges may change with the angle. It is cut open with the piece unless it is [whole].
  void shape(Stuff stuff, double low, double high, double Function(double angle) outer, double Function(double angle) inner, {V? at, V? axis, int sides = 72, bool whole = false, double lift = 0, double? from, double? to}) {
    final root = at ?? work.at, way = axis ?? work.axis;
    if (from != null) return piece.of(stuff, lift).ring(root, way, low, high, outer, inner, sides: sides, from: degrees(from), to: degrees(to!));
    if (lid == null || whole) return piece.of(stuff, lift).ring(root, way, low, high, outer, inner, sides: sides);
    final (a, b) = gap(way);
    final n = (sides * cut / (2 * math.pi)).round();
    piece.of(stuff, lift).ring(root, way, low, high, outer, inner, sides: sides - n, from: b, to: a + 2 * math.pi);
    lid!.of(stuff, lift).ring(root, way, low, high, outer, inner, sides: n, from: a, to: b);
  }

  /// A wheel with [teeth] and a hole of [hole]. With [inside] the teeth look to the middle, and [hole] is the outer edge.
  void cog(Stuff stuff, double low, double high, double r, int teeth, {double hole = 0, double? deep, bool inside = false, V? at, V? axis, double turn = 0, bool whole = false, double lift = 0}) {
    final d = deep ?? 2 * math.pi * r / teeth * .55;
    double tooth(double t) => r - d + d * ((math.cos((t - turn) * teeth) * 2.2).clamp(-1.0, 1.0) + 1) / 2;
    shape(stuff, low, high, inside ? (_) => hole : tooth, inside ? (t) => tooth(t) + d : (_) => hole, at: at, axis: axis, sides: teeth * (teeth > 26 ? 4 : 6), whole: whole, lift: lift);
  }

  /// A screw thread or a worm on a rod from [a] to [b].
  void thread(Stuff stuff, V a, V b, double r, double step) {
    final l = (b - a).length;
    piece.of(stuff)
      ..cylinder(a, b, r - step * .28, sides: 14, cut: 0)
      ..spring(a, b, r - step * .22, step * .24, turns: l / step, sides: 5);
  }

  /// Small square channels through a round block, as they look at its end and where it is cut open.
  void channels(Stuff hole, double low, double high, double r, double pitch, {V? at, V? axis, bool Function(int i, int j)? shut, Stuff? plug, bool both = true}) {
    final root = at ?? work.at, way = axis ?? work.axis;
    final (a, u, w) = around(way);
    final n = (r / pitch).floor();
    final (from, to) = lid == null ? (9.0, 9.0) : gap(way);
    bool open(double x, double y) {
      if (lid == null) return true;
      final angle = (math.atan2(y, x) - from) % (2 * math.pi);
      return angle > to - from;
    }

    for (var i = -n; i <= n; i++) {
      for (var j = -n; j <= n; j++) {
        final x = i * pitch, y = j * pitch;
        if (math.sqrt(x * x + y * y) > r - pitch * .55) continue;
        final closed = shut?.call(i, j) ?? false;
        for (final (h, s) in [(high, 1.0), if (both) (low, -1.0)]) {
          final fill = closed == (s > 0);
          if (shut != null && fill && plug == null) continue;
          (open(x, y) ? piece : lid!).of(shut != null && fill ? plug! : hole, pitch * .3).tile(root + a * (h + s * pitch * .02) + u * x + w * y, u * (pitch * .36 * s), w * (pitch * .36));
        }
      }
    }
    if (lid == null) return;
    for (final (angle, ahead) in [(to, false), (from, true)]) {
      final out = u * math.cos(angle) + w * math.sin(angle), face = a.cross(out) * (ahead ? 1.0 : -1.0);
      for (var i = 0; (i + .5) * pitch < r - pitch * .3; i++) {
        final closed = shut?.call(i, 0) ?? false, x = (i + .5) * pitch, lo = low + (shut != null && !closed ? pitch * 1.6 : 0), hi = high - (shut != null && closed ? pitch * 1.6 : 0);
        final along = a * ((hi - lo) / 2), side = out * (pitch * .34);
        piece.of(hole, pitch * 1.4).tile(root + a * ((hi + lo) / 2) + out * x + face * (pitch * .04), ahead ? out * (pitch * .34) : along, ahead ? along * -1 : side);
        if (shut != null && plug != null) {
          final h = closed ? high - pitch * .8 : low + pitch * .8, up = a * (pitch * .8);
          piece.of(plug, pitch * 1.4).tile(root + a * h + out * x + face * (pitch * .04), ahead ? side : up, ahead ? up * -1 : side);
        }
      }
    }
  }

  /// Round holes in a tube, as dark spots on it at some [heights]. Those in the opening go with the lid.
  void holes(Iterable<double> heights, double r, double size, int count, {V? at, V? axis, Stuff stuff = dark, double turn = 0}) {
    final root = at ?? work.at, way = axis ?? work.axis;
    final (a, u, w) = around(way);
    final (from, to) = lid == null ? (9.0, 9.0) : gap(way);
    for (final (row, h) in heights.indexed) {
      for (var i = 0; i < count; i++) {
        final angle = 2 * math.pi * (i + (row.isEven ? 0 : .5)) / count + degrees(turn), out = u * math.cos(angle) + w * math.sin(angle), edge = size / r, past = (angle - from) % (2 * math.pi);
        if (lid != null && (past < edge || past > 2 * math.pi - edge || (past - (to - from)).abs() < edge)) continue; // on the edge of the opening
        (lid != null && past < to - from ? lid! : piece).of(stuff, size * .3).cylinder(root + a * h + out * (r - size * .2), root + a * h + out * (r + size * .06), size, sides: 10, cut: 0);
      }
    }
  }

  void gear(Stuff stuff, V centre, V axis, double r, double wide, int teeth, {double deep = .12}) => piece.of(stuff).gear(centre, axis, r, wide, teeth, deep: deep);
  void spring(Stuff stuff, V a, V b, double radius, double r, {double turns = 6}) => piece.of(stuff).spring(a, b, radius, r, turns: turns, sides: 6);

  /// takes the edges off an outline
  static List<(double, double)> _soft(List<(double, double)> line, double c) {
    if (c == 0) return line;
    final out = <(double, double)>[], ring = line.first.$2 > 1e-6;
    for (var i = 0; i < line.length; i++) {
      final p = line[i];
      if (p.$2 < 1e-6 || !ring && (i == 0 || i == line.length - 1)) {
        out.add(p);
        continue;
      }
      final a = line[(i + line.length - 1) % line.length], b = line[(i + 1) % line.length];
      (double, double, double) to((double, double) q) {
        final x = q.$1 - p.$1, y = q.$2 - p.$2, l = math.sqrt(x * x + y * y);
        return l < 1e-9 ? (0, 0, 0) : (x / l, y / l, l);
      }

      final (ax, ay, al) = to(a);
      final (bx, by, bl) = to(b);
      if (ax * bx + ay * by < -.94 || al == 0 || bl == 0) {
        out.add(p); // nearly straight
        continue;
      }
      final d = math.min(c, al * .4), e = math.min(c, bl * .4);
      out
        ..add((p.$1 + ax * d, p.$2 + ay * d))
        ..add((p.$1 + bx * e, p.$2 + by * e));
    }
    return out;
  }
}
