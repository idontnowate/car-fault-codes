import 'dart:math' as math;
import 'dart:typed_data';

/// A point or a direction, in metres. x runs to the front of the car, y up and z to its right side.
class V {
  const V(this.x, this.y, this.z);
  final double x, y, z;

  static const zero = V(0, 0, 0), front = V(1, 0, 0), up = V(0, 1, 0), right = V(0, 0, 1);

  V operator +(V o) => V(x + o.x, y + o.y, z + o.z);
  V operator -(V o) => V(x - o.x, y - o.y, z - o.z);
  V operator *(double k) => V(x * k, y * k, z * k);
  double dot(V o) => x * o.x + y * o.y + z * o.z;
  V cross(V o) => V(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
  double get length => math.sqrt(dot(this));
  V get unit {
    final l = length;
    return l < 1e-9 ? this : this * (1 / l);
  }

  /// turned around a line through the middle
  V turned(V axis, double angle) {
    final c = math.cos(angle), s = math.sin(angle);
    return this * c + axis.cross(this) * s + axis * (axis.dot(this) * (1 - c));
  }

  /// the same place on the other side of the car
  V get other => V(x, y, -z);

  static V mix(V a, V b, double t) => a + (b - a) * t;
}

/// A smooth line through [keys] as [count] points, the same distance apart.
List<V> smoothLine(List<V> keys, int count) {
  final fine = <V>[];
  const steps = 12;
  for (var i = 0; i < keys.length - 1; i++) {
    final a = i == 0 ? keys[0] * 2 - keys[1] : keys[i - 1], b = keys[i], c = keys[i + 1];
    final d = i + 2 < keys.length ? keys[i + 2] : c * 2 - b;
    for (var s = 0; s < steps; s++) {
      final t = s / steps, t2 = t * t, t3 = t2 * t;
      fine.add((b * 2 + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * t2 + (b * 3 - a - c * 3 + d) * t3) * .5);
    }
  }
  fine.add(keys.last);
  return evenly(fine, count);
}

/// [count] points along a line, the same distance apart.
List<V> evenly(List<V> line, int count) {
  final at = [0.0];
  for (var i = 1; i < line.length; i++) {
    at.add(at.last + (line[i] - line[i - 1]).length);
  }
  final out = <V>[];
  var k = 0;
  for (var i = 0; i < count; i++) {
    final want = at.last * i / (count - 1);
    while (k < line.length - 2 && at[k + 1] < want) {
      k++;
    }
    final span = at[k + 1] - at[k];
    out.add(V.mix(line[k], line[k + 1], span < 1e-9 ? 0 : ((want - at[k]) / span).clamp(0, 1)));
  }
  return out;
}

/// Reads a table of (place, value) pairs with a soft curve between them. The places go up.
double soften(List<(double, double)> table, double at) {
  if (at <= table.first.$1) return table.first.$2;
  for (var i = 1; i < table.length; i++) {
    final (x1, y1) = table[i];
    if (at > x1) continue;
    final (x0, y0) = table[i - 1];
    double slope(int k) => k <= 0 || k >= table.length - 1 ? 0 : (table[k + 1].$2 - table[k - 1].$2) / (table[k + 1].$1 - table[k - 1].$1);
    final h = x1 - x0, t = (at - x0) / h, t2 = t * t, t3 = t2 * t;
    return (2 * t3 - 3 * t2 + 1) * y0 + (t3 - 2 * t2 + t) * h * slope(i - 1) + (3 * t2 - 2 * t3) * y1 + (t3 - t2) * h * slope(i);
  }
  return table.last.$2;
}

/// Numbers in groups of three. A usual list would make an object of every single number in a browser.
class Threes {
  Float64List _list = Float64List(96);
  int length = 0;

  double operator [](int i) => _list[i];

  void add(double a, double b, double c) {
    if (length + 3 > _list.length) _list = Float64List(_list.length * 2)..setRange(0, length, _list);
    _list[length] = a;
    _list[length + 1] = b;
    _list[length + 2] = c;
    length += 3;
  }

  /// what is in it, not a copy
  Float64List get all => Float64List.sublistView(_list, 0, length);
}

/// The three corners of each triangle.
class Corners {
  Int32List _list = Int32List(192);
  int length = 0;

