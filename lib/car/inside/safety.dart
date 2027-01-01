import 'dart:math' as math;

import 'stock.dart';
import 'work.dart';

/// What protects the people in the car.
final safetyParts = [
  const Inside(
    'airbag', 'وسادة الإيرباگ', _airbag,
    works: 'حساس التصادم يخبر الكمبيوتر، فيمر تيار صغير بسلك الإشعال. الحبات تحترق وتطلع غاز يمر من الفلتر وينفخ الكيس بحوالي 30 ملي ثانية، أسرع من رمشة العين.',
    checks: [
      'لا تقيسه بالأوميتر أبداً، ممكن ينفجر. الفحص بمقاومة بديلة 2 أوم تقريباً.',
      'افصل البطارية وانتظر 10 دقايق قبل أي شغل.',
      'أغلب الأعطال من الفيشة الصفرا أو شريط المقود، مو من الوسادة.',
      'ينحط على الأرض ووجهه لفوق. والمستعمل ما يتصلّح.',
    ],
  ),
  const Inside(
    'belt', 'حزام الأمان وشدّاده', _belt,
    works: 'بالحادث شعلة صغيرة تطلّع غاز يدفع كرات، والكرات تلف البكرة فينشد الحزام على جسمك قبل ما تتحرك. وبعدها عمود الالتواء يرخي شوية حتى ما يأذي صدرك.',
    checks: [
      'اسحبه بسرعة: لازم يقفل.',
      'ما يرجع زين؟ نظّف الحزام وحلقته أول شي.',
      'الشدّاد اللي اشتغل مرة لازم ينبدل كله.',
      'لا تقيس مقاومته بالأوميتر، نفس كلام الإيرباگ.',
    ],
  ),
  const Inside(
    'occupant', 'حساس الجالس بالكرسي', _occupant,
    works: 'شبكة رفيعة تحت جلد الكرسي تحس بالوزن وتوزيعه. الكمبيوتر يقرر: شخص جبير يشغّل الإيرباگ، طفل أو كرسي فارغ يطفيه.',
    checks: [
      'شوف لمبة PASSENGER AIRBAG OFF: تنطفي من يجلس شخص جبير.',
      'فرّغ الكرسي وسوّي عيار الصفر بجهاز الفحص.',
      'شيّك الفيشات الصفرا تحت الكرسي، تنسحب من تحريكه.',
      'غطاء كرسي إضافي أو ماي مكبوب يخربط القراءة.',
    ],
  ),
  const Inside(
    'airbag_ecu', 'كمبيوتر الإيرباگ', _airbagComputer,
    works: 'يقرا حساسات التصادم آلاف المرات بالثانية. ما يشغّل شي إلا إذا حساسين اثنين يتفقون. ومكثفاته تخزن كهرباء تكفيه حتى لو انقطعت البطارية بالحادث.',
    checks: [
      'بعد أي حادث يخزن كود ما ينمسح، وأغلب الشركات تطلب تبديله.',
      'شيّك التأريض: براغيه لازم مشدودة ونظيفة.',
      'مكانه تحت الكونسول، الماي والعصير يوصله.',
      'ما يتبدل بمستعمل بدون برمجة.',
    ],
  ),
];

