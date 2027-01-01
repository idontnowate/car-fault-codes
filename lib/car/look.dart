import 'dart:math' as math;
import 'dart:typed_data';

import 'model.dart';

/// How a piece is drawn. Between [ghost] and [solid] it turns from a shadow of glass into itself.
abstract final class Show {
  static const double none = -1, ghost = 0, solid = 1, hot = 2;
}

/// What the whole picture is about.
enum Mood {
  car,

  /// something glows, and everything else is darker and has less colour
  fault,

  /// one system is lit, and the rest is a faint shadow around it
  system,
}

class _Skin {
  const _Skin(this.r, this.g, this.b, {this.shine = .5, this.gloss = 24, this.alpha = 1, this.rim = .55});
  final double r, g, b, shine, gloss, alpha, rim;
}

const _skins = {
  Stuff.shell: _Skin(.42, .62, .86, alpha: 0, shine: .55, gloss: 40, rim: .9),
  Stuff.glass: _Skin(.30, .52, .74, alpha: 0, shine: .7, gloss: 60, rim: .8),
  Stuff.steel: _Skin(.62, .66, .74, shine: .75, gloss: 34),
  Stuff.alloy: _Skin(.74, .77, .82, shine: .5, gloss: 20),
  Stuff.iron: _Skin(.34, .37, .43, shine: .35, gloss: 16),
  Stuff.dark: _Skin(.17, .19, .23, shine: .4, gloss: 22),
  Stuff.rubber: _Skin(.11, .12, .14, shine: .16, gloss: 9),
  Stuff.seat: _Skin(.24, .25, .31, shine: .12, gloss: 8),
  Stuff.copper: _Skin(.66, .44, .30, shine: .6, gloss: 26),
  Stuff.gold: _Skin(.86, .68, .28, shine: .7, gloss: 30),
  Stuff.red: _Skin(.80, .16, .18, shine: .5, gloss: 26),
  Stuff.blue: _Skin(.20, .46, .86, shine: .5, gloss: 26),
  Stuff.green: _Skin(.16, .62, .46, shine: .45, gloss: 24),
  Stuff.amber: _Skin(.90, .60, .16, shine: .45, gloss: 24),
  Stuff.orange: _Skin(.96, .42, .08, shine: .4, gloss: 20),
  Stuff.lamp: _Skin(.86, .94, 1, shine: .9, gloss: 50),
  Stuff.tail: _Skin(.95, .13, .20, shine: .8, gloss: 40),
  Stuff.white: _Skin(.90, .89, .86, shine: .6, gloss: 40),
  Stuff.paper: _Skin(.86, .74, .52, shine: .10, gloss: 8),
  Stuff.board: _Skin(.07, .36, .24, shine: .35, gloss: 26),
  Stuff.grey: _Skin(.46, .49, .55, shine: .3, gloss: 18),
  Stuff.cut: _Skin(.80, .84, .90, shine: .12, gloss: 10, rim: .15),
};

/// What the light does to a surface, for each of the 64 by 64 directions that it can face. Worked out once.
class _Light {
  _Light._() {
    for (var i = 0; i < _count; i++) {
      var x = ((i & 63) - 31.5) / 31.5, y = ((i >> 6) - 31.5) / 31.5;
      final l = math.sqrt(x * x + y * y);
      if (l > 1) {
        x /= l;
        y /= l;
      }
      final z = math.sqrt(math.max(0.0, 1 - x * x - y * y));
      near[i] = z;
      // a white light from the left above, a violet one from the right, and the sky
      key[i] = math.max(0.0, -.46 * x + .72 * y + .52 * z);
      fill[i] = math.max(0.0, .86 * x - .10 * y + .50 * z);
      sky[i] = .5 + .5 * y;
      half[i] = math.log(math.max(1e-9, -.264 * x + .413 * y + .872 * z));
      side[i] = math.log(math.max(1e-9, 1 - z));
      edge[i] = math.exp(2.4 * side[i]);
    }
  }
  static final it = _Light._();
  static const _count = 64 * 64;

  /// how much a surface looks to the eye, and what it gets from the lights
  final near = Float64List(_count), key = Float64List(_count), fill = Float64List(_count), sky = Float64List(_count);

  /// logarithms, for the powers that make a shine small or an edge thin
  final half = Float64List(_count), side = Float64List(_count);
  final edge = Float64List(_count);
}

/// The light on the model. The colour of a corner is read from a small table by the direction it faces,
/// so the light costs nothing while the car turns.
class CarLook {
  CarLook._(this.dark);

  static final _made = <bool, CarLook>{};
  factory CarLook(bool dark) => _made[dark] ??= CarLook._(dark);

  final bool dark;
  final _tables = <int, Int32List>{};
  static const _levels = 6;

  /// 64 by 64 colours: across from left to right, and down from below to above.
  Int32List of(Stuff stuff, double show, [Mood mood = Mood.car]) => show >= Show.hot ? _at(stuff, _levels + 1, Mood.car) : _at(stuff, (show < 0 ? 0 : (show > 1 ? 1 : show) * _levels).round(), mood);

