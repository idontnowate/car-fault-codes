import 'dart:math' as math;

import 'model.dart';
import 'shape.dart';

/// Places of the wheels: half the distance between left and right, and where the axles are.
const axleFront = 1.35, axleRear = -1.35, wheelHeight = .32, track = .775;

/// The right half of the body, as a line at the height of the shoulders from the middle of the front to the
/// middle of the back. Everything else hangs on it.
final _shoulders = smoothLine(const [
  V(2.19, .705, 0), V(2.18, .706, .22), V(2.135, .715, .46), V(2.03, .745, .66), V(1.85, .795, .79), V(1.55, .868, .852), V(1.0, .945, .880), //
  V(.4, .962, .888), V(-.3, .975, .890), V(-.9, .990, .886), V(-1.4, 1.005, .870), V(-1.85, 1.010, .826), V(-2.10, 1.005, .750), V(-2.24, .995, .60), V(-2.31, .985, .34), V(-2.33, .98, 0), //
], 400);

/// Height of the bonnet and the boot in the middle of the car.
const _crest = [(-2.33, .985), (-2.25, 1.045), (-2.1, 1.075), (-1.7, 1.085), (-1.4, 1.075), (.8, 1.03), (1.0, 1.022), (1.35, .982), (1.7, .915), (2.0, .825), (2.13, .765), (2.19, .706)];

/// Lower and upper edge of the windows, from the middle of the windscreen around the side to the middle of the rear window.
const _sill = [
  V(1.02, 1.022, 0), V(.99, 1.022, .36), V(.88, 1.012, .62), V(.74, .995, .742), V(.30, .992, .765), V(-.13, 1.0, .768), V(-.72, 1.012, .757), V(-1.17, 1.03, .722), V(-1.44, 1.045, .645), V(-1.58, 1.062, .42), V(-1.63, 1.07, 0), //
];
const _eaves = [
  V(.17, 1.402, 0), V(.15, 1.397, .30), V(.08, 1.383, .47), V(.0, 1.368, .556), V(-.10, 1.384, .574), V(-.24, 1.392, .580), V(-.56, 1.385, .575), V(-.85, 1.358, .555), V(-1.0, 1.335, .500), V(-1.05, 1.362, .33), V(-1.07, 1.382, 0), //
];
const _ridge = [(-1.07, 1.382), (-.85, 1.418), (-.55, 1.444), (-.25, 1.452), (0.0, 1.434), (.17, 1.402)];