  int operator [](int i) => _list[i];

  void add(int a, int b, int c) {
    if (length + 3 > _list.length) _list = Int32List(_list.length * 2)..setRange(0, length, _list);
    _list[length] = a;
    _list[length + 1] = b;
    _list[length + 2] = c;
    length += 3;
  }

  Int32List get all => Int32List.sublistView(_list, 0, length);
}

/// The line itself and two directions across it: every round shape starts at the second one and turns towards the third.
(V, V, V) around(V axis) {
  final a = axis.unit, u = (a.y.abs() > .9 ? V.front : V.up).cross(a).unit;
  return (a, u, a.cross(u));
}

/// Triangles with a direction of light at every corner. The pieces of the car are put together from its simple shapes.
class Mesh {
  final points = Threes(), normals = Threes();
  Corners corners = Corners();

  int get count => points.length ~/ 3;
  V point(int i) => V(points[3 * i], points[3 * i + 1], points[3 * i + 2]);
  V normal(int i) => V(normals[3 * i], normals[3 * i + 1], normals[3 * i + 2]);

  int vertex(V at, V normal) {
    points.add(at.x, at.y, at.z);
    normals.add(normal.x, normal.y, normal.z);
    return count - 1;
  }

  /// Adds a triangle, turned so that it faces the way its corners do.
  void triangle(int a, int b, int c) {
    final p = point(a), n = (point(b) - p).cross(point(c) - p);
    if (n.length < 1e-10) return;
    n.dot(normal(a) + normal(b) + normal(c)) >= 0 ? corners.add(a, b, c) : corners.add(a, c, b);
  }

  /// Adds a triangle that faces [out].
  void face(int a, int b, int c, V out) {
    final p = point(a);
    (point(b) - p).cross(point(c) - p).dot(out) >= 0 ? corners.add(a, b, c) : corners.add(a, c, b);
  }

  void quad(int a, int b, int c, int d) {
    triangle(a, b, c);
    triangle(a, c, d);
  }

  /// A block with its edges taken off. [axes] are the directions of its three sizes. Small ones get soft corners instead.
  void box(V centre, V size, {double? cut, (V, V, V) axes = (V.front, V.up, V.right)}) {
    final h = size * .5;
    if (cut != null && cut <= .002) {
      final first = count;
      for (var k = 0; k < 8; k++) {
        final x = k & 1 == 0 ? -1.0 : 1.0, y = k & 2 == 0 ? -1.0 : 1.0, z = k & 4 == 0 ? -1.0 : 1.0;
        // a face counts for more, the larger it is
        final n = axes.$1 * (x * h.y * h.z) + axes.$2 * (y * h.x * h.z) + axes.$3 * (z * h.x * h.y);
        vertex(centre + axes.$1 * (x * h.x) + axes.$2 * (y * h.y) + axes.$3 * (z * h.z), n.unit);
      }
      for (final (a, u, v) in const [(1, 2, 4), (2, 4, 1), (4, 1, 2)]) {
        for (final s in [0, a]) {
          final n = (point(first + s) - point(first + (s ^ a))).unit;
          face(first + s, first + s + u, first + s + u + v, n);
          face(first + s, first + s + u + v, first + s + v, n);
        }
      }
      return;
    }
    final b = cut ?? math.min(size.x, math.min(size.y, size.z)) * .16;
    V spin(V v) => axes.$1 * v.x + axes.$2 * v.y + axes.$3 * v.z;

    final first = count;
    for (var axis = 0; axis < 3; axis++) {
      for (var k = 0; k < 8; k++) {
        final sx = k & 1 == 0 ? -1.0 : 1.0, sy = k & 2 == 0 ? -1.0 : 1.0, sz = k & 4 == 0 ? -1.0 : 1.0;
        vertex(
          centre + spin(V(sx * (axis == 0 ? h.x : h.x - b), sy * (axis == 1 ? h.y : h.y - b), sz * (axis == 2 ? h.z : h.z - b))),
          spin(V(axis == 0 ? sx : 0, axis == 1 ? sy : 0, axis == 2 ? sz : 0)),
        );
      }
    }
    int id(int axis, int k) => first + axis * 8 + k;
    for (var axis = 0; axis < 3; axis++) {
      final u = 1 << ((axis + 1) % 3), v = 1 << ((axis + 2) % 3), n = 1 << axis;
      for (final s in [0, n]) {
        quad(id(axis, s), id(axis, s | u), id(axis, s | u | v), id(axis, s | v));
      }
      // the four edges that run along this axis
      final p = (axis + 1) % 3, q = (axis + 2) % 3;
      for (final s in [0, u]) {
        for (final t in [0, v]) {
          quad(id(p, s | t), id(p, s | t | n), id(q, s | t | n), id(q, s | t));
        }
      }
    }
    for (var k = 0; k < 8; k++) {
      triangle(id(0, k), id(1, k), id(2, k));
    }
  }