  Int32List _at(Stuff stuff, int level, Mood mood) => _tables[(stuff.index * (_levels + 2) + level) * Mood.values.length + mood.index] ??= _table(stuff, level, mood);

  Int32List _table(Stuff stuff, int level, Mood mood) {
    final skin = _skins[stuff]!, hollow = skin.alpha == 0, out = Int32List(_Light._count);
    if (mood != Mood.car) {
      final usual = _at(stuff, level, Mood.car);
      for (var i = 0; i < out.length; i++) {
        final c = usual[i];
        out[i] = mood == Mood.fault ? _dull(c) : (hollow ? c : _lit(c, level / _levels));
      }
    } else if (!hollow && level > 0 && level < _levels) {
      // on the way from a shadow to itself
      final from = _at(stuff, 0, mood), to = _at(stuff, _levels, mood), t = level / _levels;
      int part(int a, int b, int shift) => ((a >>> shift & 255) * (1 - t) + (b >>> shift & 255) * t).round() << shift;
      for (var i = 0; i < out.length; i++) {
        final a = from[i], b = to[i];
        out[i] = part(a, b, 24) | part(a, b, 16) | part(a, b, 8) | part(a, b, 0);
      }
    } else {
      for (var i = 0; i < out.length; i++) {
        out[i] = _colour(skin, level > _levels ? null : level / _levels, i);
      }
    }
    return out;
  }

  int _colour(_Skin s, double? show, int i) {
    final l = _Light.it, key = l.key[i], fill = l.fill[i], sky = l.sky[i], edge = l.edge[i];
    final shine = math.exp(l.half[i] * s.gloss) * s.shine;
    double side(double power) => math.exp(l.side[i] * power);
    final hollow = s.alpha == 0; // the body of the car
    if (show == null) {
      final light = dark ? 1.0 : .82;
      return _argb(
        hollow ? .34 + .5 * edge : 1,
        .90 + .10 * l.near[i],
        (.20 + .34 * key + .30 * shine + .30 * edge) * light,
        (.12 + .10 * key + .30 * shine + .16 * edge) * light,
      );
    }
    if (hollow) {
      if (dark) return _argb((.030 + .50 * side(2.0) + .5 * shine) * show, .30 + .5 * edge + shine, .60 + .36 * edge + shine, .92 + .1 * edge + shine);
      return shine > .12 ? _argb((.045 + .46 * side(1.9)) * show, 1, 1, 1) : _argb((.045 + .46 * side(1.9)) * show, .20, .34, .52);
    }
    if (show == 0) {
      if (dark) return _argb(.045 + .085 * key + .42 * side(1.8) + .22 * shine, .22 + .35 * s.r + .35 * edge, .42 + .25 * s.g + .35 * edge, .66 + .15 * s.b + .30 * edge);
      return _argb(.07 + .06 * (1 - key) + .40 * side(1.7), .26 + .2 * s.r, .36 + .2 * s.g, .50 + .2 * s.b);
    }
    if (dark) {
      return _argb(
        1,
        s.r * (.10 + .10 * sky + .86 * key + .16 * fill) + .10 * fill * .55 + shine + s.rim * edge * .42,
        s.g * (.11 + .12 * sky + .88 * key + .10 * fill) + .03 * fill + shine + s.rim * edge * .74,
        s.b * (.14 + .16 * sky + .90 * key + .22 * fill) + .20 * fill * .7 + shine + s.rim * edge * .95,
      );
    }
    final light = .46 + .16 * sky + .52 * key;
    return _argb(1, s.r * light + .10 + shine * .8 - edge * .20, s.g * light + .11 + shine * .8 - edge * .17, s.b * light + .13 + shine * .8 - edge * .12);
  }

  /// Less colour and less light, so that something else can stand out.
  int _dull(int c) {
    final a = c >>> 24, r = c >> 16 & 255, g = c >> 8 & 255, b = c & 255, grey = .30 * r + .55 * g + .15 * b;
    int part(int v, double tint) => _byte((dark ? (v * .42 + grey * .58) * .60 * tint : 255 - (255 - (v * .40 + grey * .60)) * .62) / 255);
    return a << 24 | part(r, .86) << 16 | part(g, .98) << 8 | part(b, 1.18);
  }

  /// A piece of the system in view stands out, a shadow is fainter than usual.
  int _lit(int c, double show) {
    final lift = (dark ? .16 : .04) * show;
    int part(int v) => (v + (255 - v) * lift).round();
    return ((c >>> 24) * (.36 + .64 * show)).round() << 24 | part(c >> 16 & 255) << 16 | part(c >> 8 & 255) << 8 | part(c & 255);
  }

  static int _byte(double v) => v <= 0 ? 0 : (v >= 1 ? 255 : (v * 255 + .5).toInt());
  static int _argb(double a, double r, double g, double b) => _byte(a) << 24 | _byte(r) << 16 | _byte(g) << 8 | _byte(b);
}