double _step(double v) {
  final t = v.clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

V _key(List<V> keys, double q) {
  final i = q.floor().clamp(0, keys.length - 2), t = q - i, t2 = t * t, t3 = t2 * t;
  final b = keys[i], c = keys[i + 1];
  // the middle of the car is a mirror
  final a = i == 0 ? keys[1].other : keys[i - 1], d = i + 2 < keys.length ? keys[i + 2] : keys[i].other;
  return (b * 2 + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * t2 + (b * 3 - a - c * 3 + d) * t3) * .5;
}

V _shoulder(double t) {
  if (t < 0) return _shoulder(-t).other;
  if (t > 1) return _shoulder(2 - t).other;
  final f = t.clamp(0.0, 1.0) * (_shoulders.length - 1), i = math.min(f.floor(), _shoulders.length - 2);
  return V.mix(_shoulders[i], _shoulders[i + 1], f - i);
}

/// Where the shoulder line is at [x].
double _at(double x) {
  var lo = 0.0, hi = 1.0;
  for (var i = 0; i < 24; i++) {
    final mid = (lo + hi) / 2;
    _shoulder(mid).x > x ? lo = mid : hi = mid;
  }
  return lo;
}

V _outward(double t) {
  final d = _shoulder(t + .004) - _shoulder(t - .004);
  return V(d.z, 0, -d.x).unit;
}

/// The side of the body at the height [y].
V _side(double t, double y, [double lift = 0]) {
  final s = _shoulder(t), w = ((s.y - y) / (s.y - .22)).clamp(-.1, 1.1);
  final front = _step((s.x - 1.72) / .38), rear = _step((-1.72 - s.x) / .42);
  final bulge = front * soften(const [(0, 0), (.1, .032), (.3, .066), (.55, .088), (.8, .076), (1, .02)], w) +
      rear * soften(const [(0, 0), (.08, .012), (.3, .040), (.55, .078), (.8, .072), (1, .01)], w) +
      (1 - front - rear) * soften(const [(0, 0), (.07, .010), (.28, .024), (.52, .018), (.8, -.004), (1, -.05)], w);
  double flare(double at) => .024 * math.exp(-math.pow((s.x - at) / .40, 2)) * (1 - (w - .4).abs() * 1.5).clamp(0, 1);
  return V(s.x, y, s.z) + _outward(t) * (bulge + flare(axleFront) + flare(axleRear) + lift);
}

/// The bonnet or the boot: [s] runs from the shoulder to the middle, or to the windows.
V _deck(double t, double s) {
  final a = _shoulder(t);
  var z = 0.0, y = soften(_crest, a.x);
  if (a.x < 1.02 && a.x > -1.63) {
    // up to the lower edge of the windows
    var lo = 0.0, hi = _sill.length - 1.0;
    for (var i = 0; i < 22; i++) {
      final mid = (lo + hi) / 2;
      _key(_sill, mid).x > a.x ? lo = mid : hi = mid;
    }
    final edge = _key(_sill, lo);
    z = edge.z;
    y = edge.y;
  }
  return V(a.x, a.y + (y - a.y) * math.sin(s * math.pi / 2), a.z + (z - a.z) * s);
}

/// The windows: [h] from their lower edge to the roof.
V _pane(double q, double h, [double lift = 0]) {
  final low = _key(_sill, q), high = _key(_eaves, q), p = V.mix(low, high, h);
  final along = _key(_sill, math.min(q + .05, 10)) - _key(_sill, math.max(q - .05, 0));
  final out = V(along.z, .25, -along.x).unit;
  return p + out * (.028 * math.sin(h * math.pi) + lift);
}

V _core(V p) => V(p.x.clamp(-1.7, 1.6), math.min(p.y, .5), 0);

const _arch = .378;
double _bottom(double x, {bool inArch = true}) {
  for (final axle in [axleFront, axleRear]) {
    final d = (x - axle).abs();
    if (inArch && d <= _arch + 1e-6) return wheelHeight + math.sqrt(math.max(0, _arch * _arch - d * d));
  }
  return x > 1.7 ? .20 : (x < -1.7 ? .30 : .215);
}

/// Steps along the side between two places, with more of them where a wheel arch is cut out.
List<(double t, double low)> _stations(double from, double to, int count) {
  final out = <(double, double)>[];
  final marks = <double>[for (var i = 0; i <= count; i++) from + (to - from) * i / count];
  for (final axle in [axleFront, axleRear]) {
    final edge = axle + _arch, end = axle - _arch;
    if (from < edge || to > end) continue;
    marks.removeWhere((x) => x < edge + .02 && x > end - .02);
    marks.addAll([for (var i = 0; i <= 12; i++) axle + _arch * math.cos(math.pi * i / 12)]);
  }
  marks.sort((a, b) => b.compareTo(a));
  for (final x in marks) {
    final t = _at(x), rim = [axleFront, axleRear].any((a) => ((x - a).abs() - _arch).abs() < 1e-6);
    final before = [axleFront, axleRear].any((a) => (x - a - _arch).abs() < 1e-6);
    if (rim && before) out.add((t, _bottom(x, inArch: false)));
    out.add((t, _bottom(x)));
    if (rim && !before) out.add((t, _bottom(x, inArch: false)));
  }
  return out;
}

const _heights = [0.0, .05, .13, .26, .42, .60, .78, .92, 1.0];

Mesh _flank(List<(double, double)> stations) => Mesh()
  ..sheet([
    for (final (t, low) in stations)
      [
        for (final h in _heights)
          () {
            final top = _shoulder(t).y;
            return _side(t, top + (low - top) * h);
          }(),
      ],
  ], _core);

Mesh _cover(List<double> ts, [List<double> across = const [0, .12, .28, .5, .75, 1]]) => Mesh()..sheet([for (final t in ts) [for (final s in across) _deck(t, s)]], _core);

Mesh _window(double from, double to, int count, {double low = .02, double high = .98}) => Mesh()
  ..sheet([
    for (var i = 0; i <= count; i++) [for (var h = 0; h <= 4; h++) _pane(from + (to - from) * i / count, low + (high - low) * h / 4)],
  ], _core);

List<double> _range(double from, double to, int count) => [for (var i = 0; i <= count; i++) from + (to - from) * i / count];

/// A part of the side a little in front of it: lamps, the grille, number plates.
Mesh patch(double fromT, double toT, double Function(double k) high, double Function(double k) low, {double lift = .006, int count = 8}) => Mesh()
  ..sheet([
    for (var i = 0; i <= count; i++) [for (var h = 0; h <= 3; h++) _side(fromT + (toT - fromT) * i / count, high(i / count) + (low(i / count) - high(i / count)) * h / 3, lift)],
  ], _core);

List<V> _both(List<V> half) => [...half.reversed.map((p) => p.other), ...half.skip(half.first.z.abs() < 1e-6 ? 1 : 0)];

/// The body with its doors, glass, lamps and wheels, added to [out].
Iterable<void> bodyPieces(List<Piece> out) sync* {
  const lift = V(0, 1.25, 0);

  // the two sides, cut into what can be opened
  void side(String id, Mesh Function() make, {List<(List<V>, double)> line = const [], V away = lift, Stuff stuff = Stuff.shell}) {
    final mesh = make();
    for (final (s, flip) in [('r', false), ('l', true)]) {
      final p = Piece('$id$s', line: [for (final (way, wide) in line) (flip ? [for (final v in way) v.other] : way, wide)], away: flip ? away.other : away);
      p.of(stuff).add(mesh, flip: flip);
      out.add(p);
    }
  }

  final door = [_at(.80), _at(-.13), _at(-.972)];
  List<V> upright(double t, [double from = .012, double? to]) => [for (final h in _range(0, 1, 7)) _side(t, _shoulder(t).y - from + ((to ?? .225) - _shoulder(t).y + from) * h, .001)];
  List<V> along(List<double> ts, V Function(double t) at) => [for (final t in ts) at(t)];

  // ---- nose, tail, bonnet, boot and roof
  final nose = [for (final t in _range(0, _at(1.80), 11)) (t, _bottom(_shoulder(t).x))];
  final tail = [for (final t in _range(_at(-1.80), 1, 11)) (t, _bottom(_shoulder(t).x))];
  final body = Piece('body', away: lift, line: [
    (_both(along(_range(0, 1, 60), (t) => _side(t, _shoulder(t).y, .001))), 7),
    // lower edge with the wheel arches
    for (final flip in [false, true])
      (
        [
          for (final (t, low) in [...nose, ..._stations(1.78, -1.78, 24), ...tail]) flip ? _side(t, low).other : _side(t, low),
        ],
        7,
      ),
  ]);
  yield null;
  for (final flip in [false, true]) {
    body.of(Stuff.shell)
      ..add(_flank(nose), flip: flip)
      ..add(_flank(_stations(1.80, .80, 6)), flip: flip)
      ..add(_flank(_stations(-.972, -1.80, 6)), flip: flip)
      ..add(_flank(tail), flip: flip)
      ..add(_cover([for (final x in const [1.018, 1.005, .985, .955, .92, .88, .83, .76, .55, .25, -.1, -.45, -.8, -1.05, -1.2, -1.32, -1.42, -1.5, -1.56, -1.6, -1.625]) _at(x)], const [0, .5, 1]), flip: flip);
  }
  out.add(body);
  yield null;

  Piece both(String id, Mesh half, {List<(List<V>, double)> line = const [], Stuff stuff = Stuff.shell, V away = lift}) {
    final p = Piece(id, line: line, away: away);
    p.of(stuff)
      ..add(half)
      ..add(half, flip: true);
    out.add(p);
    return p;
  }

  final hoodEnd = _at(1.021);
  both('hood', _cover(_range(.0, hoodEnd, 14)), away: const V(.5, 1.5, 0), line: [
    ([for (final t in _range(.035, hoodEnd, 14)) _deck(t, .16)], 4),
    ([for (final t in _range(.035, hoodEnd, 14)) _deck(t, .16).other], 4),
  ]);
  yield null;
  final bootStart = _at(-1.631);
  both('trunk', _cover(_range(bootStart, 1, 10)), away: const V(-.5, 1.5, 0), line: [
    ([for (final t in _range(bootStart, .97, 10)) _deck(t, .14)], 4),
    ([for (final t in _range(bootStart, .97, 10)) _deck(t, .14).other], 4),
  ]);
  yield null;
  final roof = Mesh()
    ..sheet([
      for (final q in _range(0, 10, 26))
        () {
          final e = _key(_eaves, q), top = soften(_ridge, e.x);
          return [for (final s in const [0.0, .2, .45, .75, 1.0]) V(e.x, e.y + (top - e.y) * math.sin(s * math.pi / 2), e.z * (1 - s))];
        }(),
    ], _core);
  both('roof', roof, line: [
    (_both([for (final q in _range(0, 10, 40)) _key(_eaves, q)]), 7),
    (_both([for (final q in _range(0, 10, 40)) _key(_sill, q)]), 5),
    for (final q in [3.0, 5.0, 8.0])
      for (final flip in [false, true]) ([for (final h in _range(0, 1, 6)) flip ? _pane(q, h).other : _pane(q, h)], q == 5 ? 9 : 6),
  ]);
  yield null;
  both('windshield', _window(0, 3, 9), stuff: Stuff.glass);
  both('rear_glass', _window(8, 10, 6), stuff: Stuff.glass);

  yield null;

  // ---- doors and their windows
  const open = V(0, .1, 1.3);
  side('door_f', () => _flank([for (final x in _range(.80, -.13, 7)) (_at(x), .215)]), away: open, line: [(upright(door[0]), 5), (upright(door[1]), 5)]);
  side('door_r', () => _flank([for (final x in _range(-.13, -.972, 7)) (_at(x), .215)]), away: const V(-.25, .1, 1.3), line: [(upright(door[2]), 5)]);
  side('window_f', () => _window(3, 5, 6, high: .94), stuff: Stuff.glass, away: open);
  side('window_r', () => _window(5, 8, 7, high: .94), stuff: Stuff.glass, away: const V(-.25, .1, 1.3));
  side('mirror_', () => Mesh()
    ..box(const V(.615, 1.05, .965), const V(.085, .115, .19), cut: .034)
    ..pipe(const [V(.67, .99, .86), V(.64, 1.0, .93)], .02), stuff: Stuff.dark, away: const V(.2, .1, 1.45));
  side('handle_f', () => Mesh()..box(const V(-.02, .80, .915), const V(.17, .026, .026)), stuff: Stuff.alloy, away: open);
  side('handle_r', () => Mesh()..box(const V(-.80, .81, .912), const V(.17, .026, .026)), stuff: Stuff.alloy, away: const V(-.25, .1, 1.3));

  yield null;

  // ---- lamps
  final lampIn = _at(2.125), lampOut = _at(1.76);
  side('headlamp_', () => patch(lampIn, lampOut, (k) => _shoulder(lampIn + (lampOut - lampIn) * k).y - .014, (k) => _shoulder(lampIn + (lampOut - lampIn) * k).y - .135 + .06 * k * k, count: 10), stuff: Stuff.glass, away: const V(.85, .1, .25));
  for (final (i, flip) in [('r', false), ('l', true)]) {
    final lamp = out.firstWhere((p) => p.id == 'headlamp_$i');
    for (final (k, r) in const [(.20, .040), (.50, .046), (.78, .036)]) {
      final t = lampIn + (lampOut - lampIn) * k, c = _side(t, _shoulder(t).y - .070 + .02 * k, -.045), at = flip ? c.other : c;
      lamp.of(Stuff.dark).turned(at - V.front * .035, V.front, [(0, 0), (0, r * .8), (.040, r + .006), (.044, r + .002), (.030, r * .8)], sides: 16, sharp: .4);
      lamp.of(Stuff.steel, .02).turned(at + V.front * .006, V.front, [(0, r * .92), (.010, r * .92), (.012, r * .78)], sides: 18, sharp: .3);
      lamp.of(Stuff.lamp, .03).turned(at + V.front * .010, V.front, [(0, r * .80), (r * .22, r * .66), (r * .34, r * .38), (r * .38, 0)], sides: 18, sharp: -.2);
    }
  }
  side('turn_f', () => patch(_at(2.04), _at(1.86), (k) => .570 + .016 * k, (k) => .550 + .016 * k, lift: .007), stuff: Stuff.amber, away: const V(.85, .0, .25));
  final tailIn = 1 - (1 - _at(-2.31)) * .95, tailOut = _at(-1.93);
  side('tail_', () => patch(tailOut, tailIn, (k) => _shoulder(tailOut).y - .035 - .01 * k, (k) => _shoulder(tailOut).y - .15 - .02 * k, count: 10), stuff: Stuff.tail, away: const V(-.8, .1, .2));
  side('turn_r', () => patch(_at(-2.0), _at(-2.28), (k) => .815, (k) => .785, lift: .007), stuff: Stuff.amber, away: const V(-.8, 0, .2));

  yield null;
  final grille = Piece('grille', away: const V(.85, 0, 0));
  final half = _at(2.10);
  for (var i = 0; i < 6; i++) {
    final y = .635 - i * .042;
    for (final flip in [false, true]) {
      grille.of(Stuff.dark).add(patch(0, half * (1 - i * .035), (_) => y, (_) => y - .020, lift: .004, count: 5), flip: flip);
    }
  }
  out.add(grille);

  yield null;

  // ---- wheels
  const at = V(0, wheelHeight, 0);
  final tyre = Mesh()
    ..turned(at + const V(0, 0, track - .105), V.right, const [
      (0, .222), (.004, .262), (.018, .302), (.040, .318), (.105, .321), (.170, .318), (.192, .302), (.206, .262), (.210, .222), //
    ], sides: 30, sharp: .5);
  final rim = Mesh()
    ..turned(at + const V(0, 0, track - .10), V.right, const [(.0, .205), (.0, .222), (.200, .222), (.204, .212), (.196, .205), (.12, .196), (.0, .205)], sides: 30, sharp: .6)
    ..cylinder(at + const V(0, 0, track + .035), at + const V(0, 0, track + .088), .040, sides: 14);
  for (var k = 0; k < 5; k++) {
    final angle = math.pi / 2 + 2 * math.pi * k / 5;
    for (final bend in [-.13, .13]) {
      V on(double r, double a, double z) => at + V(r * math.cos(a), r * math.sin(a), track + z);
      rim.pipe([on(.034, angle, .070), on(.115, angle + bend * .55, .084), on(.206, angle + bend * 1.6, .090)], .0125, sides: 5, steps: 5);
    }
  }
  for (final (id, x, flip) in [('fr', axleFront, false), ('fl', axleFront, true), ('rr', axleRear, false), ('rl', axleRear, true)]) {
    final wheel = Piece('wheel_$id', away: V(x * .16, 0, flip ? -.95 : .95));
    wheel.of(Stuff.rubber).add(tyre, by: V(x, 0, 0), flip: flip);
    wheel.of(Stuff.alloy).add(rim, by: V(x, 0, 0), flip: flip);
    out.add(wheel);
  }
}

/// A place on the windows: [q] runs from the middle of the windscreen around the right side to the middle of the
/// rear window (0 to 10), [h] from the lower edge to the roof.
V glassAt(double q, double h, [double lift = 0]) => _pane(q, h, lift);