  /// Turns an outline around the line that starts at [at] and runs along [axis]. The outline is a list of
  /// (distance along the line, radius), from the start over the outside to the end.
  void turned(V at, V axis, List<(double, double)> outline, {int sides = 18, double from = 0, double to = 2 * math.pi, double sharp = .75}) {
    final (a, u, w) = around(axis);
    final whole = to - from > 6.28;
    final ring = whole ? sides : sides + 1;
    final slopes = [
      for (var i = 0; i < outline.length - 1; i++)
        () {
          final dh = outline[i + 1].$1 - outline[i].$1, dr = outline[i + 1].$2 - outline[i].$2, l = math.sqrt(dh * dh + dr * dr);
          return l < 1e-9 ? (0.0, 0.0) : (-dr / l, dh / l);
        }(),
    ];
    int circle((double, double) p, (double, double) n) {
      final first = count;
      for (var k = 0; k < ring; k++) {
        final angle = from + (to - from) * k / sides, out = u * math.cos(angle) + w * math.sin(angle);
        vertex(at + a * p.$1 + out * p.$2, a * n.$1 + out * n.$2);
      }
      return first;
    }

    (double, double) blend((double, double) p, (double, double) q) {
      final x = p.$1 + q.$1, y = p.$2 + q.$2, l = math.sqrt(x * x + y * y);
      return (x / l, y / l);
    }

    bool soft(int i) => i > 0 && i < slopes.length && slopes[i - 1].$1 * slopes[i].$1 + slopes[i - 1].$2 * slopes[i].$2 > sharp;
    var start = circle(outline[0], slopes[0]);
    for (var i = 0; i < slopes.length; i++) {
      final joined = soft(i + 1);
      final end = circle(outline[i + 1], joined ? blend(slopes[i], slopes[i + 1]) : slopes[i]);
      for (var k = 0; k < sides; k++) {
        final n = whole ? (k + 1) % sides : k + 1;
        quad(start + k, start + n, end + n, end + k);
      }
      if (i + 1 < slopes.length) start = joined ? end : circle(outline[i + 1], slopes[i + 1]);
    }
  }

  /// The flat face at the end of an outline that was [turned] only a part of the way. It lies at [angle] and looks back
  /// against the turn, or along it when it is the face [ahead].
  /// With [light] it is lit as if it leaned that way.
  void slice(V at, V axis, List<(double, double)> outline, double angle, {bool ahead = false, V light = V.zero}) {
    final (a, u, w) = around(axis);
    final out = u * math.cos(angle) + w * math.sin(angle), n = a.cross(out) * (ahead ? 1 : -1), first = count, lit = (n + light).unit;
    for (final (h, r) in outline) {
      vertex(at + a * h + out * r, lit);
    }
    for (final (x, y, z) in _cut(outline)) {
      face(first + x, first + y, first + z, n);
    }
  }