void _airbag(Work k) {
  final dice = math.Random(5);
  k.grain = .22;
  k('plate', 'إطار التثبيت', 'يثبت الوسادة بالمقود.', 'مشابكه ترتخي فتسمع خشخشة.', Role.friction, cut: 136).turn(steel, const [(-3, 38), (-3, 78), (0, 78), (0, 38)], sides: 48, soft: .4);
  for (var i = 0; i < 4; i++) {
    final a = i * math.pi / 2 + .5;
    k['plate'].rod(steel, V(66 * math.cos(a), -3, 66 * math.sin(a)), V(66 * math.cos(a), -20, 66 * math.sin(a)), 3);
  }
  k('can', 'علبة مولّد الغاز', 'فولاذ يتحمّل ضغط الانفجار.', 'تصدي من رطوبة، وأكو استدعاءات عالمية لأنواع منها.', Role.body, cut: 130)
    ..turn(steel, const [(-34, 7), (-34, 30), (-30, 35), (6, 35), (15, 28), (15, 0), (12.4, 0), (12.4, 26.6), (5, 32.4), (-29, 32.4), (-31.6, 29), (-31.6, 7)], sides: 48, soft: .6)
    ..holes(const [2], 35.1, 2.6, 18);
  k('squib', 'الشعلة', 'تيار حوالي 1.2 أمبير يشعّلها.', 'مقاومتها تتغيّر من فيشة وسخة، فتطلع لمبة الإيرباگ.', Role.coil, cut: 0)
    ..rod(gold, V.up * -40, V.up * -26, 7, sides: 24)
    ..rod(steel, V.up * -26, V.up * -23, 5.4, sides: 20);
  k('bridge', 'سلك الإشعال', 'أرفع من الشعرة، يحمى بلحظة ويشعّل المادة اللي حواليه.', 'ينقطع فيطلع كود دائرة مفتوحة.', Role.heater)
    ..rod(gold, const V(-2.6, -23, 0), const V(-2.6, -19, 0), .7)
    ..rod(gold, const V(2.6, -23, 0), const V(2.6, -19, 0), .7)
    ..pipe(orange, const [V(-2.6, -19, 0), V(-1.4, -17, 0), V(0, -19, 0), V(1.4, -17, 0), V(2.6, -19, 0)], .4, sides: 6, steps: 16);
  k('cup', 'كبسولة البداية', 'بيها مادة سريعة تشعّل الحبات كلها سوية.', 'نادراً تخرب.', Role.contact, cut: 126)
    ..turn(alloy, const [(-26, 9), (-26, 10.4), (6, 10.4), (6, 0), (4.8, 0), (4.8, 9)], soft: .3, sides: 28)
    ..holes(const [-16, -8, 0], 10.5, 1.6, 8);
  final starters = k('starter', 'حبيبات البداية', 'أول شي يشتعل.', 'تترطب مع السنين.', Role.pins);
  for (var i = 0; i < 30; i++) {
    final a = dice.nextDouble() * 6.28, r = 7.6 * math.sqrt(dice.nextDouble());
    starters.ball(orange, V(r * math.cos(a), -14 + dice.nextDouble() * 15, r * math.sin(a)), 1.5, sides: 5);
  }
  final pellets = k('pellets', 'حبات الوقود', 'تحترق وتطلع نيتروجين ينفخ الكيس.', 'تتفتت من حرارة ورطوبة سنين.', Role.passage);
  for (var i = 0; i < 110; i++) {
    final a = .3 + dice.nextDouble() * 5.9, r = 13 + 9.6 * dice.nextDouble(), at = V(r * math.cos(a), -28 + dice.nextDouble() * 33, r * math.sin(a));
    final lean = V(dice.nextDouble() - .5, 1, dice.nextDouble() - .5).unit;
    pellets.rod(white, at, at + lean * 2.6, 2.8, sides: 7, cut: 0);
  }
  k('filter', 'الفلتر الحديد', 'يبرّد الغاز ويمسك الشظايا الحارة.', 'ما يتصلّح.', Role.filter, cut: 128).ring(grey, -30, 8, 25.6, 30.4, sides: 44, soft: .4);
  for (var i = 0; i < 12; i++) {
    k['filter'].seal(-28.4 + i * 3.1, 30.4, .8, stuff: steel, sides: 40);
  }
  k('bag', 'الكيس المطوي', 'قماش نايلون مطوي بترتيب، حجمه 50 إلى 60 لتر من ينفتح.', 'ينتهي إذا انفتح مرة، لا تطويه وترجعه.', Role.seal, cut: 132);
  for (var i = 0; i < 8; i++) {
    k['bag'].ring(white, 18.6 + i * 4.4, 21.8 + i * 4.4, i.isEven ? 6 : 14, (i.isEven ? 72 : 68) - i * i * .16, sides: 50, soft: 1.4);
  }
  k('cover', 'الغطاء', 'بيه خط ضعيف من داخل ينشق منه الكيس.', 'لا تلصق عليه شي ولا تصبغه.', Role.move, cut: 132)
    ..turn(dark, const [(1, 80), (40, 80), (56, 62), (61, 0), (57.6, 0), (53, 59), (38, 76.6), (1, 76.6)], sides: 52, soft: 1.6)
    ..box(red, const V(-22, 58.2, 0), const V(26, .8, 1), cut: 0);
  final horn = k('horn', 'تماسات الهورن', 'الوسادة تنزل من تضغط فيشتغل الهورن.', 'تتوسخ فالهورن يشتغل بمكان ومكان لا.', Role.spring);
  for (var i = 0; i < 4; i++) {
    final a = i * math.pi / 2 + 1.2, at = V(68 * math.cos(a), -4, 68 * math.sin(a));
    horn
      ..spring(steel, at - V.up * 18, at, 4.4, .9, turns: 5)
      ..rod(gold, at - V.up * 21, at - V.up * 18, 5, sides: 16);
  }
  k('short', 'جسر الأمان', 'يوصّل السلكين ببعض أول ما تفتح الفيشة، حتى ما تنفجر من كهرباء ساكنة.', 'ينعوج من فك وتركيب، فاللمبة تبقى شغّالة.', Role.wire)
    .leaf(gold, [for (final z in const [-3.0, 3.0]) [V(16, -45, z), V(22, -48, z), V(27, -45, z), V(31, -46, z)]], .6);
  k.plug(const V(9, -39, 0), V.right, on: 'squib', wiring: 'سلكين صفر، وكل فيشات الإيرباگ بالسيارة صفرا.', collar: amber, colours: const [amber, amber], up: V.up * -1, fall: V.up * -1);
  for (final (id, x, y, z) in const [('cover', 0.0, 78.0, 0.0), ('bag', 0.0, 44.0, 0.0), ('plate', 0.0, 14.0, 0.0), ('can', 0.0, 0.0, 0.0), ('filter', -72.0, -8.0, 20.0), ('pellets', 74.0, -8.0, -20.0), ('cup', 0.0, -44.0, 0.0), ('starter', 40.0, -52.0, 0.0), ('bridge', 0.0, -62.0, 0.0), ('squib', 0.0, -72.0, 0.0), ('horn', 0.0, 0.0, 0.0), ('short', 30.0, -72.0, 0.0), ('plug', 0.0, -72.0, 16.0), ('wires', 0.0, -72.0, 16.0)]) {
    k[id].piece.away = V(x, y, z);
  }
  k.way('gas', const [V(0, -16, 0), V(10, -8, 8), V(20, -4, 14), V(26, 0, 20), V(33, 6, 26), V(30, 26, 26), V(16, 40, 20), V(30, 52, 24)]);
}

