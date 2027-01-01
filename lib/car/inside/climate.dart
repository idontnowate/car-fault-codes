import 'dart:math' as math;

import 'stock.dart';
import 'work.dart';

/// What cools and heats the air in the car, and the small motors with gears.
final climateParts = [
  const Inside(
    'compressor', 'كمبروسر المكيّف', _compressor,
    works: 'ملف الكلتش يلزگ الصفيحة بالبكرة فيلف المحور. القرص المايل يدفع البساتم رايح جاي، فتسحب الغاز البارد وتضغطه. وصمام صغير يغيّر ميلان القرص حسب الحاجة.',
    checks: [
      'شغّل المكيّف واسمع الطگة: الكلتش لازم يلزگ.',
      'الضغط وهو شغّال تقريباً: الواطي 2 إلى 3 بار والعالي 12 إلى 18.',
      'الغاز ناقص يعني أكو تسريب. دوّر أثر زيت، لا تعبّي وبس.',
      'قطع معدن بالزيت: ينغسل الخط كله وينبدل الفلتر وياه.',
    ],
  ),
  const Inside(
    'hvac', 'علبة المكيّف والدفاية', _airBox,
    works: 'الهواء يعبر الفلتر، وبعده المبخّر البارد، وبعده بوابة تقرر شگد منه يمر على رديتر الدفاية. بعدها بوابات توزعه: جامة، وجه، رجلين.',
    checks: [
      'هواء ضعيف: ابدي بفلتر المقصورة، رخيص وينبدل باليد.',
      'ماي على السجاد يعني أنبوب التصريف مسدود، وماي أحمر أو أخضر وريحته حلوة يعني الدفاية تسرّب.',
      'ريحة عفن: نظّف المبخّر برغوة خاصة.',
      'جهة حارة وجهة باردة: موتور البوابة.',
    ],
  ),
  const Inside(
    'blower', 'مروحة المكيّف الداخلية', _blower,
    works: 'موتور يلف عجلة بيها ريش كثيرة، فتسحب الهواء من وسطها وترميه من أطرافها. والوحدة اللي عليها ريش ألمنيوم تتحكم بسرعتها.',
    checks: [
      'تشتغل بآخر سرعة بس: المقاومة أو وحدة السرعة.',
      'صوت ورق أو تكة: أكو شي داخل العجلة.',
      'اضربها خفيف من جوّا، إذا اشتغلت يعني الفحمات خلصت.',
      'فيشتها تذوب من تيار 20 أمبير، شوف لونها.',
    ],
  ),
  Inside(
    'blend', 'موتور بوابة المكيّف', (k) => _geared(k, 'البوابة'),
    works: 'موتور صغير يلف بسرعة، والدودي والتروس يحولونها لحركة بطيئة وقوية تفتح البوابة. ومسار الكاربون يخبر الكمبيوتر وين واصلة.',
    checks: const [
      'طگطگة خلف الطبلون بعد ما تشغّل السيارة: ترس بلاستك مكسور.',
      'بدّل الحرارة من بارد لحار واسمع الموتور يمشي.',
      'بعد التبديل ينراد تعلّم للنهايات.',
      'شوف البوابة نفسها تتحرك بإيدك، ممكن هي العالگة.',
    ],
  ),
  Inside(
    'gearmotor', 'موتور صغير بتروس', (k) => _geared(k, 'القطعة'),
    works: 'موتور صغير يلف بسرعة، والدودي والتروس يحولونها لحركة بطيئة وقوية. ومسار الكاربون يخبر الكمبيوتر وين وصلت القطعة.',
    checks: const [
      'اسمعه: يلف والقطعة ما تتحرك يعني ترس مكسور.',
      'ما يلف أبداً: قيس 12 فولت على فيشته وقت الأمر.',
      'جرّب تحرّك القطعة بإيدك، ممكن هي العالگة ومو هو.',
      'بعد فصل البطارية ينراد تعلّم للنهايات.',
    ],
  ),
];