  /// A nut or the head of a bolt, from [low] to [high] along the axis. [r] reaches to its corners.
  void nut(V at, V axis, double low, double high, double r, {double hole = 0, int corners = 6, double from = 0, double to = 2 * math.pi}) {
    final (a, u, w) = around(axis);
    final step = 2 * math.pi / corners;
    V on(double angle, double r, double h) => at + a * h + (u * math.cos(angle) + w * math.sin(angle)) * r;
    double wide(double angle) => r * math.cos(step / 2) / math.cos((angle + 1e-9) % step - step / 2);
    final angles = [from, for (var k = (from / step - 1e-6).ceil(); k * step < to - 1e-6; k++) if (k * step > from + 1e-6) k * step, to];
    for (var i = 1; i < angles.length; i++) {
      final s = angles[i - 1], t = angles[i], flat = (((s + t) / 2 / step).floorToDouble() + .5) * step, n = u * math.cos(flat) + w * math.sin(flat);
      // seen from this side the corner of the next face belongs to this one
      final rs = r * math.cos(step / 2) / math.cos(s - flat), rt = i == angles.length - 1 && to - from < 6.28 ? wide(t - 1e-6) : r * math.cos(step / 2) / math.cos(t - flat);
      quad(vertex(on(s, rs, low), n), vertex(on(t, rt, low), n), vertex(on(t, rt, high), n), vertex(on(s, rs, high), n));
      for (final (h, way) in [(low, a * -1), (high, a)]) {
        quad(vertex(on(s, hole, h), way), vertex(on(t, hole, h), way), vertex(on(t, rt, h), way), vertex(on(s, rs, h), way));
      }
      if (hole > 0) quad(vertex(on(s, hole, low), n * -1), vertex(on(t, hole, low), n * -1), vertex(on(t, hole, high), n * -1), vertex(on(s, hole, high), n * -1));
    }
  }

  /// Round, from [a] to [b]. With [cut] 0 the ends are plain, for small things.
  void cylinder(V a, V b, double r, {double? r2, double? cut, int sides = 16}) {
    final l = (b - a).length, e = r2 ?? r, c = math.min(cut ?? math.min(r, l) * .14, l * .45);
    if (c == 0 || r < .0095) return turned(a, b - a, [(0, 0), (0, r), (l, e), (l, 0)], sides: sides, sharp: -1);
    turned(a, b - a, [(0, 0), (0, r - c), (c, r), (l - c, e), (l, e - c), (l, 0)], sides: sides, sharp: .6);
  }

  void ball(V centre, double r, {int sides = 14, double flat = 1, V axis = V.up}) {
    const n = 7;
    turned(centre - axis.unit * (r * flat), axis, [for (var i = 0; i <= n; i++) (r * flat * (1 - math.cos(math.pi * i / n)), r * math.sin(math.pi * i / n))], sides: sides, sharp: -1);
  }

  /// A round bar bent into a circle, or into a part of one.
  void hoop(V centre, V axis, double radius, double r, {int sides = 28, int around = 8, double from = 0, double to = 2 * math.pi}) => turned(
        centre,
        axis,
        [for (var i = 0; i <= around; i++) (-r * math.cos(2 * math.pi * i / around), radius + r * math.sin(2 * math.pi * i / around))],
        sides: sides,
        from: from,
        to: to,
        sharp: -1,
      );

  /// A pipe along a line. [radius] may change along the way.
  void pipe(List<V> way, double r, {int sides = 9, bool smooth = true, int? steps, double Function(double t)? radius}) {
    var length = 0.0;
    for (var i = 1; i < way.length; i++) {
      length += (way[i] - way[i - 1]).length;
    }
    final line = smooth && way.length > 2 ? smoothLine(way, steps ?? (length / math.max(r * 2.1, .042)).clamp(5, 40).round()) : way;
    V direction(int i) => (line[math.min(i + 1, line.length - 1)] - line[math.max(i - 1, 0)]).unit;
    var d = direction(0);
    var u = (d.y.abs() > .9 ? V.front : V.up).cross(d).unit;
    var last = -1;
    for (var i = 0; i < line.length; i++) {
      d = direction(i);
      u = (u - d * u.dot(d)).unit; // carried along the line, so the pipe does not twist
      final w = d.cross(u), size = radius == null ? r : r * radius(i / (line.length - 1));
      final first = count;
      for (var k = 0; k < sides; k++) {
        final angle = 2 * math.pi * k / sides, out = u * math.cos(angle) + w * math.sin(angle);
        vertex(line[i] + out * size, out);
      }
      if (last >= 0) {
        for (var k = 0; k < sides; k++) {
          final n = (k + 1) % sides;
          quad(last + k, last + n, first + n, first + k);
        }
      }
      if (i == 0 || i == line.length - 1) {
        final face = i == 0 ? d * -1 : d, middle = vertex(line[i], face), rim = count;
        for (var k = 0; k < sides; k++) {
          vertex(point(first + k), face);
        }
        for (var k = 0; k < sides; k++) {
          triangle(middle, rim + k, rim + (k + 1) % sides);
        }
      }
      last = first;
    }
  }

