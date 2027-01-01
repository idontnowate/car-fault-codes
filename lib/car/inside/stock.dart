import 'dart:math' as math;

import 'work.dart';

/// Things that many parts have: plugs with their cable, boards with chips, bolts and bearings.
extension Stock on Work {
  /// The plug of a part: a collar with pins on the piece [on], and a little way off its counterpart on the cable.
  /// [at] is the foot of the collar, [out] the way it looks. [wiring] tells what the wires are for.
  void plug(V at, V out, {required String on, required String wiring, V up = V.up, int pins = 2, double size = 1, V? fall, Stuff collar = dark, List<Stuff>? colours}) {
    final z = out.unit, x = up.cross(z).unit, y = z.cross(x), axes = (x, y, z), k = size;
    final rows = pins > 5 ? 2 : 1, columns = (pins / rows).ceil(), w = (4.6 + columns * 4.0) * k, h = (rows == 1 ? 9.0 : 13.0) * k, deep = 12 * k, wall = 1.15 * k;
    V p(double a, double b, double c) => at + x * a + y * b + z * c;
    (double, double) pin(int i) => (((i % columns) - (columns - 1) / 2) * 4.0 * k, rows == 1 ? 0 : (i < columns ? 2.6 : -2.6) * k);
    final body = this[on];
    body
      ..box(collar, p(0, 0, 1.2 * k), V(w, h, 2.4 * k), axes: axes)
      ..box(collar, p(0, h / 2 - wall / 2, deep / 2), V(w, wall, deep), axes: axes)
      ..box(collar, p(0, -h / 2 + wall / 2, deep / 2), V(w, wall, deep), axes: axes)
      ..box(collar, p(w / 2 - wall / 2, 0, deep / 2), V(wall, h, deep), axes: axes)
      ..box(collar, p(-w / 2 + wall / 2, 0, deep / 2), V(wall, h, deep), axes: axes)
      ..box(collar, p(0, h / 2 + .8 * k, deep * .62), V(w * .34, 1.6 * k, 3.4 * k), axes: axes, cut: .5 * k); // the nose that the lock snaps over
    final blades = this('pins', 'سنون الفيشة', 'تلامس سنون فيشة الأسلاك وتدخّل الكهرباء والإشارة للقطعة.', 'تخضر من الماي أو تنعوج أو ترتخي، فتنقطع الإشارة وترجع وحدها.', Role.pins, on: on);
    for (var i = 0; i < pins; i++) {
      final (a, b) = pin(i);
      blades.box(gold, p(a, b, deep * .40), V(1.5 * k, .75 * k, deep * .74), axes: axes, cut: .25 * k);
    }
    // the counterpart
    final off = deep + 6 * k, long = 12 * k, iw = w - 2.8 * k, ih = h - 2.8 * k;
    final plug = this('plug', 'فيشة الأسلاك', 'تركب على القطعة وتقفل بلسان، وبيها جلدة تمنع الماي.', 'لسانها ينكسر فترتخي من الاهتزاز، أو الماي يدخلها ويخضّر النحاس.', Role.plug, away: z * (18 * k));
    plug
      ..box(grey, p(0, 0, off + long * .36), V(iw, ih, long * .72), axes: axes)
      ..box(orange, p(0, 0, off + long * .60), V(iw + 1.0 * k, ih + 1.0 * k, 1.5 * k), axes: axes, cut: .5 * k)
      ..box(grey, p(0, 0, off + long * .86), V(w, h, long * .30), axes: axes)
      ..box(grey, p(0, h / 2 + .9 * k, off + long * .46), V(w * .42, 1.1 * k, long * .98), axes: axes, cut: .4 * k); // the lock
    for (var i = 0; i < pins; i++) {
      final (a, b) = pin(i);
      plug.box(Stuff.dark, p(a, b, off - .05), V(2.3 * k, 1.7 * k, .8 * k), axes: axes, cut: .1, lift: .5);
    }
    final kinds = colours ?? const [Stuff.red, Stuff.dark, Stuff.blue, Stuff.amber, Stuff.green, Stuff.white, Stuff.orange, Stuff.grey, Stuff.paper, Stuff.copper];
    final wires = this('wires', 'الأسلاك', wiring, 'ينقطع من داخل أو ينجرح ويلامس الحديد، وأكثر مكان قريب من الفيشة.', Role.wire, away: z * (18 * k));
    final drop = (fall ?? V.up * -1).unit, end = off + long;
    List<V> run(double a, double b) => [p(a, b, end - 1), p(a, b, end + 3 * k), p(a * 1.1, b * 1.05, end + 6.5 * k) + drop * (4 * k), p(a * 1.25, b * 1.2, end + 7.5 * k) + drop * (15 * k)];
    for (var i = 0; i < pins; i++) {
      final (a, b) = pin(i);
      final way = run(a, b);
      wires
        ..pipe(kinds[i % kinds.length], way, 1.05 * k, sides: 8, steps: 12)
        ..rod(copper, way.last, way.last + (way.last - way[2]).unit * (3.2 * k), .6 * k, sides: 7, cut: 0);
    }
    ways['wire'] = [[run(0, 0).last, run(0, 0)[2], p(0, 0, end), p(0, 0, 0)]];
  }

