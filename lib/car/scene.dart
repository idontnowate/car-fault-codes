import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'look.dart';
import 'model.dart';
import 'shape.dart';

/// Where the car is seen from.
class Pose {
  const Pose({this.yaw = -.62, this.pitch = .30, this.scale = 1, this.target = const V(-.05, .62, 0)});

  /// turned around the car, and up from the ground, in radians
  final double yaw, pitch;

  /// how large one metre is, compared with the whole car in view
  final double scale;

  /// the place in the middle of the view
  final V target;

  Pose copy({double? yaw, double? pitch, double? scale, V? target}) => Pose(yaw: yaw ?? this.yaw, pitch: pitch ?? this.pitch, scale: scale ?? this.scale, target: target ?? this.target);

  static Pose mix(Pose a, Pose b, double t) {
    final far = (b.yaw - a.yaw) % (2 * math.pi), turn = far > math.pi ? far - 2 * math.pi : far; // the short way around
    return Pose(
      yaw: a.yaw + turn * t,
      pitch: a.pitch + (b.pitch - a.pitch) * t,
      scale: a.scale * math.pow(b.scale / a.scale, t),
      target: V.mix(a.target, b.target, t),
    );
  }
}

/// Turns places in the car into places on the screen.
class Eye {
  Eye(this.pose, this.size)
      : _cy = math.cos(pose.yaw),
        _sy = math.sin(pose.yaw),
        _cp = math.cos(pose.pitch),
        _sp = math.sin(pose.pitch),
        zoom = math.min(size.width / 5.0, size.height / 2.5) * pose.scale;
  final Pose pose;
  final ui.Size size;
  final double _cy, _sy, _cp, _sp;

  /// points on the screen for one metre
  final double zoom;

  /// how far the eye is away, in metres
  static const distance = 9.0;

  // the three directions of the view: to the right, up, and to the eye
  late final V right = V(_cy, 0, _sy), up = V(_sp * _sy, _cp, -_sp * _cy), near = V(-_cp * _sy, _sp, _cp * _cy);

  /// (x, y, depth); a larger depth is closer to the eye
  (double, double, double) see(V p) {
    final d = p - pose.target, z = d.dot(near), k = zoom * distance / (distance - z);
    return (size.width / 2 + d.dot(right) * k, size.height / 2 - d.dot(up) * k, z);
  }
}

/// Draws the model with nothing but a list of coloured triangles, the far ones first. That works the same on
/// every phone and in every browser, and the glass needs this order anyway.
class CarScene {
  CarScene(this.model)
      : _z = Float32List(_most),
        _found = Int32List(3 * model.triangleCount),
        _keys = Uint16List(model.triangleCount),
        _sorted = Int32List(model.triangleCount),
        _order = Uint16List(3 * model.triangleCount + 12 * model.lineDots),
        _base = Int32List(model.runs.length + 1);

  final CarModel model;

  /// the numbers of the corners in one picture have 16 bits
  static const _most = 65535;
  final _xy = Float32List(2 * _most), _colours = Int32List(_most);
  final Float32List _z;
  final Int32List _found, _sorted, _base;
  final Uint16List _keys, _order;
  static const _steps = 4096;
  final _starts = Int32List(_steps + 1);
  final _shown = <int>[];

  int _corners = 0, _drawn = 0, _inner = 0, _innerEnd = 0;

  /// corners and triangles of the last picture
  (int, int) get size => (_corners, _drawn ~/ 3);