  /// A flat plate: the outline, and how thick it is in which direction.
  void plate(List<V> outline, V thick, {bool soft = false}) {
    final n = thick.unit;
    final u = (outline[1] - outline[0]).unit, w = n.cross(u);
    final flat = [for (final p in outline) (p.dot(u), p.dot(w))];
    final faces = _cut(flat);
    for (final (side, normal) in [(thick * .5, n), (thick * -.5, n * -1)]) {
      final first = count;
      for (final p in outline) {
        vertex(p + side, normal);
      }
      for (final (a, b, c) in faces) {
        triangle(first + a, first + b, first + c);
      }
    }
    var area = 0.0;
    for (var i = 0; i < flat.length; i++) {
      final j = (i + 1) % flat.length;
      area += flat[i].$1 * flat[j].$2 - flat[j].$1 * flat[i].$2;
    }
    if (soft) {
      final first = count, long = outline.length, turn = area > 0 ? 1.0 : -1.0;
      for (var i = 0; i < long; i++) {
        final out = (outline[(i + 1) % long] - outline[(i + long - 1) % long]).cross(n).unit * turn;
        vertex(outline[i] - thick * .5, out);
        vertex(outline[i] + thick * .5, out);
      }
      for (var i = 0; i < long; i++) {
        final j = (i + 1) % long, out = (outline[j] - outline[i]).cross(n) * turn;
        face(first + 2 * i, first + 2 * j, first + 2 * j + 1, out);
        face(first + 2 * i, first + 2 * j + 1, first + 2 * i + 1, out);
      }
      return;
    }
    for (var i = 0; i < outline.length; i++) {
      final a = outline[i], b = outline[(i + 1) % outline.length], out = (b - a).cross(n).unit * (area > 0 ? 1 : -1);
      quad(vertex(a - thick * .5, out), vertex(b - thick * .5, out), vertex(b + thick * .5, out), vertex(a + thick * .5, out));
    }
  }

  /// A curved surface through rows of points. [core] gives a place behind the surface for each of its points.
  void sheet(List<List<V>> rows, V Function(V at) core) {
    final wide = rows.first.length, first = count;
    final sum = List.filled(rows.length * wide, V.zero);
    void face(int a, int b, int c) {
      V p(int i) => rows[i ~/ wide][i % wide];
      final n = (p(b) - p(a)).cross(p(c) - p(a));
      for (final i in [a, b, c]) {
        sum[i] += n;
      }
    }

    for (var i = 0; i < rows.length - 1; i++) {
      for (var j = 0; j < wide - 1; j++) {
        final a = i * wide + j;
        face(a, a + 1, a + wide + 1);
        face(a, a + wide + 1, a + wide);
      }
    }
    for (var i = 0; i < sum.length; i++) {
      final p = rows[i ~/ wide][i % wide];
      // the car is the same on both sides, so in its middle nothing leans to one of them
      final s = p.z.abs() < 1e-6 ? V(sum[i].x, sum[i].y, 0) : sum[i], out = p - core(p), n = (s.length < 1e-9 ? out : s).unit;
      vertex(p, n.dot(out) < 0 ? n * -1 : n);
    }
    for (var i = 0; i < rows.length - 1; i++) {
      for (var j = 0; j < wide - 1; j++) {
        final a = first + i * wide + j;
        quad(a, a + 1, a + wide + 1, a + wide);
      }
    }
  }