void _belt(Work k) {
  const s = Work.side, d = Work.near;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  k.axis = s;
  final turn = const Spin(V.zero, s, .8);
  k('frame', 'الهيكل', 'فولاذ يتحمّل أكثر من طن.', 'ينعوج بالحادث ولازم ينبدل.', Role.body)
    ..box(iron, p(-34, 0, -4), const V(3, 84, 66), axes: (s, V.up, d), cut: 1)
    ..box(iron, p(34, 0, -4), const V(3, 84, 66), axes: (s, V.up, d), cut: 1)
    ..box(iron, p(0, 0, -36), const V(70, 84, 3), axes: (s, V.up, d), cut: 1);
  k('spool', 'البكرة', 'الحزام يلتف عليها.', 'تتوسخ فيرجع الحزام ببطء.', Role.gear, cut: 116, motion: turn)
    ..ring(alloy, -30, 30, 7, 13, soft: .6, whole: true)
    ..ring(alloy, -31, -28, 7, 31, sides: 44, soft: .4)
    ..ring(alloy, 28, 31, 7, 31, sides: 44, soft: .4);
  k('strap', 'الحزام', 'نسيج يتحمّل أكثر من طنين.', 'حافته تتنسل فيعلگ. بدّله إذا انجرح.', Role.friction, cut: 116);
  for (var i = 0; i < 8; i++) {
    k['strap'].ring(i.isEven ? dark : grey, -26, 26, 13.4 + i * 1.6, 14.8 + i * 1.6, sides: 38, soft: .1);
  }
  k['strap'].leaf(dark, [for (var i = 0; i <= 11; i++) [p(-26, i * 12.0, -25.6 + i * .3), p(26, i * 12.0, -25.6 + i * .3)]], 1.4);
  k('torsion', 'عمود الالتواء', 'يلتوي بالحادث القوي فيرخي الحزام شوية ويحمي صدرك.', 'يلتوي مرة وحدة بس.', Role.spring, motion: turn)
    ..rod(gold, p(-44, 0), p(46, 0), 5.4, sides: 18)
    ..gear(gold, p(-40, 0), s, 7.4, 8, 14, deep: .16)
    ..gear(gold, p(38, 0), s, 7.4, 8, 14, deep: .16);
  k('ratchet', 'ترس القفل', 'أسنانه تنمسك من يقفل الحزام.', 'سن ينكسر فما يقفل زين.', Role.contact, motion: turn).cog(steel, -44, -38, 25, 16, hole: 7, deep: 4);
  k('pawl', 'لسان القفل', 'يدخل بين الأسنان ويوقف البكرة.', 'يعلگ من تراب، فالحزام يقفل على أي حركة.', Role.move, motion: Sway(p(-41, -34, 14), s, -.35, speed: .8))
    ..box(orange, p(-41, -26, 12), const V(5, 22, 8), axes: (s, V.up, d), cut: 1.4)
    ..rod(steel, p(-46, -34, 14), p(-35, -34, 14), 3);
  k('ball', 'كرة الإحساس', 'تتدحرج من السيارة تفرمل أو تميل، فترفع اللسان.', 'تعلگ إذا الهيكل راكب مايل.', Role.sense)
    ..ball(lamp, p(-41, -52, 4), 7, sides: 20)
    ..shape(grey, -46, -36, (_) => 12, (_) => 8.6, at: p(0, -52, 4), axis: s, from: 100, to: 260, sides: 24);
  k('spring', 'نابض اللف', 'يرجّع الحزام للبكرة.', 'يضعف فيبقى الحزام مرتخي.', Role.magnet)
    ..leaf(steel, [for (var i = 0; i <= 90; i++) () {
          final v = V.up.turned(s, i * .30) * (6 + i * .2);
          return [p(41, 0) + v, p(50, 0) + v];
        }()], .5)
    ..shape(grey, 40, 51.6, (_) => 27.6, (_) => 25.6, from: 150, to: 330, sides: 40);
  // the balls that turn the spool in an accident
  final way = [p(62, -6, 26), p(62, 14, 26), p(62, 30, 18), p(62, 36, 0), p(62, 30, -20), p(62, 6, -28), p(62, -30, -28), p(62, -46, -20)];
  k('tube', 'أنبوب الكرات', 'يوصّل الكرات من مولّد الغاز للبكرة.', 'ينشق إذا اشتغل.', Role.passage).pipe(grey, way.sublist(3), 6.6, sides: 14, steps: 22);
  final balls = k('balls', 'كرات الشد', 'الغاز يدفعها فتلف الترس بقوة وتشد الحزام 10 سم أو أكثر.', 'تشتغل مرة وحدة.', Role.bearing), line = evenly(smoothLine(way.reversed.toList(), 40), 14);
  for (var i = 7; i < line.length; i++) {
    balls.ball(lamp, line[i], 5, sides: 14);
  }
  k('wheel', 'ترس الشدّاد', 'الكرات تدخل بين أسنانه وتلفّه.', 'يلزگ إذا اشتغل.', Role.pins, motion: turn).cog(alloy, 56, 68, 23, 9, hole: 5.4, deep: 7);
  k('gas', 'مولّد الغاز', 'شعلة مثل شعلة الإيرباگ.', 'مقاومتها تتغيّر من فيشتها تحت الكرسي أو بالعمود.', Role.heater)
    ..rod(steel, p(62, -46, -20), p(62, -60, 6), 8, sides: 24)
    ..rod(orange, p(62, -60, 6), p(62, -62, 10), 5, sides: 18);
  k.plug(p(62, -63, 12), d, on: 'gas', wiring: 'سلكين صفر من كمبيوتر الإيرباگ.', collar: amber, colours: const [amber, amber]);
  // the buckle
  k('buckle', 'القفل', 'يمسك لسان الحزام.', 'يدخل بيه وسخ أو فلوس معدن فما يقفل.', Role.seal, cut: 1)
    ..box(dark, p(124, 20), const V(38, 62, 22), axes: (s, V.up, d), cut: 3)
    ..box(red, p(124, 48, 7), const V(28, 9, 10), axes: (s, V.up, d), cut: 1.6)
    ..rod(steel, p(124, -10), p(124, -50), 3)
    ..box(steel, p(124, 66), const V(24, 30, 2.4), axes: (s, V.up, d), cut: 1);
  k('switch', 'مفتاح القفل', 'يخبر الكمبيوتر إن الحزام مربوط، وتسكت النغمة.', 'يعلگ فاللمبة تبقى شغّالة وأنت رابط.', Role.chip)
    ..box(blue, p(124, 8, 12), const V(16, 12, 4), axes: (s, V.up, d), cut: .8)
    ..pipe(blue, [p(124, 2, 13), p(120, -20, 14), p(112, -46, 14)], 1.6, sides: 8, steps: 12);
  for (final (id, x, y, z) in const [('frame', 0.0, 0.0, -60.0), ('strap', 0.0, 20.0, 40.0), ('spool', 0.0, -20.0, 0.0), ('torsion', 0.0, -76.0, 0.0), ('ratchet', -40.0, 0.0, 0.0), ('pawl', -44.0, -24.0, 0.0), ('ball', -44.0, -40.0, 0.0), ('spring', 34.0, 40.0, 0.0), ('wheel', 52.0, 0.0, 0.0), ('balls', 74.0, 0.0, 0.0), ('tube', 74.0, 0.0, -20.0), ('gas', 74.0, -20.0, 0.0), ('plug', 74.0, -20.0, 14.0), ('wires', 74.0, -20.0, 14.0), ('buckle', 80.0, 0.0, 0.0), ('switch', 80.0, 0.0, 30.0)]) {
    k[id].piece.away = p(x, y, z);
  }
}