  /// Works out one frame. [show] says how a piece is drawn, see [Show]. Pieces with a radius of less than [least]
  /// points on the screen are left out, and so is everything outside of [view].
  void prepare(Eye eye, CarLook look, double Function(int piece) show, {double apart = 0, double angle = Motion.rest, double least = 2, Mood mood = Mood.car, ui.Rect? view}) {
    final points = model.points, normals = model.normals, faces = model.faces;
    final r = eye.right, u = eye.up, n = eye.near, target = eye.pose.target;
    final cx = eye.size.width / 2, cy = eye.size.height / 2, zoom = eye.zoom * Eye.distance;
    final shows = [for (var i = 0; i < model.pieces.length; i++) show(i)];

    // how large each piece is on the screen, or -1 when it cannot be seen; shadows of glass go before solid pieces
    final frame = view ?? ui.Offset.zero & eye.size, large = Float64List(shows.length);
    for (final (i, p) in model.pieces.indexed) {
      large[i] = -1;
      if (shows[i] < 0) continue;
      final (x, y, z) = eye.see(p.centre + (p.away ?? V.zero) * apart);
      final r = (p.radius + (p.motion == null ? 0 : .09)) * zoom / (Eye.distance - z);
      if (x + r < frame.left || x - r > frame.right || y + r < frame.top || y - r > frame.bottom) continue;
      large[i] = shows[i] >= Show.hot ? double.infinity : p.radius * eye.zoom * (shows[i] < .5 ? .45 : 1);
    }
    final room = _most - 3 * model.lineDots;
    for (var small = least; ; small *= 1.4) {
      _shown.clear();
      _corners = 0;
      for (final (i, run) in model.runs.indexed) {
        if (large[run.piece] < small) continue;
        _base[i] = _corners;
        _corners += run.to - run.from;
        _shown.add(i);
      }
      if (_corners <= room) break;
    }

    var lo = 1e9, hi = -1e9;
    for (final at in _shown) {
      final run = model.runs[at], piece = model.pieces[run.piece];
      final table = look.of(run.stuff, shows[run.piece], mood);
      var shift = apart == 0 ? V.zero : (piece.away ?? V.zero) * apart;
      var a = r, b = u, c = n; // the view, turned with the piece
      if (piece.motion case final motion?) {
        final (move, turn) = motion.pose(angle);
        shift += move;
        if (turn != 0) {
          a = r.turned(motion.axis, -turn);
          b = u.turned(motion.axis, -turn);
          c = n.turned(motion.axis, -turn);
          shift += motion.at - motion.at.turned(motion.axis, turn);
        }
      }
      final d = shift - target, ox = d.dot(r), oy = d.dot(u), oz = d.dot(n);
      final ax = a.x, ay = a.y, az = a.z, bx = b.x, by = b.y, bz = b.z, nx = c.x, ny = c.y, nz = c.z;
      for (var i = _base[at], p = run.from * 3, end = run.to * 3; p < end; i++, p += 3) {
        final x = points[p], y = points[p + 1], z = points[p + 2];
        final depth = nx * x + ny * y + nz * z + oz, k = zoom / (Eye.distance - depth);
        _xy[2 * i] = cx + (ax * x + ay * y + az * z + ox) * k;
        _xy[2 * i + 1] = cy - (bx * x + by * y + bz * z + oy) * k;
        _z[i] = depth;
        if (depth < lo) lo = depth;
        if (depth > hi) hi = depth;
        final fx = normals[p], fy = normals[p + 1], fz = normals[p + 2];
        final across = ax * fx + ay * fy + az * fz, high = bx * fx + by * fy + bz * fz;
        // a surface that is seen from behind shows the light of its back
        _colours[i] = nx * fx + ny * fy + nz * fz >= 0 ? table[(high * 31.4 + 32).toInt() << 6 | (across * 31.4 + 32).toInt()] : table[(32 - high * 31.4).toInt() << 6 | (32 - across * 31.4).toInt()];
      }
    }

    // the far side of the body, what is inside from far to near, and the near side of the body
    var out = 0;
    void hull(bool near) {
      for (final at in _shown) {
        final run = model.runs[at], base = _base[at];
        if (!_hollow(run.stuff)) continue;
        for (var t = run.first * 3; t < run.last * 3; t += 3) {
          final a = faces[t] + base, b = faces[t + 1] + base, c = faces[t + 2] + base;
          if (_faces(a, b, c) != near) continue;
          _order[out++] = a;
          _order[out++] = b;
          _order[out++] = c;
        }
      }
    }

    final lines = _lines(eye, look, shows, apart);
    for (final i in lines.$1) {
      _order[out++] = i;
    }
    hull(false);
    var found = 0;
    _starts.fillRange(0, _steps + 1, 0);
    final step = (_steps - 2) / math.max(1e-6, (hi - lo + .2) * 3);
    for (final at in _shown) {
      // a hot piece comes a little to the front, so that nothing that touches it covers it in places
      final run = model.runs[at], base = _base[at], low = (lo - run.lift - (shows[run.piece] >= Show.hot ? .07 : 0)) * 3;
      if (_hollow(run.stuff)) continue;
      for (var t = run.first * 3, end = run.last * 3; t < end; t += 3) {
        final a = faces[t] + base, b = faces[t + 1] + base, c = faces[t + 2] + base;
        if (!_faces(a, b, c)) continue;
        final key = ((_z[a] + _z[b] + _z[c] - low) * step).toInt();
        _found[3 * found] = a;
        _found[3 * found + 1] = b;
        _found[3 * found + 2] = c;
        _keys[found++] = key;
        _starts[key + 1]++;
      }
    }
    for (var i = 0; i < _steps; i++) {
      _starts[i + 1] += _starts[i];
    }
    for (var i = 0; i < found; i++) {
      _sorted[_starts[_keys[i]]++] = 3 * i;
    }
    _inner = out;
    for (var i = 0; i < found; i++) {
      final t = _sorted[i];
      _order[out++] = _found[t];
      _order[out++] = _found[t + 1];
      _order[out++] = _found[t + 2];
    }
    _innerEnd = out;
    hull(true);
    for (final i in lines.$2) {
      _order[out++] = i;
    }
    _drawn = out;
  }