void _compressor(Work k) {
  const s = Work.side;
  k
    ..axis = s
    ..grain = .17;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + Work.near * z;
  const speed = 1.2, turn = Spin(V.zero, s, speed);
  k('plate', 'صفيحة الكلتش', 'تنسحب وتلزگ بالبكرة من يشتغل المكيّف.', 'الفراغ يزيد فما تلزگ وهي حارة، والمكيّف يقطع.', Role.contact, cut: 118, motion: turn)
    ..turn(steel, const [(-100, 8), (-100, 14), (-93, 20), (-93, 54), (-89, 54), (-89, 16), (-94, 8)], sides: 48, soft: .5)
    ..nut(steel, -106, -99, 9);
  k('pulley', 'البكرة', 'تلف دايماً وية القايش حتى لو المكيّف طافي.', 'بيرنگها يخلص فتسمع ونين والمكيّف طافي.', Role.gear, cut: 128, motion: turn)
    .turn(steel, [(-88, 24), (-88, 56), (-86, 60), for (var i = 0; i < 6; i++) ...[(-84.0 + i * 4.4, 60), (-81.8 + i * 4.4, 56)], (-58, 60), (-56, 60), (-56, 53), (-84, 53), (-84, 28), (-58, 28), (-58, 24)], sides: 52, soft: .2);
  k('bearing', 'بيرنگ البكرة', 'تلف عليه البكرة.', 'ونين ثابت من جهة القايش.', Role.bearing);
  k.bearing(k['bearing'], p(-72, 0), s, 17, 24, 16);
  k.coil(-82, -60, 30, 51, name: 'ملف الكلتش', job: 'يصير مغناطيس فيلزگ الصفيحة.', trouble: 'ينقطع من الحرارة. مقاومته 3 إلى 5 أوم.', turns: 8, layers: 6, cut: 122);
  k('house', 'جسم الكمبروسر', 'ألمنيوم يتحمّل ضغط أكثر من 30 بار.', 'يطلع زيت من أطرافه يعني جلدة تعبانة.', Role.body, cut: 128)
    .turn(alloy, const [(-86, 12), (-86, 16.6), (-54, 16.6), (-50, 34), (-42, 52), (48, 54), (48, 49), (-38, 47.6), (-46, 30), (-50, 12)], sides: 56, soft: 1);
  k('shaft', 'المحور', 'ياخذ الدوران من الصفيحة.', 'ينخدش مكان الجلدة فيسرّب.', Role.pins, motion: turn).rod(steel, p(-100, 0), p(44, 0), 8, sides: 22);
  k.oring('seal', -48, 9.6, 2.4, name: 'جلدة المحور', job: 'تحبس الغاز والمحور يلف.', trouble: 'تيبس من ترك المكيّف شهور. شغّله 10 دقايق بالأسبوع حتى بالشتا.', cut: 118);
  final tilt = (s + V.up * .3).unit;
  k('swash', 'القرص المايل', 'من يلف يدفع البساتم رايح جاي.', 'ينحفر إذا نقص الزيت.', Role.friction, motion: Spin(p(-14, 0), s, speed))
    ..ring(gold, -3, 3, 9, 38, at: p(-14, 0), axis: tilt, sides: 48, soft: .6)
    ..ring(steel, -26, -20, 8, 30, sides: 40, soft: .6);
  final pistons = k('pistons', 'البساتم', 'ستة، تسحب الغاز وتضغطه بالتناوب.', 'تلزگ فالقايش يحترق أو ينقطع.', Role.move, motion: const Slide(s, 13, speed: speed)), sleeves = k('sleeves', 'الأسطوانات', 'البساتم تمشي بداخلها.', 'تنخدش فالضغط ينزل والتبريد يضعف.', Role.passage, cut: 116);
  for (var i = 0; i < 6; i++) {
    final v = V.up.turned(s, i * math.pi / 3 + .52) * 29;
    (i == 0 ? pistons : k.more('pistons', Slide(s, 13, speed: speed, late: i / 6)))
      ..rod(steel, v + s * 4, v + s * 24, 9, sides: 20)
      ..rod(dark, v + s * 19, v + s * 21, 9.3, sides: 20)
      ..box(steel, v + s * -13, const V(26, 9, 9), axes: (s, V.up, Work.near), cut: 1)
      ..ball(gold, v * .99 + s * -9, 4.4, sides: 12);
    sleeves.ring(iron, 4, 48, 9.6, 12, at: v, sides: 22, soft: .3);
  }
  k('valves', 'صفيحة الصمامات', 'ألسنة رفيعة تفتح وتسد وية كل ضربة.', 'لسان ينكسر: صوت طگطگة والتبريد يروح.', Role.spring)
    .ring(steel, 49, 52, 6, 50, sides: 48, soft: .3);
  for (var i = 0; i < 6; i++) {
    final v = V.up.turned(s, i * math.pi / 3 + .52);
    k['valves']
      ..rod(dark, v * 24 + s * 52, v * 24 + s * 52.4, 3.4, sides: 14)
      ..box(gold, v * 30 + s * 52.8, const V(.8, 18, 6), axes: (s, v, s.cross(v)), cut: .3);
  }
  k('head', 'الراس والمنافذ', 'منفذ يسحب الغاز البارد ومنفذ يطلعه حار.', 'أورنگات الأنابيب تسرّب، شوف أثر زيت عليها.', Role.filter, cut: 126)
    ..turn(alloy, const [(53, 6), (53, 50), (70, 48), (78, 40), (78, 0), (73, 0), (73, 37), (67, 43), (58, 43), (58, 6)], sides: 52, soft: 1)
    ..rod(alloy, p(66, 30), p(66, 66), 9, sides: 24)
    ..rod(alloy, p(62, 26, -26), p(62, 62, -26), 11, sides: 24);
  k('control', 'صمام التحكم', 'يغيّر ميلان القرص فيزيد أو ينقص التبريد.', 'يعلگ فالتبريد يضعف أو المبخّر يتجمد.', Role.coil)
    ..rod(gold, p(64, -34, 14), p(64, -66, 14), 7, sides: 22)
    ..rod(steel, p(64, -66, 14), p(64, -84, 14), 10, sides: 24)
    ..rod(copper, p(64, -70, 14), p(64, -80, 14), 10.4, sides: 24);
  k('relief', 'صمام الأمان', 'يفتح إذا الضغط زاد عن الحد بدل ما ينفجر.', 'فتح مرة؟ أكو انسداد أو مروحة ما تشتغل.', Role.sense)
    ..nut(steel, 0, 8, 9, at: p(24, 54), axis: V.up)
    ..rod(gold, p(24, 62), p(24, 74), 5, sides: 18);
  k('oil', 'زيت الكمبروسر', 'يدور وية الغاز ويزيّت كل شي.', 'ينقص وية كل تسريب. كميته ونوعه بالضبط.', Role.wire).arc(amber, -40, 40, 40, 47, 246, 294, soft: .3, sides: 14);
  k.plug(p(64, -84, 14), V.up * -1, on: 'control', wiring: 'أمر نبضي للصمام، وسلك ثاني لملف الكلتش.', up: s, fall: Work.near);
  for (final (id, x, y) in const [('plate', -110.0, 0.0), ('pulley', -78.0, 0.0), ('bearing', -78.0, -92.0), ('coil', -40.0, 0.0), ('seal', -40.0, -92.0), ('house', 0.0, 112.0), ('shaft', -10.0, -92.0), ('swash', 14.0, 0.0), ('oil', 0.0, 112.0), ('pistons', 44.0, 0.0), ('sleeves', 78.0, 0.0), ('valves', 104.0, 0.0), ('head', 132.0, 0.0), ('control', 132.0, -20.0), ('relief', 0.0, 130.0), ('plug', 132.0, -30.0), ('wires', 132.0, -30.0)]) {
    k[id].piece.away = p(x, y);
  }
  k.way('gas', [p(62, 120, -26), p(62, 60, -26), p(60, 28, -12), p(50, 24, 4), p(34, 26, 6), p(52, 30, 8), p(66, 30, 0), p(66, 70), p(66, 120)]);
}