void _occupant(Work k) {
  const x = V.front, z = V.right;
  k('foam', 'إسفنجة الكرسي', 'توزّع الوزن على الشبكة.', 'تنهبط مع السنين فالقراءة تتغيّر.', Role.body, cut: 1)
    ..box(amber, const V(0, -26, 0), const V(240, 34, 210), cut: 8)
    ..box(amber, const V(0, -8, -92), const V(230, 20, 26), cut: 8)
    ..box(amber, const V(0, -8, 92), const V(230, 20, 26), cut: 8, gone: true);
  k('sheet', 'الشبكة الحساسة', 'غشائين بلاستك بينهم خطوط ناقلة.', 'تنثني فينقطع خط، وينبدل وية الإسفنجة عادة.', Role.wire).box(orange, const V(0, -5, 0), const V(190, 1, 156), cut: .2);
  final cells = k('cells', 'خلايا الوزن', 'كل خلية تنضغط فتقل مقاومتها.', 'خلية تلزگ فالكمبيوتر يحسب أكو شخص.', Role.sense);
  for (var i = 0; i < 6; i++) {
    for (var j = 0; j < 5; j++) {
      final at = V(-78 + i * 31.0, -4.2, -60 + j * 30.0);
      cells.rod(gold, at, at + V.up * 1.6, 6.4, sides: 18);
      if (i < 5) k['sheet'].box(gold, at + x * 15.5 - V.up * .1, const V(20, .4, 1.6), cut: 0, lift: .3);
    }
    k['sheet'].box(gold, V(-78 + i * 31.0 + 9, -4.3, 6), const V(1.4, .4, 134), cut: 0, lift: .3);
  }
  k('cover', 'جلد الكرسي', 'فوق كل شي.', 'ماي مكبوب يعبر منه للشبكة.', Role.seal, cut: 1)
    .leaf(seat, [for (var i = 0; i <= 14; i++) [for (var j = 0; j <= 10; j++) V(-122 + i * 17.4, 6 + 2.4 * math.sin(i * 1.5) + 8 * math.pow((j - 5) / 5, 4), -108 + j * 21.6)]], 2.4);
  final top = k['cover'];
  top.lid!.skins.addAll(top.piece.skins);
  top.piece.skins.clear();
  top.piece.of(seat).box(const V(0, 9, -100), const V(240, 6, 20), cut: 3);
  k('gel', 'كيس الجل', 'بأنواع ثانية: كيس سائل بدل الشبكة، والوزن يزيد ضغطه.', 'يسرّب فالقراءة تنزل للصفر.', Role.passage)
    ..box(blue, const V(-20, -50, 0), const V(150, 7, 120), cut: 3)
    ..pipe(blue, const [V(54, -50, 40), V(80, -50, 60), V(100, -52, 78)], 2.6, sides: 10, steps: 12);
  k('press', 'حساس ضغط الكيس', 'يحوّل ضغط السائل لإشارة.', 'هوزه ينطوي تحت الكرسي.', Role.magnet).box(dark, const V(110, -52, 84), const V(20, 14, 14), cut: 2);
  final bolts = k('bolts', 'براغي قياس الوزن', 'بأنواع ثالثة: برغي ينحني بمقدار شعرة وعليه خط يقيس الانحناء.', 'ينشد زيادة فيخرب. إله عزم محدد.', Role.contact);
  for (final (a, c) in const [(-110.0, -90.0), (110.0, -90.0), (-110.0, 90.0), (110.0, 90.0)]) {
    bolts
      ..rod(steel, V(a, -92, c), V(a, -66, c), 6, sides: 18)
      ..rod(gold, V(a, -84, c), V(a, -76, c), 8, sides: 18)
      ..nut(steel, -66, -58, 11, at: V(a, 0, c), axis: V.up);
  }
  final sheet = k('board', 'كمبيوتر الكرسي', 'يجمع الخلايا ويحسب: جبير، طفل، فارغ.', 'يضيع عيار الصفر إذا انفصلت البطارية والكرسي عليه شي.', Role.chip);
  k.circuit(sheet, const V(20, -78, 20), x, z * -1, 70, 50, chips: const [(-12, 6, 13), (18, -8, 9)], seed: 81);
  k('lampa', 'لمبة الإيرباگ OFF', 'تخبرك إن إيرباگ الراكب مطفي.', 'تشتغل وأكو شخص جبير: عطل بالحساس.', Role.heater)
    ..box(dark, const V(-150, 30, -60), const V(6, 26, 50), cut: 2)
    ..box(amber, const V(-146.6, 30, -60), const V(1, 12, 34), cut: .3);
  k.plug(const V(56, -78, 20), x, on: 'board', wiring: 'فيشة صفرا تروح لكمبيوتر الإيرباگ.', pins: 4, collar: amber, colours: const [amber, amber, dark, blue]);
  for (final (id, y, a) in const [('cover', 60.0, 0.0), ('cells', 40.0, 0.0), ('sheet', 28.0, 0.0), ('foam', 0.0, 0.0), ('gel', -24.0, 0.0), ('press', -24.0, 20.0), ('board', -40.0, 0.0), ('plug', -40.0, 20.0), ('wires', -40.0, 20.0), ('bolts', -70.0, 0.0), ('lampa', 40.0, -30.0)]) {
    k[id].piece.away = V(a, y, 0);
  }
}