  /// A thin curved plate through rows of points, [thick] all over.
  void leaf(List<List<V>> rows, double thick) {
    final high = rows.length, wide = rows.first.length, first = count;
    V normal(int i, int j) => (rows[math.min(i + 1, high - 1)][j] - rows[math.max(i - 1, 0)][j]).cross(rows[i][math.min(j + 1, wide - 1)] - rows[i][math.max(j - 1, 0)]).unit;
    for (final side in const [1.0, -1.0]) {
      for (var i = 0; i < high; i++) {
        for (var j = 0; j < wide; j++) {
          final n = normal(i, j) * side;
          vertex(rows[i][j] + n * (thick / 2), n);
        }
      }
    }
    final other = high * wide;
    for (var i = 0; i < high - 1; i++) {
      for (var j = 0; j < wide - 1; j++) {
        final a = first + i * wide + j;
        quad(a, a + 1, a + wide + 1, a + wide);
        quad(other + a, other + a + 1, other + a + wide + 1, other + a + wide);
      }
    }
    // the edge all around
    final rim = <(int, int)>[
      for (var j = 0; j < wide - 1; j++) (0, j),
      for (var i = 0; i < high - 1; i++) (i, wide - 1),
      for (var j = wide - 1; j > 0; j--) (high - 1, j),
      for (var i = high - 1; i > 0; i--) (i, 0),
    ];
    for (var k = 0; k < rim.length; k++) {
      final (i, j) = rim[k];
      final (m, n) = rim[(k + 1) % rim.length];
      final p = rows[i][j], q = rows[m][n], up = normal(i, j) * (thick / 2), vp = normal(m, n) * (thick / 2), out = up.cross(q - p).unit;
      final a = vertex(p + up, out), b = vertex(q + vp, out), c = vertex(q - vp, out), d = vertex(p - up, out);
      triangle(a, b, c);
      triangle(a, c, d);
    }
  }

  /// A flat four-sided face around [at]; [x] and [y] reach from its middle to its edges.
  void tile(V at, V x, V y) {
    final n = x.cross(y).unit, a = vertex(at - x - y, n);
    vertex(at + x - y, n);
    vertex(at + x + y, n);
    vertex(at - x + y, n);
    face(a, a + 1, a + 2, n);
    face(a, a + 2, a + 3, n);
  }

  /// A strip folded [folds] times between [a] and [b], as between the pipes of a radiator. [across] and [deep] are its height and depth.
  void folds(V a, V b, V across, V deep, int folds) {
    for (var i = 0; i < folds; i++) {
      final s = i.isEven ? .5 : -.5, p = V.mix(a, b, i / folds) - across * s, q = V.mix(a, b, (i + 1) / folds) + across * s, n = (q - p).cross(deep).unit;
      for (final side in const [1.0, -1.0]) {
        final o = n * side, first = vertex(p - deep * .5, o);
        vertex(q - deep * .5, o);
        vertex(q + deep * .5, o);
        vertex(p + deep * .5, o);
        face(first, first + 1, first + 2, o);
        face(first, first + 2, first + 3, o);
      }
    }
  }

  /// A flat ring whose [outer] and [inner] edges may change with the angle: a wheel with teeth inside, a disc with a hole.
  void ring(V at, V axis, double low, double high, double Function(double angle) outer, double Function(double angle) inner, {int sides = 72, double from = 0, double to = 2 * math.pi}) {
    final (a, u, w) = around(axis);
    final whole = to - from > 6.28;
    V out(double t) => u * math.cos(t) + w * math.sin(t);
    final angles = [for (var i = 0; i <= sides; i++) from + (to - from) * i / sides];
    for (final (h, n) in [(high, a), (low, a * -1)]) {
      final first = count;
      for (final t in angles) {
        vertex(at + a * h + out(t) * outer(t), n);
        vertex(at + a * h + out(t) * inner(t), n);
      }
      for (var i = 0; i < sides; i++) {
        final k = first + 2 * i;
        face(k, k + 2, k + 3, n);
        face(k, k + 3, k + 1, n);
      }
    }
    for (final (edge, side) in [(outer, 1.0), (inner, -1.0)]) {
      if (edge(from) < 1e-6) continue;
      final first = count;
      for (final t in angles) {
        final d = (to - from) / sides * .5, n = (out(t + d) * edge(t + d) - out(t - d) * edge(t - d)).cross(a).unit * side;
        vertex(at + a * low + out(t) * edge(t), n);
        vertex(at + a * high + out(t) * edge(t), n);
      }
      for (var i = 0; i < sides; i++) {
        final k = first + 2 * i;
        quad(k, k + 2, k + 3, k + 1);
      }
    }
    if (whole) return;
    for (final (t, s) in [(from, -1.0), (to, 1.0)]) {
      final n = a.cross(out(t)) * s, p = at + out(t) * inner(t), q = at + out(t) * outer(t);
      quad(vertex(p + a * low, n), vertex(q + a * low, n), vertex(q + a * high, n), vertex(p + a * high, n));
    }
  }

