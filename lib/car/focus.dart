import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Size;

import 'model.dart';
import 'names.dart';
import 'scene.dart';
import 'shape.dart';

/// Pieces that are closed inside another one. They are drawn only when the outer one is turned to glass.
const _homes = {
  'piston': 'block', 'rod': 'block', 'cylinder': 'block', 'crankshaft': 'block', //
  'valve_in': 'head', 'valve_ex': 'head', 'plug': 'head', 'cam_in': 'cover', 'cam_ex': 'cover',
  'phaser_in': 'timing_cover', 'phaser_ex': 'timing_cover', 'timing': 'timing_cover', 'oil_pump': 'timing_cover',
  'throttle_plate': 'throttle', 'converter': 'bell', 'trans_pump': 'bell', 'gears': 'gearbox', 'clutch': 'gearbox', 'diff_gear': 'gearbox',
  'valve_body': 'gearbox', 'solenoid': 'gearbox', 'generator': 'gearbox', 'generator_rotor': 'gearbox', 'motor': 'gearbox', 'motor_rotor': 'gearbox',
  'fuel_level': 'fuel_tank', 'air_filter': 'air_box', 'evaporator': 'hvac', 'heater_core': 'hvac', 'blend_door': 'hvac', 'blower_fan': 'blower',
  'seat_heat': 'seat', 'occupant': 'seat',
};

/// The questions the screens ask about a model: which pieces are meant, from where they are seen best,
/// and what stands in front of them.
class CarFocus {
  CarFocus(this.model) : kinds = [for (final p in model.pieces) kindOf(p.id)];
  final CarModel model;

  /// name of each piece without its number or side
  final List<String> kinds;

  /// for each piece the one it is closed in, or -1
  late final List<int> home = [
    for (final (i, p) in model.pieces.indexed) p.inside ? _homeOf(i) : -1,
  ];

  int _homeOf(int i) {
    final want = _homes[kinds[i]], at = model.pieces[i].centre;
    var best = -1;
    for (final (k, kind) in kinds.indexed) {
      if (kind == want && (best < 0 || (model.pieces[k].centre - at).length < (model.pieces[best].centre - at).length)) best = k;
    }
    return best;
  }

  /// The numbers of the pieces. A piece that this car does not have is replaced by another one of its kind.
  List<int> find(Iterable<String> ids) {
    final out = <int>{for (final id in ids) ?model.index[id]};
    if (out.isEmpty) {
      for (final id in ids) {
        final k = kinds.indexOf(kindOf(id));
        if (k >= 0) out.add(k);
      }
    }
    return out.toList();
  }

  /// How far a piece has moved in the car taken apart by [apart], 0 to 1.
  V _way(int i, double apart) => (model.pieces[i].away ?? V.zero) * apart;

  /// Middle and size of some pieces together.
  (V, double) around(Iterable<int> pieces, {double apart = 0}) {
    var lo = const V(1e9, 1e9, 1e9), hi = const V(-1e9, -1e9, -1e9);
    for (final i in pieces) {
      final p = model.pieces[i], c = p.spot + _way(i, apart), r = p.reach * .75;
      lo = V(math.min(lo.x, c.x - r), math.min(lo.y, c.y - r), math.min(lo.z, c.z - r));
      hi = V(math.max(hi.x, c.x + r), math.max(hi.y, c.y + r), math.max(hi.z, c.z + r));
    }
    return (V.mix(lo, hi, .5), (hi - lo).length / 2);
  }

  /// The edges of the whole car, with the piece they belong to.
  late final List<(int, V)> _edges = [
    for (final (i, p) in model.pieces.indexed)
      for (final (way, _) in p.line)
        for (var k = 0; k < way.length; k += 3) (i, way[k]),
    for (final (i, p) in model.pieces.indexed)
      if (p.id.startsWith('wheel_')) (i, p.centre - V(0, p.centre.y, 0)),
  ];

  /// The corners of the box around each piece that is not a part of the body.
  late final List<(int, V)> _corners = () {
    final n = model.pieces.length, points = model.points, lo = Float64List(3 * n)..fillRange(0, 3 * n, 1e9), hi = Float64List(3 * n)..fillRange(0, 3 * n, -1e9);
    for (final r in model.runs) {
      for (var k = 3 * r.from; k < 3 * r.to; k++) {
        final at = 3 * r.piece + k % 3, v = points[k];
        if (v < lo[at]) lo[at] = v;
        if (v > hi[at]) hi[at] = v;
      }
    }
    return [
      for (final (i, p) in model.pieces.indexed)
        if (p.only == null && p.line.isEmpty)
          for (var k = 0; k < 8; k++) (i, V((k & 1 == 0 ? lo : hi)[3 * i], (k & 2 == 0 ? lo : hi)[3 * i + 1], (k & 4 == 0 ? lo : hi)[3 * i + 2])),
    ];
  }();