  /// The cable of a part that gets hot: from the part at [from], where it leaves along [out], to its plug at [to], which looks along [way].
  Made cable(V from, V out, V to, V way, {required String wiring, int pins = 2, double r = 2.4, double size = .9, V up = V.up, V? fall, String name = 'الكيبل'}) {
    final l = (to - from).length * .4;
    final m = this('cable', name, 'يبعد الفيشة عن الحرارة والحركة.', 'يلامس شي حار ويذوب، أو ينسحب من الاهتزاز وينقطع من داخل.', Role.wire)..pipe(rubber, [from, from + out.unit * (l * .5), from + out.unit * l, to - way.unit * l, to - way.unit * (l * .4), to], r, sides: 9, steps: 24);
    plug(to, way, on: 'cable', wiring: wiring, pins: pins, size: size, up: up, fall: fall);
    return m;
  }

  /// A circuit board with [chips] as (across, along, size) and small things around them. [x] and [y] are the directions of its sides.
  void circuit(Made m, V centre, V x, V y, double wide, double high, {List<(double, double, double)> chips = const [], int seed = 1, double thick = 1.4, Stuff sheet = board}) {
    final a = x.unit, b = y.unit, n = a.cross(b), axes = (a, b, n), dice = math.Random(seed);
    m.box(sheet, centre, V(wide, high, thick), axes: axes, cut: .15);
    V on(double u, double v, [double up = 0]) => centre + a * u + b * v + n * (thick / 2 + up);
    for (final (u, v, s) in chips) {
      chip(m, on(u, v), a, b, s);
    }
    bool free(double u, double v, double r) => chips.every((c) => (c.$1 - u).abs() > c.$3 * .72 + r || (c.$2 - v).abs() > c.$3 * .72 + r);
    for (var i = 0; i < wide * high / 18 && i < 60; i++) {
      final u = (dice.nextDouble() - .5) * (wide - 3), v = (dice.nextDouble() - .5) * (high - 3);
      if (!free(u, v, 1)) continue;
      final across = dice.nextBool();
      m.box([Stuff.amber, Stuff.dark, Stuff.steel, Stuff.paper][dice.nextInt(4)], on(u, v, .35), across ? const V(1.7, .9, .8) : const V(.9, 1.7, .8), axes: axes, cut: 0, lift: .6);
    }
    // copper ways between the chips
    for (final (u, v, s) in chips) {
      for (var i = -1; i <= 1; i++) {
        m.box(gold, on(u + s * .5 + 2.6, v + i * s * .22, .03), V(3.4, .32, .06), axes: axes, cut: 0, lift: .3);
      }
    }
  }

  /// A chip with its legs, standing on [at].
  void chip(Made m, V at, V x, V y, double size, {double? long, Stuff body = dark}) {
    final a = x.unit, b = y.unit, n = a.cross(b), axes = (a, b, n), l = long ?? size, tall = math.min(1.6, size * .22), legs = (l / 1.5).floor().clamp(2, 12);
    m.box(body, at + n * (tall / 2 + .25), V(size, l, tall), axes: axes, cut: .15, lift: .4);
    m.box(grey, at + a * (-size * .32) + b * (l * .34) + n * (tall + .27), const V(.7, .7, .06), axes: axes, cut: 0, lift: .9); // the dot at leg one
    for (var i = 0; i < legs; i++) {
      final v = ((i + .5) / legs - .5) * l * .9;
      for (final s in [-1, 1]) {
        m.box(steel, at + a * (s * (size / 2 + .45)) + b * v + n * .3, V(1.1, l / legs * .42, .35), axes: axes, cut: 0, lift: .5);
      }
    }
  }