  /// A wheel with teeth.
  void gear(V centre, V axis, double r, double wide, int teeth, {double deep = .1}) {
    final (a, u, w) = around(axis);
    V on(double at, double r) => centre + u * (r * math.cos(2 * math.pi * at / teeth)) + w * (r * math.sin(2 * math.pi * at / teeth));
    plate([for (var i = 0; i < teeth; i++) ...[on(i - .28, r * (1 - deep)), on(i - .18, r), on(i + .18, r), on(i + .28, r * (1 - deep))]], a * wide, soft: true);
  }

  /// A band around wheels that lie in one plane, like a belt or a chain.
  void belt(List<(V, double)> wheels, V axis, double wide, double thick) {
    final (a, u, w) = around(axis);
    final o = wheels.first.$1;
    final dots = <(double, double)>[
      for (final (at, r) in wheels)
        for (var k = 0; k < 20; k++) ((at - o).dot(u) + (r + thick / 2) * math.cos(math.pi * k / 10), (at - o).dot(w) + (r + thick / 2) * math.sin(math.pi * k / 10)),
    ]..sort((p, q) => p.$1 != q.$1 ? p.$1.compareTo(q.$1) : p.$2.compareTo(q.$2));
    List<(double, double)> half(Iterable<(double, double)> all) {
      final out = <(double, double)>[];
      for (final p in all) {
        while (out.length > 1 && (out.last.$1 - out[out.length - 2].$1) * (p.$2 - out.last.$2) - (out.last.$2 - out[out.length - 2].$2) * (p.$1 - out.last.$1) <= 0) {
          out.removeLast();
        }
        out.add(p);
      }
      return out..removeLast();
    }

    final loop = [for (final (x, y) in [...half(dots), ...half(dots.reversed)]) o + u * x + w * y], n = loop.length;
    for (final (side, out) in [(thick / 2, 1.0), (-thick / 2, -1.0)]) {
      final first = count;
      for (var i = 0; i < n; i++) {
        final d = (loop[(i + 1) % n] - loop[(i + n - 1) % n]).cross(a).unit;
        vertex(loop[i] + d * side - a * (wide / 2), d * out);
        vertex(loop[i] + d * side + a * (wide / 2), d * out);
      }
      for (var i = 0; i < n; i++) {
        final j = (i + 1) % n;
        quad(first + 2 * i, first + 2 * i + 1, first + 2 * j + 1, first + 2 * j);
      }
    }
    for (final s in [-.5, .5]) {
      final first = count;
      for (var i = 0; i < n; i++) {
        final d = (loop[(i + 1) % n] - loop[(i + n - 1) % n]).cross(a).unit;
        vertex(loop[i] + d * (thick / 2) + a * (wide * s), a * (2 * s));
        vertex(loop[i] - d * (thick / 2) + a * (wide * s), a * (2 * s));
      }
      for (var i = 0; i < n; i++) {
        final j = (i + 1) % n;
        quad(first + 2 * i, first + 2 * i + 1, first + 2 * j + 1, first + 2 * j);
      }
    }
  }

  void spring(V a, V b, double radius, double r, {double turns = 6, int sides = 5}) {
    final (_, u, w) = around(b - a);
    final n = (turns * 11).round();
    pipe([for (var i = 0; i <= n; i++) V.mix(a, b, i / n) + (u * math.cos(2 * math.pi * turns * i / n) + w * math.sin(2 * math.pi * turns * i / n)) * radius], r, sides: sides, smooth: false);
  }