void _airbagComputer(Work k) {
  const x = V.front, z = V.right;
  k('box', 'العلبة', 'معدن مربوط على نص السيارة حتى يحس بالضربة صح.', 'برغي راخي يخلي القراءة غلط.', Role.body, cut: 1).crate(alloy, const V(0, 0, 0), const V(150, 36, 110), 2.6, gone: const [V.up, V.right, V.front]);
  for (final (a, c) in const [(-86.0, -34.0), (-86.0, 34.0), (86.0, 0.0)]) {
    k['box'].box(alloy, V(a, -15, c), const V(24, 5, 26), cut: 2);
    k.bolt(k['box'], V(a * 1.03, -12.4, c), V.up, 3.6, 20);
  }
  final sheet = k('board', 'اللوحة', 'كل الخطوط بيها مكررة للأمان.', 'رطوبة أو ماي مكبوب يصدّيها.', Role.wire);
  k.circuit(sheet, const V(0, -6, 0), x, z * -1, 138, 98, chips: const [(-8, 6, 20), (28, 20, 16), (-42, 22, 9), (34, -22, 9), (-46, -10, 9)], seed: 91);
  k('cpu', 'المعالج', 'يحسب خلال كم ملي ثانية: ضربة صدق لو مطب.', 'عطله الداخلي يعني تبديل الكمبيوتر.', Role.chip)
    ..box(dark, const V(-8, -3, -6), const V(22, 3.4, 22), cut: .5)
    ..rod(lamp, const V(-15, -1.3, 1), const V(-15, -1.1, 1), 1.2);
  k('accel', 'حساس الصدمة', 'كتلة سيليكون تتحرك من السيارة تتباطأ فجأة.', 'يخرب فيطلع كود حساس داخلي.', Role.sense)
    ..box(blue, const V(-42, -2.6, -22), const V(13, 4, 13), cut: .6)
    ..rod(gold, const V(-42, -.6, -22), const V(-42, -.2, -22), 3, sides: 18);
  k('safing', 'حساس التأكيد', 'حساس ثاني مستقل. لازم الاثنين يتفقون.', 'يختلف عن الأول فتشتغل اللمبة.', Role.magnet)
    .box(green, const V(-46, -2, 10), const V(13, 5, 13), cut: .6);
  final caps = k('caps', 'مكثفات الطوارئ', 'تخزن كهرباء تكفي تشغيل الوسادات بعد انقطاع البطارية.', 'تضعف مع السنين. وبسببها تنتظر 10 دقايق.', Role.coil);
  for (final (a, c) in const [(38.0, 24.0), (58.0, 24.0), (58.0, 2.0)]) {
    caps
      ..rod(blue, V(a, -5, c), V(a, 14, c), 9, sides: 28)
      ..rod(lamp, V(a, 14, c), V(a, 14.6, c), 7.4, sides: 26)
      ..box(dark, V(a, 14.8, c), const V(10, .2, 1), cut: 0);
  }
  k('driver', 'شريحة الإطلاق', 'توصّل التيار لكل شعلة، وتقيس مقاومتها كل ثانية.', 'تتلف إذا صار تماس بسلك صفر.', Role.heater).box(dark, const V(28, -3, -20), const V(18, 3.4, 18), cut: .5);
  k('memory', 'ذاكرة الحادث', 'تخزن السرعة والبريك قبل الحادث بكم ثانية.', 'بعد الإطلاق تنقفل وما تنمسح.', Role.contact).box(dark, const V(34, -3, 22) - x * 40, const V(11, 3, 9), cut: .4);
  k('arrow', 'سهم الاتجاه', 'لازم يأشر لمقدمة السيارة.', 'راكب بالعكس: يحسب الضربة الخلفية قدامية.', Role.filter)
    .plate(red, const [V(-30, 19, 0), V(10, 19, 0), V(10, 19, -7), V(28, 19, 5), V(10, 19, 17), V(10, 19, 10), V(-30, 19, 10)], V.up * .8);
  k('lid', 'الغطاء', 'يحمي اللوحة ويسد عن التشويش.', 'لصقه ينفك فيدخل ماي.', Role.seal, cut: 1).box(steel, const V(0, 18, 0), const V(150, 1.6, 110), cut: .6, gone: true);
  k['lid'].box(steel, const V(0, 18, -50), const V(150, 1.6, 10), cut: .6);
  k.plug(const V(0, -4, 55), z, on: 'board', wiring: 'فيشة صفرا جبيرة: كل الوسادات والأحزمة وحساسات الأبواب والمقدمة.', pins: 12, size: 1.5, collar: amber, colours: const [amber, amber, amber, amber, dark, blue], up: V.up);
  for (final (id, y, a) in const [('box', -34.0, 0.0), ('board', 0.0, 0.0), ('cpu', 24.0, 0.0), ('accel', 24.0, -10.0), ('safing', 24.0, -10.0), ('driver', 24.0, 0.0), ('memory', 24.0, 0.0), ('caps', 34.0, 10.0), ('lid', 62.0, 0.0), ('arrow', 74.0, 0.0), ('plug', 0.0, 0.0), ('wires', 0.0, 0.0)]) {
    k[id].piece.away = V(a, y, id == 'plug' || id == 'wires' ? 24 : 0);
  }
}