void _airBox(Work k) {
  const x = V.front, z = V.right;
  k.grain = .2;
  k('case', 'العلبة', 'بلاستك ورا الطبلون يوزع الهواء.', 'فكها يحتاج تنزيل الطبلون كله، لهذا الشغل غالي.', Role.body, cut: 1).crate(dark, const V(0, 0, 0), const V(280, 170, 130), 3, gone: const [V.right]);
  k('filter', 'فلتر المقصورة', 'يمسك التراب والدخان قبل ما توصلك.', 'ينسد بجو العراق كل 10 آلاف كم، فالهواء يضعف.', Role.filter)
    ..folds(white, const V(-112, 76, -58), const V(-112, -74, -58), z * 116, x * 14, 22)
    ..box(grey, const V(-112, 78, 0), const V(20, 4, 122), cut: .6)
    ..box(grey, const V(-112, -77, 0), const V(20, 4, 122), cut: .6);
  final evap = k('evap', 'المبخّر (الثلاجة)', 'الغاز يتبخر بداخله فيبرد، والهواء يعبر عليه.', 'ينثقب من رطوبة وعفن، وتسريبه ما يبين.', Role.magnet);
  for (var i = 0; i < 9; i++) {
    evap.box(alloy, V(-56, -66 + i * 16.4, 0), const V(30, 4, 116), cut: 1);
    if (i < 8) evap.folds(steel, V(-70, -63 + i * 16.4, -56), V(-70, -63 + i * 16.4, 56), x * 28, V.up * 11, 14);
  }
  k('valve', 'صمام التمدد', 'فتحة ضيقة يعبر منها الغاز السائل فيتمدد ويبرد فجأة.', 'ينسد أو يعلگ فالتبريد يصير متقطع.', Role.passage)
    ..box(gold, const V(-56, 34, 76), const V(20, 30, 16), cut: 2)
    ..pipe(alloy, const [V(-60, 42, 82), V(-60, 44, 110), V(-90, 60, 126), V(-130, 66, 130)], 5, sides: 12, steps: 16)
    ..pipe(alloy, const [V(-52, 26, 82), V(-52, 22, 108), V(-84, 22, 130), V(-130, 40, 136)], 7, sides: 12, steps: 16);
  k('probe', 'حساس حرارة المبخّر', 'يطفي الكمبروسر قبل ما يتجمد الماي على المبخّر.', 'يقرا غلط: ثلج والهواء ينقطع، أو تبريد ضعيف.', Role.sense)
    ..rod(gold, const V(-38, 10, 50), const V(-50, 10, 40), 2.4, sides: 12)
    ..pipe(dark, const [V(-38, 10, 50), V(-26, 16, 60), V(-20, 40, 68)], 1.6, sides: 8, steps: 10);
  final core = k('heater', 'رديتر الدفاية', 'ماي المحرك الحار يمر بداخله.', 'ينسد من ماي حنفية، أو يسرّب على رجلك.', Role.heater);
  for (var i = 0; i < 6; i++) {
    core.box(copper, V(44, -72 + i * 12.0, 0), const V(24, 3.6, 112), cut: .8);
    if (i < 5) core.folds(orange, V(33, -70 + i * 12.0, -54), V(33, -70 + i * 12.0, 54), x * 22, V.up * 8, 14);
  }
  core
    ..pipe(dark, const [V(44, -14, 58), V(44, -14, 84), V(20, -20, 110), V(-30, -30, 130)], 6, sides: 12, steps: 14)
    ..pipe(dark, const [V(44, -66, 58), V(44, -66, 84), V(16, -64, 112), V(-30, -60, 134)], 6, sides: 12, steps: 14);
  const pivot = V(14, -4, 0);
  k('blend', 'بوابة الحار والبارد', 'تقرر شگد من الهواء يمر على الدفاية.', 'محورها ينكسر فيبقى الهواء حار أو بارد.', Role.move, motion: const Sway(pivot, z, 1.1, speed: .3))
    ..box(orange, const V(14, -38, 0), const V(4, 68, 114), cut: 1)
    ..rod(steel, const V(14, -4, -60), const V(14, -4, 74), 4);
  const high = V(92, 62, 0);
  k('mode', 'بوابات التوزيع', 'جامة، وجه، رجلين.', 'وحدة تنكسر فالهواء يطلع من مكان غلط.', Role.gear, motion: const Sway(high, z, -.8, speed: .22))
    ..box(green, const V(92, 36, 0), const V(4, 50, 114), cut: 1)
    ..rod(steel, const V(92, 62, -60), const V(92, 62, 74), 4);
  k.more('mode', const Sway(V(92, -40, 0), z, .7, speed: .22, late: .4))
    ..box(green, const V(116, -40, 0), const V(46, 4, 114), cut: 1)
    ..rod(steel, const V(92, -40, -60), const V(92, -40, 74), 4);
  k('ducts', 'المخارج', 'فوق للجامة، قدام للوجه، تحت للرجلين.', 'وصلة تنفك فالهواء يروح ورا الطبلون.', Role.pins, cut: 1)
    ..crate(dark, const V(50, 96, 0), const V(70, 26, 110), 2.4, gone: const [V.up, V.right])
    ..crate(dark, const V(156, 26, 0), const V(34, 56, 110), 2.4, gone: const [V.front, V.right])
    ..crate(dark, const V(120, -100, 0), const V(50, 30, 90), 2.4, gone: const [V.right]);
  final servos = k('servos', 'موتورات البوابات', 'موتور بتروس لكل بوابة.', 'ترس ينكسر: طگطگة ورا الطبلون.', Role.coil);
  for (final (at, c) in const [(V(14, -4, 82), blue), (V(92, 62, 82), blue), (V(92, -40, 82), blue)]) {
    servos
      ..box(c, at, const V(34, 26, 14), cut: 2)
      ..rod(white, at + z * 7, at + z * 10, 8, sides: 20);
  }
  k('drain', 'أنبوب التصريف', 'ينزّل ماي التكثف تحت السيارة.', 'ينسد من تراب فالماي ينزل على السجاد.', Role.seal).pipe(rubber, const [V(-50, -84, 30), V(-50, -104, 30), V(-60, -120, 40), V(-62, -140, 46)], 6, sides: 14, steps: 12);
  k('drops', 'ماي التكثف', 'مو قطعة: رطوبة الهواء تتحول ماي على المبخّر.', 'ماكو ماي تحت السيارة بالصيف؟ التصريف مسدود.', Role.bearing);
  final dice = math.Random(3);
  for (var i = 0; i < 22; i++) {
    k['drops'].ball(blue, V(-70 + dice.nextDouble() * 30, -78 + dice.nextDouble() * 3, 10 + dice.nextDouble() * 48), 1.6 + dice.nextDouble() * 1.6, sides: 7);
  }
  for (final (id, a, y, c) in const [('case', 0.0, 0.0, -90.0), ('filter', -80.0, 0.0, 0.0), ('evap', -40.0, 0.0, 0.0), ('valve', -40.0, 0.0, 40.0), ('probe', -30.0, 60.0, 30.0), ('blend', 0.0, 110.0, 0.0), ('heater', 20.0, -30.0, 0.0), ('mode', 60.0, 0.0, 0.0), ('ducts', 110.0, 0.0, 0.0), ('servos', 40.0, 0.0, 80.0), ('drain', -40.0, -40.0, 0.0), ('drops', -40.0, -16.0, 0.0)]) {
    k[id].piece.away = V(a, y, c);
  }
  k
    ..way('air', const [V(-180, 20, 0), V(-112, 20, 0), V(-56, 20, 0), V(0, 40, 0), V(50, 50, 0), V(110, 30, 0), V(180, 26, 0)])
    ..way('water', const [V(-30, -30, 130), V(20, -20, 110), V(44, -14, 84), V(44, -14, 0), V(44, -40, -40), V(44, -66, 0), V(44, -66, 84), V(16, -64, 112), V(-30, -60, 134)]);
}