  /// A bolt whose head stands on [at] and whose thread goes [long] the other way.
  void bolt(Made m, V at, V out, double r, double long, {Stuff stuff = steel}) {
    final d = out.unit, n = (long / (r * .45)).round().clamp(4, 26);
    m.nut(stuff, 0, r * 1.25, r * 1.9, at: at, axis: d);
    m.turn(stuff, [(-long, 0), (-long, r * .7), for (var i = 0; i < n; i++) ...[(-long + long * (i + .25) / n, r), (-long + long * (i + .75) / n, r * .82)], (0, r * .82), (0, 0)], at: at, axis: d, sides: 14, soft: 0, whole: true);
  }

  /// A thread as an outline, to be put between two heights of a longer one.
  static List<(double, double)> thread(double low, double high, double r, double step) => [
        for (var i = 0, n = ((high - low) / step).round(); i < n; i++) ...[(low + (high - low) * (i + .22) / n, r - step * .5), (low + (high - low) * (i + .72) / n, r)],
      ];

  /// A ball bearing: two rings, and balls in a cage between them. Its outer ring is cut open with the piece.
  void bearing(Made m, V at, V along, double inner, double outer, double wide, {int balls = 9}) {
    final (_, u, w) = around(along);
    final wall = (outer - inner) * .24, mid = (inner + outer) / 2, r = (outer - inner) * .235;
    m
      ..ring(steel, -wide / 2, wide / 2, outer - wall, outer, at: at, axis: along, soft: wide * .06)
      ..ring(steel, -wide / 2, wide / 2, inner, inner + wall, at: at, axis: along, soft: wide * .06, whole: true)
      ..ring(gold, -wide * .10, wide * .10, mid - r * .5, mid + r * .5, at: at, axis: along, soft: 0, whole: true);
    for (var i = 0; i < balls; i++) {
      final t = 2 * math.pi * i / balls;
      m.ball(lamp, at + (u * math.cos(t) + w * math.sin(t)) * mid, r, sides: 10);
    }
  }

  // ---- pieces that many parts have, with their usual words

  /// A coil on its bobbin around the line of the work.
  Made coil(double low, double high, double inner, double outer, {String id = 'coil', String name = 'ملف النحاس', String? job, String? trouble, int turns = 14, int layers = 4, double cut = 104, V? at, V? axis, V? away, Stuff bobbin = grey}) {
    final m = this(id, name, job ?? 'مئات اللفات من سلك رفيع. يمر بيها التيار فتصير مغناطيس يحرّك القلب.', trouble ?? 'السلك ينقطع أو يصير بيه تماس من الحرارة، فمقاومته تطلع غلط.', Role.coil, cut: cut, away: away);
    final edge = (high - low) * .055 + .5;
    return m
      ..winding(low + edge, high - edge, inner + (outer - inner) * .18, outer * .985, turns: turns, layers: layers, at: at, axis: axis)
      ..turn(bobbin, [(low, inner), (low, outer), (low + edge * .85, outer), (low + edge * .85, inner + (outer - inner) * .16), (high - edge * .85, inner + (outer - inner) * .16), (high - edge * .85, outer), (high, outer), (high, inner)], at: at, axis: axis, soft: edge * .12);
  }

  Made coiled(V a, V b, double radius, double wire, {String id = 'spring', String name = 'السبرنگ', required String job, String trouble = 'يضعف أو ينكسر وية السنين.', double turns = 6, Stuff stuff = steel, V? away}) =>
      this(id, name, job, trouble, Role.spring, away: away)..spring(stuff, a, b, radius, wire, turns: turns);

  Made oring(String id, double high, double radius, double r, {String name = 'الجلدة', required String job, String trouble = 'تيبس وتتشقق من الحرارة، فيبدي التسريب.', double cut = 100, V? at, V? axis, V? away, Stuff stuff = rubber}) =>
      this(id, name, job, trouble, Role.seal, cut: cut, away: away)..seal(high, radius, r, at: at, axis: axis, stuff: stuff);