  /// The same view, moved and enlarged so that the whole car just fits into [size].
  Pose fit(Pose pose, Size size, {double apart = 0}) {
    final all = [
      for (final (i, e) in _edges) e + _way(i, apart),
      // these reach out of the body only when they have left it; an opened part has no body
      if (_edges.isEmpty)
        for (final (i, c) in _corners) c + _way(i, apart)
      else if (apart > 0)
        for (final (i, c) in _corners) V.mix(model.pieces[i].centre, c, apart) + _way(i, apart),
    ];
    var p = pose;
    for (var turn = 0; turn < 2; turn++) {
      final eye = Eye(p, size);
      var left = 1e9, right = -1e9, top = 1e9, bottom = -1e9;
      for (final e in all) {
        final (x, y, _) = eye.see(e);
        left = math.min(left, x);
        right = math.max(right, x);
        top = math.min(top, y);
        bottom = math.max(bottom, y);
      }
      final by = math.min(size.width * .93 / (right - left), size.height * .88 / (bottom - top));
      final aside = eye.right * (((left + right) - size.width) / 2 / eye.zoom), lift = eye.up * (((top + bottom) - size.height) / 2 / eye.zoom);
      p = p.copy(scale: p.scale * by, target: p.target + aside - lift);
    }
    return p;
  }

  /// A few places on the pieces, to see if something is in front of them.
  List<V> _spots(List<int> pieces, {double apart = 0}) {
    final each = math.max(1, 10 ~/ pieces.length), out = <V>[];
    for (final i in pieces.take(10)) {
      final runs = model.runs.where((r) => r.piece == i).toList(), from = runs.first.from, count = runs.last.to - from, way = _way(i, apart);
      out.add(model.pieces[i].spot + way);
      if (model.pieces[i].heart != null) continue;
      for (var k = 1; k < each; k++) {
        final c = 3 * (from + count * k ~/ each);
        out.add(V(model.points[c], model.points[c + 1], model.points[c + 2]) + way);
      }
    }
    return out;
  }

  /// What hides [hot] when it is seen along [near], the way to the eye.
  Set<int> before(List<int> hot, V near, {bool Function(int)? has, double apart = 0}) {
    final out = <int>{};
    for (final s in _spots(hot, apart: apart)) {
      out.addAll(model.crossed(s, near, (i) => !hot.contains(i) && !out.contains(i) && (has == null || has(i)), apart: apart));
    }
    // whatever a hot piece is closed in
    for (final i in hot) {
      if (home[i] >= 0) out.add(home[i]);
    }
    return out..removeAll(hot);
  }

  /// The best view of [hot]: near enough to know the piece, with some of its neighbours, and with little in front of it.
  /// [room] is the smallest height of the view in metres.
  Pose pose(List<int> hot, Size size, {bool Function(int)? has, double room = .62, double apart = 0}) {
    if (hot.isEmpty) return const Pose();
    final (centre, _) = around(hot);
    final (middle, radius) = around(hot, apart: apart);
    final unit = math.min(size.width / 5.0, size.height / 2.5);
    final scale = math.min(size.height / math.max(room, radius * 3.0), size.width / math.max(room, radius * 2.7)) / unit;
    final spots = _spots(hot.take(4).toList());
    var best = const Pose(), least = double.infinity;
    // a part is cut open on one side, so it is not seen from behind
    final open = _edges.isEmpty;
    for (final pitch in open ? const [.30, .62] : const [.34, .62, 1.0, -.30]) {
      for (var k = open ? -2 : 0; k < (open ? 3 : 12); k++) {
        final yaw = -.62 + k * math.pi / 6;
        final p = Pose(yaw: yaw, pitch: pitch, scale: math.max(1, scale), target: middle), near = Eye(p, size).near;
        var cost = 0.0;
        for (final s in spots) {
          for (final i in model.crossed(s, near, (i) => !hot.contains(i) && (has == null || has(i)) && !_closes(hot, i))) {
            cost += model.pieces[i].radius > .12 ? 1.0 : .5;
          }
        }
        cost = cost / spots.length + (pitch < 0 ? .9 : (pitch - .34) * .7) + .16 * math.min(k.abs(), 12 - k);
        // from the middle of the car outwards
        final out = V(centre.x / 2.2, 0, centre.z / .8);
        cost -= .35 * (out.dot(near));
        if (cost < least) {
          least = cost;
          best = p;
        }
      }
    }
    return best;
  }

  bool _closes(List<int> hot, int i) => hot.any((h) => home[h] == i);
}