void _blower(Work k) {
  const s = Work.side;
  k
    ..axis = s
    ..grain = .18;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + Work.near * z;
  const turn = Spin(V.zero, s, 1.6);
  k('wheel', 'عجلة الريش', 'أكثر من 40 ريشة تسحب من الوسط وترمي من الأطراف.', 'ورقة شجر أو قلم يدخلها فتسمع تكة وترجف.', Role.move, motion: turn)
    ..turn(dark, const [(-8, 9), (-8, 30), (-2, 56), (2, 76), (5, 76), (1, 54), (-5, 29), (-5, 9)], sides: 56, soft: .4, whole: true)
    ..ring(dark, 54, 58, 70, 78, sides: 56, soft: .6, whole: true)
    ..blades(dark, V.zero, s, 64, 77, 3, 55, 44, sweep: 9, thick: 1.2, steps: 2);
  k.motor(p(-10, 0), s, 27, 56, shaft: 18, turns: 'عجلة الريش', speed: 1.6);
  k('house', 'غلاف المروحة', 'شكله حلزوني حتى الهواء يطلع باتجاه واحد.', 'ينكسر مكان براغيه فيرجف.', Role.body, cut: 150).shape(dark, -14, 64, (t) => 92 + 5.4 * ((t - 1) % (2 * math.pi)), (t) => 89 + 5.4 * ((t - 1) % (2 * math.pi)), sides: 90);
  k('mounting', 'قاعدة الموتور', 'مطاط يمنع الصوت.', 'ييبس فتسمع طنين.', Role.seal, cut: 128)
    ..ring(rubber, -44, -34, 28, 34, sides: 44, soft: 1)
    ..turn(dark, const [(-46, 34), (-46, 48), (-20, 50), (-14, 90), (-11, 90), (-16, 46), (-42, 44), (-42, 34)], sides: 52, soft: .6);
  k('cooling', 'هوز تبريد الموتور', 'ياخذ شوية هواء من المروحة ويبرّد الموتور.', 'ينفك فالموتور يحترق بعد أشهر.', Role.passage).pipe(rubber, [p(-20, 84, -10), p(-44, 74, -14), p(-60, 48, -12), p(-62, 24, -8)], 5, sides: 12, steps: 16);
  // the unit that sets the speed
  final at = p(-30, -112, 10);
  k('power', 'وحدة السرعة', 'ترانزستور يتحكم بالتيار، يعني كل السرعات.', 'تحترق: المروحة تموت أو تشتغل بآخر سرعة بس.', Role.chip)
    ..box(dark, at, const V(56, 14, 36), axes: (s, V.up, Work.near), cut: 2)
    ..box(dark, at - V.up * 1 + s * -8 + V.up * 9, const V(16, 4, 14), axes: (s, V.up, Work.near), cut: .8);
  k('fins', 'ريش التبريد', 'تنطي حرارة الوحدة لهواء المروحة.', 'تتوسخ فالوحدة تحمى وتطفي.', Role.heater);
  for (var i = 0; i < 9; i++) {
    k['fins'].box(alloy, at + s * (-24.0 + i * 6) + V.up * 20, const V(2.4, 26, 32), axes: (s, V.up, Work.near), cut: .3);
  }
  k('fuse', 'فيوز الحرارة', 'يفصل إذا الوحدة حمت كلش.', 'ينقطع مرة وحدة، والسبب غالباً فلتر مسدود.', Role.contact).rod(amber, at + V.up * 9 + s * 14 - Work.near * 8, at + V.up * 9 + s * 14 + Work.near * 8, 3, sides: 14);
  k('filter', 'الفلتر قبلها', 'ينظف الهواء الداخل.', 'مسدود: الموتور يتعب ويسحب تيار أكثر.', Role.filter).folds(white, p(84, 56, -56), p(84, -56, -56), Work.near * 112, s * 12, 18);
  k.plug(at - s * 28, s * -1, on: 'power', wiring: '12 فولت، أرضي، أمر السرعة، وسلكين للموتور.', pins: 4, size: 1.3);
  for (final (id, x, y) in const [('filter', 60.0, 0.0), ('house', 0.0, 150.0), ('wheel', 20.0, 0.0), ('can', -60.0, 0.0), ('armature', -20.0, -104.0), ('mounting', -110.0, 0.0), ('cooling', -120.0, 60.0), ('power', 40.0, -40.0), ('fins', 40.0, -10.0), ('fuse', 60.0, -40.0), ('plug', 24.0, -40.0), ('wires', 24.0, -40.0)]) {
    k[id].piece.away = p(x, y);
  }
  k.way('air', [p(150, 0), p(90, 0), p(50, 10), p(30, 40, 10), p(26, 82, 20), p(20, 100, 60), p(10, 90, 140)]);
}