  /// A small electric motor with magnets and brushes, [long] along [along] from its closed end at [at].
  /// Its shaft looks out by [shaft] at the other end.
  void motor(V at, V along, double r, double long, {double cut = 140, double shaft = 10, double speed = 3, double thin = .09, String turns = 'التروس', V? away, String name = 'الموتور'}) {
    final (d, u, w) = around(along);
    final t = math.max(.6, r * .055);
    V p(double h, double a, double out) => at + d * h + (u * math.cos(a) + w * math.sin(a)) * out;
    this('can', 'غلاف $name', 'حديد يلم الموتور ويكمل طريق المغناطيسية.', 'يصدي إذا دخله ماي.', Role.body, cut: cut, away: away)
      ..turn(steel, [(0, r * .28), (0, r), (long, r), (long, r - t), (t, r - t), (t, r * .28)], at: at, axis: along, sides: 40)
      ..ring(steel, long - t, long, r * .24, r - t, at: at, axis: along, sides: 40)
      ..ring(steel, long, long + r * .16, r * .16, r * .36, at: at, axis: along);
    final magnets = this('magnets', 'المغناطيس الثابت', 'مغناطيسين دائميين يدفعون العضو الدوّار.', 'ينفصل أو ينكسر من ضربة، فيصير صوت ويضعف العزم.', Role.magnet, on: 'can');
    final (from, to) = this['can'].gap(along);
    final middle = (from + to) / 2 * 180 / math.pi + 180;
    magnets
      ..arc(iron, long * .22, long * .84, r * .74, r - t * 1.3, middle - 128, middle - 14, at: at, axis: along)
      ..arc(iron, long * .22, long * .84, r * .74, r - t * 1.3, middle + 14, middle + 128, at: at, axis: along);
    final turn = Spin(at, d, speed), rotor = this('armature', 'العضو الدوّار وملفاته', 'ملفات نحاس على حديد. يمر بيها التيار فتندار وتدوّر $turns.', 'ملف ينحرق أو يصير بيه تماس، فالموتور يسحب تيار عالي أو يوقف.', Role.coil, motion: turn, away: away == null ? null : away + d * (long * 1.15));
    final low = long * .28, high = long * .76, core = r * .66;
    for (var i = 0; i < 4; i++) {
      final a = low + (high - low) * (i + .5) / 4;
      rotor.gear(i.isEven ? iron : steel, at + d * a, d, core, (high - low) / 4.1, 9, deep: .30);
    }
    for (var i = 0; i < 9; i++) {
      final a = 2 * math.pi * (i + .5) / 9;
      rotor.rod(copper, p(low - 1, a, core * .80), p(high + 1, a, core * .80), core * .12, sides: 6, cut: 0);
    }
    for (final (h, s) in [(low, -1.0), (high, 1.0)]) {
      rotor.turn(copper, [(h, 0), (h, core * .90), (h + s * r * .16, core * .80), (h + s * r * .24, core * .45), (h + s * r * .24, 0)], at: at, axis: along, sides: 27, soft: r * .06);
    }
    rotor
      ..rod(steel, at + d * (t * 1.5), at + d * (long + shaft), math.max(.8, r * thin), sides: 12)
      ..gear(copper, at + d * (long * .125), d, r * .30, long * .13, 14, deep: .10);
    final brushes = this('brushes', 'الفحمات', 'قطعتين كربون يوصلون الكهرباء للعضو وهو يندار، وسبرنگ يكبسهن عليه.', 'تخلص وية العمر، فالموتور يوقف ويشتغل من تدگ عليه.', Role.contact, on: 'can');
    for (final a in [math.atan2(Work.eye.dot(w), Work.eye.dot(u)) + 1.1, math.atan2(Work.eye.dot(w), Work.eye.dot(u)) + 1.1 + math.pi]) {
      final out = u * math.cos(a) + w * math.sin(a), side = d.cross(out);
      brushes
        ..box(dark, p(long * .125, a, r * .44), V(r * .26, long * .09, r * .16), axes: (out, d, side))
        ..spring(steel, p(long * .125, a, r * .57), p(long * .125, a, r * .86), r * .06, r * .016, turns: 5)
        ..pipe(copper, [p(long * .14, a, r * .50), p(long * .20, a + .2, r * .60), p(long * .16, a + .35, r * .80)], r * .022, sides: 5, steps: 6);
    }
  }