  void add(Mesh other, {V by = V.zero, double lean = 0, bool flip = false}) {
    final first = count, c = math.cos(lean), s = math.sin(lean);
    V place(V v) => V(c * v.x - s * v.y, s * v.x + c * v.y, flip ? -v.z : v.z);
    for (var i = 0; i < other.count; i++) {
      vertex(place(other.point(i)) + by, place(other.normal(i)));
    }
    final faces = other.corners;
    for (var i = 0; i < faces.length; i += 3) {
      final a = first + faces[i], b = first + faces[i + 1], c = first + faces[i + 2];
      flip ? corners.add(a, c, b) : corners.add(a, b, c);
    }
  }

  /// Splits long triangles, so that they can be sorted by their distance. An edge is always cut in its middle,
  /// so the triangles on both sides of it still meet.
  void refine(double longest) {
    final far = longest * longest;
    bool long(int a, int b) {
      final x = points[3 * a] - points[3 * b], y = points[3 * a + 1] - points[3 * b + 1], z = points[3 * a + 2] - points[3 * b + 2];
      return x * x + y * y + z * z > far;
    }

    while (true) {
      final old = corners;
      var again = false;
      for (var t = 0; t < old.length && !again; t += 3) {
        again = long(old[t], old[t + 1]) || long(old[t + 1], old[t + 2]) || long(old[t + 2], old[t]);
      }
      if (!again) return;
      final middle = <int, int>{}, out = corners = Corners();
      int half(int a, int b) => long(a, b) ? middle[a < b ? a * 65536 + b : b * 65536 + a] ??= vertex(V.mix(point(a), point(b), .5), (normal(a) + normal(b)).unit) : -1;
      for (var t = 0; t < old.length; t += 3) {
        var a = old[t], b = old[t + 1], c = old[t + 2];
        var ab = half(a, b), bc = half(b, c), ca = half(c, a);
        final cuts = (ab < 0 ? 0 : 1) + (bc < 0 ? 0 : 1) + (ca < 0 ? 0 : 1);
        if (cuts == 0) {
          out.add(a, b, c);
          continue;
        }
        if (cuts == 3) {
          out
            ..add(a, ab, ca)
            ..add(ab, b, bc)
            ..add(ca, bc, c)
            ..add(ab, bc, ca);
          continue;
        }
        // turn it so that the first edge is cut, and with two cuts the last one is not
        while (ab < 0 || cuts == 2 && ca >= 0) {
          (a, b, c) = (b, c, a);
          (ab, bc, ca) = (bc, ca, ab);
        }
        out.add(a, ab, c);
        if (bc < 0) {
          out.add(ab, b, c);
        } else {
          out
            ..add(ab, b, bc)
            ..add(ab, bc, c);
        }
      }
    }
  }

  /// The same shape on the other side of the car.
  Mesh get other => Mesh()..add(this, flip: true);
}

/// Cuts a flat outline into triangles, one corner after the other.
List<(int, int, int)> _cut(List<(double, double)> p) {
  double cross(int a, int b, int c) => (p[b].$1 - p[a].$1) * (p[c].$2 - p[a].$2) - (p[b].$2 - p[a].$2) * (p[c].$1 - p[a].$1);
  var area = 0.0;
  for (var i = 1; i < p.length - 1; i++) {
    area += cross(0, i, i + 1);
  }
  final left = [for (var i = 0; i < p.length; i++) area > 0 ? i : p.length - 1 - i], out = <(int, int, int)>[];
  while (left.length > 3) {
    var cut = false;
    for (var i = 0; i < left.length; i++) {
      final a = left[(i + left.length - 1) % left.length], b = left[i], c = left[(i + 1) % left.length];
      if (cross(a, b, c) <= 1e-12) continue;
      if (left.any((k) => k != a && k != b && k != c && cross(a, b, k) >= 0 && cross(b, c, k) >= 0 && cross(c, a, k) >= 0)) continue;
      out.add((a, b, c));
      left.removeAt(i);
      cut = true;
      break;
    }
    if (!cut) break;
  }
  out.add((left[0], left[1], left[2]));
  return out;
}