/// A small motor whose gears move [what], and a track that tells how far it got.
void _geared(Work k, String what) {
  const s = Work.side, d = Work.near;
  const axes = (s, V.up, d);
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  k
    ..axis = d
    ..grain = .2;
  k('case', 'العلبة', 'تمسك التروس بمكانها.', 'أذنها تنكسر فالموتور يلف حوالين نفسه.', Role.body, cut: 1).crate(dark, p(0, 0), const V(150, 96, 34), 2.4, gone: const [V.right], axes: axes);
  for (final (x, y) in const [(-84.0, -36.0), (84.0, 36.0), (84.0, -36.0)]) {
    k['case'].ring(dark, -14, -6, 3, 9, at: p(x, y), sides: 22, soft: .6);
  }
  k.motor(p(-66, 28), s, 12.4, 40, shaft: 32, turns: what, speed: 3);
  k('worm', 'الدودي', 'لولب صغير، كل لفة منه تحرّك الترس سن واحد.', 'ينبري أو يفلت من المحور.', Role.contact, motion: Spin(p(0, 28), s, 3))
    ..rod(gold, p(-20, 28), p(12, 28), 3.4, sides: 14)
    ..thread(gold, p(-18, 28), p(10, 28), 4.6, 4.2);
  // from the worm to the slow gear
  const speed = .5;
  final one = p(-4, 8), two = p(-30, -14), out = p(34, -8);
  k('gear1', 'الترس الأول', 'يلف وية الدودي.', 'أول ترس ينكسر، لأنه بلاستك.', Role.gear, motion: Spin(one, d, speed * 3))
    ..cog(white, 0, 6, 15.6, 26, at: one, hole: 2)
    ..cog(white, -8, 0, 6, 10, at: one, hole: 2);
  k('gear2', 'الترس الثاني', 'يبطّي أكثر ويزيد القوة.', 'سن مكسور: طگطگة بمكان واحد.', Role.bearing, motion: Spin(two, d, -speed * 1.6))
    ..cog(amber, -8, -1, 22, 34, at: two, hole: 2)
    ..cog(amber, -1, 7, 7, 11, at: two, hole: 2);
  k('gear3', 'ترس الخروج', 'أبطأ واحد وأقوى واحد، ومنه يطلع الذراع.', 'تنبري أسنانه من عناد $what.', Role.friction, motion: Sway(out, d, 1.9, speed: .3))
    ..cog(white, 1, 9, 30, 46, at: out, hole: 6, whole: true)
    ..rod(steel, out + d * -24, out + d * 24, 5.6, sides: 6);
  final pins = k('axles', 'محاور التروس', 'فولاذ ثابت بالعلبة.', 'ترتخي فالتروس تبتعد عن بعضها.', Role.spring);
  for (final at in [one, two]) {
    pins.rod(steel, at - d * 15, at + d * 12, 1.8, sides: 10);
  }
  final sheet = k('board', 'لوحة الموقع', 'عليها مسارين كاربون.', 'المسار ينبري فالكمبيوتر يضيّع المكان.', Role.chip);
  k.circuit(sheet, p(34, -8, -12), s, V.up, 62, 62, seed: 141, thick: 1.2);
  sheet
    ..arc(dark, -11, -10.4, 22, 26, 20, 300, at: out, soft: 0, sides: 40)
    ..arc(gold, -11, -10.4, 15, 18, 20, 300, at: out, soft: 0, sides: 40);
  k('wiper', 'الملمس المتحرك', 'يمشي على المسارين وية الترس ويرجّع فولتية.', 'يتوسخ فالقراءة تطفر.', Role.sense, motion: Sway(out, d, 1.9, speed: .3))
    ..ring(dark, -9, -6, 5.6, 12, at: out, sides: 26, soft: .3, whole: true)
    ..leaf(copper, [for (final y in const [-2.0, 2.0]) [out + V.up * 10 + s * y - d * 7, out + V.up * 17 + s * y - d * 9.6, out + V.up * 24 + s * y - d * 9.8]], .5);
  k('lever', 'الذراع', 'يوصّل الحركة إلى $what.', 'ينفك من مكانه فالموتور يلف بالفارغ.', Role.move, motion: Sway(out, d, 1.9, speed: .3))
    ..box(orange, out + V.up * 18 + d * 22, const V(11, 48, 4), axes: axes, cut: 1.4)
    ..rod(orange, out + V.up * 38 + d * 22, out + V.up * 38 + d * 32, 4);
  k('grease', 'الشحم', 'يسكت التروس ويمنع التآكل.', 'ييبس فيصير صوت وبطء بالبرد.', Role.filter);
  final dice = math.Random(6);
  for (var i = 0; i < 12; i++) {
    final a = dice.nextDouble() * 6.28;
    k['grease'].ball(amber, two + s * (22 * math.cos(a)) + V.up * (22 * math.sin(a)) - d * (4 - dice.nextDouble()), 1 + dice.nextDouble(), sides: 6);
  }
  k('lid', 'الغطاء', 'يسد العلبة ويمسك طرف المحاور.', 'مشابكه تنكسر من الفتح.', Role.seal, cut: 1)
    .box(dark, p(0, 0, 17), const V(150, 96, 2.4), axes: axes, cut: 1, gone: true);
  k['lid'].box(dark, p(0, 45, 17), const V(150, 6, 2.4), axes: axes, cut: 1);
  k.plug(p(75, 30), s, on: 'case', wiring: 'سلكين للموتور وثلاثة للموقع.', pins: 5);
  for (final (id, x, y, z) in const [('case', 0.0, 0.0, -50.0), ('board', 40.0, -70.0, 0.0), ('wiper', 70.0, -20.0, 0.0), ('gear3', 50.0, 0.0, 40.0), ('lever', 80.0, 30.0, 60.0), ('gear1', 0.0, 50.0, 30.0), ('gear2', -30.0, -50.0, 30.0), ('axles', -10.0, 4.0, 60.0), ('grease', -30.0, -84.0, 30.0), ('can', -70.0, 40.0, 0.0), ('armature', -60.0, 74.0, 0.0), ('worm', 0.0, 74.0, 0.0), ('lid', 0.0, 60.0, 70.0), ('plug', 50.0, 20.0, 0.0), ('wires', 50.0, 20.0, 0.0)]) {
    k[id].piece.away = p(x, y, z);
  }
}