  static bool _hollow(Stuff s) => s == Stuff.shell || s == Stuff.glass;

  bool _faces(int a, int b, int c) {
    final x = _xy[2 * a], y = _xy[2 * a + 1];
    return (_xy[2 * b] - x) * (_xy[2 * c + 1] - y) - (_xy[2 * b + 1] - y) * (_xy[2 * c] - x) < 0;
  }

  /// The edges of the body as thin bands that fade out at their sides, so they need no smoothing.
  (List<int>, List<int>) _lines(Eye eye, CarLook look, List<double> shows, double apart) {
    final far = <int>[], near = <int>[];
    var at = _corners;
    for (final (i, piece) in model.pieces.indexed) {
      if (piece.line.isEmpty) continue;
      final s = shows[i];
      final shift = apart == 0 ? V.zero : (piece.away ?? V.zero) * apart;
      for (final (way, wide) in piece.line) {
        final first = at;
        at += way.length * 3;
        if (s < 0) continue;
        final seen = [for (final p in way) eye.see(p + shift)];
        final half = math.max(.9, wide * .001 * eye.zoom);
        final (bright, rgb) = s >= Show.hot ? (.95, 0xFF7A3C) : (look.dark ? (.62 * s, 0xA6DCFF) : (.5 * s, 0x27405E));
        for (var k = 0; k < seen.length; k++) {
          final (x, y, z) = seen[k];
          final (px, py, _) = seen[math.max(0, k - 1)];
          final (qx, qy, _) = seen[math.min(seen.length - 1, k + 1)];
          var dx = qx - px, dy = qy - py;
          final l = math.sqrt(dx * dx + dy * dy);
          dx = l < 1e-6 ? 0 : dx / l * half;
          dy = l < 1e-6 ? 0 : dy / l * half;
          final v = first + 3 * k;
          _xy
            ..[2 * v] = x - dy
            ..[2 * v + 1] = y + dx
            ..[2 * v + 2] = x
            ..[2 * v + 3] = y
            ..[2 * v + 4] = x + dy
            ..[2 * v + 5] = y - dx;
          // the far side of the car is fainter
          final a = (bright * (z >= 0 ? 1 : math.max(.28, 1 + z * .45)) * 255).round();
          _colours
            ..[v] = rgb
            ..[v + 1] = a << 24 | rgb
            ..[v + 2] = rgb;
          if (k == 0) continue;
          (z >= 0 ? near : far).addAll([v - 3, v - 2, v + 1, v - 3, v + 1, v, v - 2, v - 1, v + 2, v - 2, v + 2, v + 1]);
        }
      }
    }
    return (far, near);
  }

  void paint(ui.Canvas canvas) {
    if (_drawn == 0) return;
    final corners = _corners + 3 * model.lineDots;
    final picture = ui.Vertices.raw(
      ui.VertexMode.triangles,
      Float32List.sublistView(_xy, 0, 2 * corners),
      colors: Int32List.sublistView(_colours, 0, corners),
      indices: Uint16List.sublistView(_order, 0, _drawn),
    );
    canvas.drawVertices(picture, ui.BlendMode.dst, ui.Paint());
    picture.dispose();
  }

  /// The piece at a place on the screen: the nearest one of what was drawn last that [ask] agrees to.
  int? touched(ui.Offset at, bool Function(int piece) ask) {
    double side(int a, int b) => (_xy[2 * b] - _xy[2 * a]) * (at.dy - _xy[2 * a + 1]) - (_xy[2 * b + 1] - _xy[2 * a + 1]) * (at.dx - _xy[2 * a]);
    int? find(int from, int to) {
      for (var t = to - 3; t >= from; t -= 3) {
        final a = _order[t], b = _order[t + 1], c = _order[t + 2];
        if (a >= _corners || side(a, b) > 0 || side(b, c) > 0 || side(c, a) > 0) continue;
        final piece = _pieceOf(a);
        if (ask(piece)) return piece;
      }
      return null;
    }

    return find(_inner, _innerEnd);
  }

  int _pieceOf(int corner) {
    var lo = 0, hi = _shown.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      corner >= _base[_shown[mid]] ? lo = mid : hi = mid - 1;
    }
    return model.runs[_shown[lo]].piece;
  }
}