  /// The electric half of a valve between the heights [low] and [high]: coil, iron around it, fixed core, moving core and the
  /// spring between them. The moving core goes up by [stroke].
  void solenoid(double low, double high, double r, {required String moves, String? stuck, String back = 'يرجّع القلب لمكانه أول ما تنقطع الكهرباء.', double stroke = 2.4, double speed = 1, double late = 0, bool hard = true, double cut = 116, double foot = 0, V? away}) {
    final t = r * .11, b = r * .36, m = low + (high - low) * .60, up = axis.unit;
    this('frame', 'الغلاف المغناطيسي', 'حديد يلم المغناطيسية حوالين الملف حتى تجر القلب بقوة.', 'يصدي إذا دخله ماي، والقلب يثقل.', Role.body, cut: cut + 8, away: away)
        .turn(steel, [(low, b * 1.12), (low, r), (high, r), (high, b * 1.12), (high - t, b * 1.12), (high - t, r - t), (low + t, r - t), (low + t, b * 1.12)], sides: 40, soft: t * .25);
    coil(low + t * 1.1, high - t * 1.1, b * 1.16, r - t * 1.15, cut: cut, away: away);
    this('core', 'القلب الثابت', 'يصير مغناطيس وية الكهرباء ويجر القلب المتحرك.', 'نادراً يخرب.', Role.magnet, cut: cut, away: away)
        .turn(iron, [(m, b * .52), (m, b), (high + t * .6, b), (high + t * .6, 0), (m + (high - m) * .5, 0), (m + (high - m) * .5, b * .52)], soft: t * .2);
    this('plunger', 'القلب المتحرك', moves, stuck ?? 'يعلگ من الوسخ أو البرادة، فالصمام يبقى مفتوح أو مسدود.', Role.move, cut: cut, motion: Slide(up, stroke, speed: speed, late: late, hard: hard), away: away)
        .turn(iron, [(low - foot, 0), (low - foot, b * .95), (m - stroke * 1.08, b * .95), (m - stroke * 1.08, b * .52), (low + (m - low) * .55, b * .52), (low + (m - low) * .55, 0)], soft: t * .2);
    coiled(at + up * (low + (m - low) * .56), at + up * (m + (high - m) * .49), b * .36, b * .085, job: back, turns: 9, away: away);
  }

  /// The metal foot of a sensor that is screwed in: a thread from [low] to [high] with radius [r], a hexagon above it, and a
  /// hole of [bore] through it.
  Made screwed(double low, double high, double r, double bore, {String id = 'shell', String name = 'الجسم المسنّن', String job = 'ينفتل بمكانه ويحمي اللي بداخله.', String trouble = 'سنونه تتلف من الشد الزايد.', Stuff stuff = steel, double hex = 1.62, double tall = 7, double bottom = 0, double cut = 104, V? away}) =>
      this(id, name, job, trouble, Role.body, cut: cut, away: away)
        ..turn(stuff, [(low, bore), (low, r * .84), ...Stock.thread(low + r * .1, high - r * .2, r, r * .24), (high - r * .1, r * .84), (high, r * hex * .98), (high + r * .22, r * hex * .98), (high + r * .22, bore)], soft: 0, sides: 32)
        ..nut(stuff, high + r * .22, high + r * .22 + tall, r * hex, hole: bore);

  /// A small round board, standing on the line of the work.
  Made disc(String id, double high, double r, {required String name, required String job, String trouble = 'لحام ينكسر من الاهتزاز أو رطوبة تاكل خطوطه.', double chip = 5, V? away}) {
    final m = this(id, name, job, trouble, Role.chip, away: away), up = axis.unit;
    final (_, u, w) = around(axis);
    m.disc(board, high, high + 1.2, r, sides: 30, soft: .1);
    this.chip(m, at + up * (high + 1.2), u, w, chip);
    for (var i = 0; i < 6; i++) {
      final a = 2 * math.pi * i / 6 + .5;
      m.box([amber, steel, dark][i % 3], at + up * (high + 1.6) + (u * math.cos(a) + w * math.sin(a)) * (r * .80), const V(1.5, .8, 1), axes: (w * math.cos(a) - u * math.sin(a), up, u * math.cos(a) + w * math.sin(a)), cut: 0, lift: .5);
    }
    return m;
  }

  /// A wheel on a shaft whose teeth are bitten by a worm.
  void worm(Made m, V a, V b, double r, {Stuff stuff = steel}) => m.thread(stuff, a, b, r, r * .9);
}
