import 'dart:math' as math;

import 'stock.dart';
import 'work.dart';

/// What stops the car, holds it on the road and turns it.
final brakeParts = [
  const Inside(
    'wss', 'حساس سرعة العجلة وبيرنگها', _wheelSpeed,
    works: 'حلقة مغناطيسية على البيرنگ بيها أقطاب شمالي وجنوبي بالتناوب. وهي تندار يحس بيها الحساس ويدز نبضات، فكمبيوتر البريك يعرف سرعة كل عجلة ويمنعها تقفل.',
    checks: [
      'نظّف راس الحساس من البرادة أول شي.',
      'قارن سرعة العجلات الأربعة بجهاز الفحص وأنت تمشي على مهلك.',
      'السلك ينقطع يم الدبل من حركة الستيرن، شوفه وهو ملفوف.',
      'بدّلت البيرنگ والكود طلع؟ الحلقة ممكن راكبة بالعكس.',
    ],
  ),
  const Inside(
    'abs', 'وحدة الـABS', _abs,
    works: 'من تقفل عجلة، صمام يسد عنها الضغط وصمام ثاني يفرّغه، والمضخة ترجّع الزيت. يتكرر هالشي 10 إلى 15 مرة بالثانية، وهذا سبب الرجفة تحت رجلك.',
    checks: [
      'شيّك حساسات العجلات والفيوزات قبل ما تحكم عليه.',
      'لمبة ABS بس شغّالة: البريك العادي يشتغل، بس العجلات ممكن تقفل.',
      'زيت بريك قديم يصدّي الصمامات. بدّله كل سنتين.',
      'بعد الفتح ينراد تنفيس بجهاز الفحص.',
    ],
  ),
  const Inside(
    'booster', 'باكم البريك والماستر', _booster,
    works: 'الفاكيوم بجهة من الحجاب والهواء بالثانية، فيندفع الحجاب ويضاعف قوة رجلك. البستمين داخل الماستر يدفعون الزيت لخطين منفصلين، إذا واحد سرّب الثاني يوقف السيارة.',
    checks: [
      'دوس البريك كم مرة والمحرك طافي، وبعدها شغّله: الدواسة لازم تنزل شوية.',
      'دواسة تنزل على مهلها وأنت دايس: الماستر من داخل.',
      'دواسة قوية كلش: الباكم أو هوز الفاكيوم.',
      'مستوى الزيت نازل؟ شوف التسريب وسُمك الفحمات.',
    ],
  ),
  const Inside(
    'caliper', 'الكاليبر والفحمات', _caliper,
    works: 'ضغط الزيت يدفع البستم فيكبس الفحمات على الديسك. الجلدة المربعة تلتوي وترجّع البستم شعرة. وبالبريك الكهربائي موتور يلف لولب يدفع البستم بدل الزيت.',
    checks: [
      'سُمك الفحمة أقل من 3 ملم: بدّلها.',
      'عجلة حارة أكثر من أخواتها: البستم أو المسمار عالگ.',
      'رجفة بالستيرن وية البريك: الديسك منعوج.',
      'البريك الكهربائي: حطه بوضع الصيانة قبل ما تبدّل الفحمات، لا تدفعه بالقوة.',
    ],
  ),
  const Inside(
    'eps', 'الستيرن الكهربائي (EPS)', _steering,
    works: 'لفّتك تلوي عمود رفيع كم درجة. حساس يقيس الالتواء، والكمبيوتر يشغّل موتور يساعدك بنفس الجهة. الترس الصغير يحرّك الجريدة والجريدة تلف العجلات.',
    checks: [
      'الستيرن ثقل فجأة: شوف البطارية والدينمو أول شي، يحتاج جهد زين.',
      'بعد التبديل أو الميزان ينراد عيار الصفر.',
      'طگة وأنت تلف على مكانك: مفاصل الستيرن أو الجريدة.',
      'جلدة الجريدة المشقوقة تخرب القطعة كلها. رخيصة، بدّلها.',
    ],
  ),
  const Inside(
    'clockspring', 'شريط المقود وحساس الزاوية', _clockSpring,
    works: 'شريط مسطح ملفوف مثل نابض الساعة يوصّل الإيرباگ والأزرار بالسيارة والستيرن يلف. تحته تروس صغيرة بيها مغناطيس تقيس زاوية الستيرن.',
    checks: [
      'لمبة الإيرباگ والهورن وأزرار الستيرن سوة: هذا الشريط.',
      'افصل البطارية وانتظر 10 دقايق قبل ما تلمس الإيرباگ.',
      'ركّبه وهو بالنص والعجلات عدلة، وإلا ينقطع أول لفة.',
      'بعد التبديل عاير حساس الزاوية.',
    ],
  ),
  const Inside(
    'air_susp', 'السسبنشن الهوائي', _airSuspension,
    works: 'بالون مطاط مليان هواء يشيل السيارة بدل السبرنگ. الكمبروسر ينفخه وصمام يفرّغه، وحساس الارتفاع يخبر الكمبيوتر وين واصل. صمام بالدبل يغيّر قساوتها.',
    checks: [
      'السيارة نازلة من جهة بالصبح: بالون يسرّب. رش عليه ماي وصابون.',
      'الكمبروسر يشتغل هواي: أكو تسريب، وراح ينحرق.',
      'شيّك حساس الارتفاع وذراعه من الطسات.',
      'لا تمشي والسيارة نازلة على الدبل.',
    ],
  ),
  const Inside(
    'tpms', 'حساس ضغط التاير', _tpms,
    works: 'مربوط بسبابة التاير من داخل. يقيس الضغط والحرارة ويدز رقمه الخاص براديو كل كم ثانية. يشتغل ببطارية ما تنبدل.',
    checks: [
      'نفخ التايرات وهي باردة على الرقم المكتوب على باب السايق.',
      'لمبة ترمش دقيقة وبعدها تثبت: حساس خربان، مو ضغط.',
      'بطاريته 5 إلى 10 سنين، تبدل كلها سوية أوفر.',
      'بعد تبديل المكان أو الحساس ينراد تعريف.',
    ],
  ),
  const Inside(
    'yaw', 'حساس الحركة والتسارع', _motion,
    works: 'كتلة سيليكون أصغر من حبة العدس معلّقة بنوابض ميكروية. من السيارة تلف أو تنضرب تتحرك الكتلة، فتتغيّر المسافة بين الأمشاط، والشريحة تحسبها.',
    checks: [
      'لازم يكون مربوط زين وبالاتجاه الصحيح، والسيارة على أرض عدلة وقت العيار.',
      'وأنت واقف: التسارع لازم يقرب من صفر.',
      'سماعات جبيرة أو برغي راخي يمه تخربط قراءته.',
    ],
  ),
  Inside(
    'crash', 'حساس التصادم', (k) => _motion(k, crash: true),
    works: 'كتلة سيليكون أصغر من حبة العدس معلّقة بنوابض. بالضربة القوية تنزاح خلال أجزاء من الألف من الثانية، فيخبر كمبيوتر الإيرباگ يفتح الوسائد.',
    checks: const [
      'لا تدگ يمه بمطرقة والسويچ مفتوح.',
      'افصل البطارية 10 دقايق قبل ما تلمس أي فيشة صفرة.',
      'بعد أي حادث ينبدل حتى لو شكله سليم.',
      'لازم ينربط على حديد نظيف وبالاتجاه المكتوب عليه.',
    ],
  ),
];

void _wheelSpeed(Work k) {
  const s = V.front;
  k.axis = s;
  final turn = const Spin(V.zero, s, .8);
  k('hub', 'سرة العجلة', 'الجنط يتربط عليها.', 'وجهها يصدي فالجنط يرجف.', Role.body, motion: turn)
    ..turn(iron, const [(34, 16), (34, 66), (42, 66), (42, 32), (56, 30), (56, 16)], sides: 56, soft: 1)
    ..turn(iron, const [(-34, 13), (-34, 21), (34, 21), (34, 13)], sides: 40, soft: .6);
  for (var i = 0; i < 5; i++) {
    final v = V.up.turned(s, i * 2 * math.pi / 5) * 52;
    k['hub']
      ..rod(steel, v + s * 42, v + s * 74, 5.4, sides: 14)
      ..thread(steel, v + s * 48, v + s * 73, 6, 2.4);
  }
  k('inner', 'الحلقة الداخلية', 'تلف وية السرة والكرات تمشي عليها.', 'تنخدش فتسمع ونين يصعد وية السرعة.', Role.bearing, motion: turn).turn(steel, const [(-28, 21), (-28, 27), (-19, 24), (-10, 27), (4, 27), (13, 24), (22, 27), (22, 21)], sides: 44, soft: .4);
  final balls = k('balls', 'كرات البيرنگ', 'صفين كرات تشيل وزن السيارة.', 'تنأكل من ماي أو طسة، والبيرنگ ينحم.', Role.gear);
  for (final h in const [-19.0, 13.0]) {
    for (var i = 0; i < 14; i++) {
      balls.ball(lamp, V.up.turned(s, i * math.pi / 7 + h) * 29.6 + s * h, 5, sides: 12);
    }
    balls.ring(gold, h - 1, h + 1, 27.4, 32, sides: 40, soft: 0, whole: true);
  }
  k('outer', 'الحلقة الخارجية', 'ثابتة ومربوطة على حامل العجلة.', 'تتشقق من ضربة رصيف.', Role.friction, cut: 128).turn(steel, const [(-34, 38), (-34, 46), (-12, 46), (-10, 62), (2, 62), (4, 46), (30, 46), (30, 38), (20, 32), (13, 35), (6, 32), (-12, 32), (-19, 35), (-26, 32)], sides: 52, soft: .6);
  k.oring('seal', 32, 35, 2.4, name: 'جلدة البيرنگ', job: 'تحبس الشحم وتمنع الماي.', trouble: 'تتلف فالشحم يطلع والماي يدخل.', cut: 128);
  final ring = k('ring', 'الحلقة المغناطيسية', 'أقطاب شمالي وجنوبي بالتناوب، غالباً 48 قطب.', 'تتشقق من الصدأ أو تلمّ برادة، فيختفي نبض ويطلع كود.', Role.magnet, motion: turn);
  for (var i = 0; i < 40; i++) {
    ring.arc(i.isEven ? red : blue, -39, -35.4, 26, 38, i * 9.0, i * 9.0 + 8.9, soft: 0, sides: 2);
  }
  final at = V.up.turned(s, -.7) * 32 - s * 41, out = V.up.turned(s, -.7);
  k('chip', 'شريحة الحساس', 'تحس بتغيّر المغناطيس وتحوّله لنبضات.', 'تتلف من حرارة البريك أو ضربة.', Role.sense)
    ..box(dark, at - s * 1.4, const V(2, 9, 8), axes: (s, out, s.cross(out)), cut: .3)
    ..box(gold, at - s * 2.7, const V(.6, 4, 4), axes: (s, out, s.cross(out)), cut: 0, lift: .4);
  k('body', 'جسم الحساس', 'بلاستك يثبت الشريحة قريبة من الحلقة.', 'ينكسر من الفك إذا لزگ بالصدأ.', Role.pins, cut: 1)
    ..box(dark, at - s * 13 + out * 12, const V(18, 46, 14), axes: (s, out, s.cross(out)), cut: 2)
    ..box(dark, at - s * 12 + out * 30 + s.cross(out) * 16, const V(8, 14, 26), axes: (s, out, s.cross(out)), cut: 2);
  k.bolt(k['body'], at - s * 8 + out * 30 + s.cross(out) * 22, s, 3.2, 20);
  k.cable(at - s * 13 + out * 35, out, at - s * 40 + out * 78 + V.up * 20, (out - s).unit, wiring: 'سلكين بس: تغذية وإشارة بنفس الوقت.');
  k('gap', 'المسافة', 'مو قطعة: فراغ أقل من مليمتر بين الحساس والحلقة.', 'صدأ يرفع الحساس فتزيد المسافة وتضيع الإشارة بالسرعة الواطية.', Role.passage).ring(lamp, -40.4, -39.4, 30, 30.6, sides: 40, soft: 0);
  k.line(['chip', 'gap', 'ring', 'inner', 'balls', 'outer', 'seal', 'hub'], gap: 16, stays: 'balls');
  final far = k['chip'].piece.away!;
  for (final id in ['body', 'cable', 'plug', 'wires']) {
    k[id].piece.away = far + s * -26 + V.up * 10;
  }
}

void _abs(Work k) {
  // the layers lie from the left to the right: motor, block, valves and board
  const a = V.up, b = Work.near, c = Work.side;
  const axes = (a, b, c);
  V p(double x, double y, [double z = 0]) => a * x + b * y + c * z;
  k('block', 'بلوك الصمامات', 'ألمنيوم بيه ممرات محفورة لكل عجلة.', 'يصدي من داخل من زيت بريك قديم.', Role.body, cut: 1)
    ..box(alloy, p(0, 0, -14), const V(120, 90, 34), axes: axes, cut: 2)
    ..box(alloy, p(0, 34, 12), const V(120, 22, 18), axes: axes, cut: 1.4, gone: true)
    ..box(alloy, p(0, -34, 12), const V(120, 22, 18), axes: axes, cut: 1.4);
  final lanes = k('lanes', 'ممرات الزيت', 'خط لكل عجلة وخطين من الماستر.', 'يبقى بيها هواء فالدواسة تصير إسفنجية.', Role.passage);
  for (var i = 0; i < 4; i++) {
    final x = -42.0 + i * 28;
    lanes
      ..rod(amber, p(x, -22, 3.6), p(x, 22, 3.6), 2.6, sides: 10)
      ..rod(amber, p(x, -45, 12), p(x, -51, 12), 6, sides: 16);
  }
  lanes
    ..rod(amber, p(-42, 0, 3.6), p(42, 0, 3.6), 2.6, sides: 10)
    ..rod(amber, p(-54, -14, 3.6), p(54, -14, 3.6), 2, sides: 10);
  final inlet = k('inlet', 'صمامات السد', 'مفتوحة دايماً، وتسد من العجلة تقرب تقفل.', 'تعلگ فالعجلة ما توقف زين أو السيارة تسحب.', Role.move, cut: 1), outlet = k('outlet', 'صمامات التفريغ', 'مسدودة دايماً، وتفتح لحظة حتى تنفك العجلة.', 'تسرّب فالدواسة تنزل.', Role.seal), coils = k('coils', 'الملفات', 'كل صمام عليه ملف يشغّله الكمبيوتر.', 'ملف ينقطع فيطلع كود برقم الصمام.', Role.coil, cut: 110);
  for (var i = 0; i < 4; i++) {
    final x = -42.0 + i * 28;
    for (final (m, y) in [(inlet, 22.0), (outlet, -22.0)]) {
      m
        ..rod(steel, p(x, y, 20), p(x, y, 44), 4.6, sides: 16)
        ..rod(gold, p(x, y, 8), p(x, y, 20), 3.2, sides: 14)
        ..ring(m == inlet ? steel : iron, 21, 24, 4.6, 8, at: p(x, y), axis: c, sides: 20, soft: .3, whole: true);
      coils
        ..winding(26, 42, 5.4, 11.4, turns: 6, layers: 3, at: p(x, y), axis: c, sides: 26)
        ..ring(grey, 24.6, 26, 5.4, 12, at: p(x, y), axis: c, sides: 26, soft: .1)
        ..ring(grey, 42, 43.4, 5.4, 12, at: p(x, y), axis: c, sides: 26, soft: .1);
    }
  }
  k.motor(p(0, 0, -95), c, 27, 64, shaft: 22, turns: 'مضخة الإرجاع', speed: 2);
  k('cam', 'القرص اللامركزي', 'يدفع بساتم المضخة يمين ويسار.', 'بيرنگه يخلص فيطلع صوت.', Role.bearing, motion: Spin(p(0, 0), c, 2))
    .disc(gold, -14, 2, 9, at: p(2.6, 0), axis: c, sides: 28, soft: .4);
  final pistons = k('pistons', 'بساتم المضخة', 'ترجّع الزيت للماستر، وهذا اللي تحس بيه برجلك.', 'تسرّب فالمضخة تشتغل بدون فايدة.', Role.friction, motion: Slide(a, 3, speed: 2));
  for (final t in const [-1.0, 1.0]) {
    (t < 0 ? pistons : k.more('pistons', Slide(a, 3, speed: 2, late: .5)))
      ..rod(steel, p(t * 13, 0, -6), p(t * 34, 0, -6), 5, sides: 16)
      ..spring(steel, p(t * 34, 0, -6), p(t * 48, 0, -6), 4.4, .8, turns: 5);
  }
  k('store', 'خزانات الضغط الصغيرة', 'تستلم الزيت المفرّغ لحظة.', 'جلدتها تتلف فالدواسة تصير واطية.', Role.spring)
    ..rod(steel, p(-30, -46, -14), p(-30, -58, -14), 13, sides: 26)
    ..rod(steel, p(30, -46, -14), p(30, -58, -14), 13, sides: 26);
  k('press', 'حساس الضغط', 'يخبر الكمبيوتر شگد دايس على البريك.', 'يقرا غلط فيطلع كود الثبات.', Role.sense).rod(gold, p(0, 0, 4), p(0, 0, 40), 7, sides: 20);
  final sheet = k('board', 'كمبيوتر البريك', 'يقرا العجلات الأربعة ويقرر بأجزاء من الثانية.', 'لحام خط الموتور ينكسر من الحرارة. عطل مشهور ويتصلّح.', Role.chip);
  k.circuit(sheet, c * 56, a, b, 112, 82, chips: const [(-20, 8, 20), (22, 16, 12), (30, -20, 10), (-34, -24, 8), (6, -26, 8)], seed: 31);
  k('lid', 'غطاء الكمبيوتر', 'يحمي اللوحة من زيت البريك والماي.', 'جلدته تتلف فتدخل رطوبة.', Role.filter, cut: 1)
    ..box(dark, p(0, 0, 68), const V(120, 90, 3), axes: axes, cut: 1)
    ..box(dark, p(0, 43.6, 46), const V(120, 3, 44), axes: axes, cut: 1, gone: true)
    ..box(dark, p(0, -43.6, 46), const V(120, 3, 44), axes: axes, cut: 1)
    ..box(dark, p(-58.6, 0, 46), const V(3, 88, 44), axes: axes, cut: 1);
  k.plug(p(60, 0, 54), a, on: 'lid', wiring: 'تغذيتين سميكتين للموتور والصمامات، شبكة CAN، وحساسات العجلات.', pins: 10, size: 1.3, up: c, fall: c);
  for (final (id, x, y, z) in const [('can', 0.0, 0.0, -50.0), ('cam', 0.0, 0.0, -16.0), ('block', 0.0, 0.0, 0.0), ('lanes', 0.0, 30.0, 6.0), ('pistons', 0.0, 80.0, 0.0), ('store', -26.0, 0.0, 0.0), ('inlet', 0.0, 0.0, 40.0), ('outlet', 0.0, 0.0, 40.0), ('press', -84.0, 0.0, 40.0), ('coils', 0.0, 0.0, 84.0), ('board', 0.0, 0.0, 112.0), ('lid', 0.0, 0.0, 136.0), ('plug', 24.0, 0.0, 136.0), ('wires', 24.0, 0.0, 136.0)]) {
    k[id].piece.away = p(x, y, z);
  }
  k['armature'].piece.away = p(-84, 0, -50);
  k.way('water', [p(-42, 70, 12), p(-42, 40, 12), p(-42, 22, 8), p(-42, 0, 7), p(-14, 0, 7), p(-14, -22, 8), p(-14, 8, 8), p(-14, 40, 12), p(-14, 72, 12)]);
}

void _booster(Work k) {
  const s = Work.side;
  k.axis = s;
  V p(double x, double y) => s * x + V.up * y;
  const go = Slide(s, 9, speed: .7);
  k('shell', 'جسم الباكم', 'علبتين صاج مكبوسة سوية، ومفرّغة من الهواء.', 'يصدي من زيت البريك اللي ينزل عليه.', Role.body, cut: 132)
    .turn(steel, const [(-52, 14), (-52, 60), (-44, 92), (-8, 98), (-4, 102), (0, 102), (0, 96), (12, 92), (36, 70), (40, 34), (40, 14), (38, 14), (38, 32), (34, 68), (10, 89), (-6, 94), (-42, 89), (-49.6, 58), (-49.6, 14)], sides: 60, soft: 1);
  k('diaphragm', 'الحجاب المطاط', 'الفاكيوم قدامه والهواء وراه، فيندفع بقوة 200 كيلو أو أكثر.', 'ينشق فتسمع هسهسة وية الدعسة والدواسة تصير قوية.', Role.seal, cut: 126, motion: go)
    ..turn(rubber, const [(-26, 24), (-26, 74), (-14, 84), (-6, 92), (-3, 92), (-10, 82), (-23, 72), (-23, 24)], sides: 56, soft: .6)
    ..turn(steel, const [(-22.6, 24), (-22.6, 72), (-20.4, 72), (-20.4, 24)], sides: 52, soft: .3);
  k('hub', 'سرة الصمام', 'بيها صمام صغير يدخّل الهواء من تدوس.', 'يبقى مفتوح فالبريك يبقى قابض.', Role.move, cut: 126, motion: go)
    .turn(dark, const [(-78, 9), (-78, 15), (-30, 15), (-30, 26), (-14, 26), (-14, 7), (-24, 7), (-24, 10), (-70, 10)], soft: .6, sides: 40);
  k.coiled(s * -18, s * 35, 27, 2, job: 'يرجّع الحجاب من ترفع رجلك.', turns: 5);
  k('push', 'ذراع الدواسة', 'يجي من دواسة البريك.', 'مساره يلعب فالدواسة تصير رخوة.', Role.contact, motion: go)
    ..rod(steel, s * -128, s * -26, 5, sides: 16)
    ..ring(steel, -5, 5, 5, 11, at: s * -132, axis: Work.near)
    ..ball(steel, s * -26, 7);
  k('filter', 'فلتر الهواء', 'ينظف الهواء الداخل ويكتم صوته.', 'ينسد فالمساعدة تتأخر.', Role.filter, cut: 126).ring(paper, -76, -66, 5.6, 9.8, soft: .5);
  k('check', 'صمام الفاكيوم', 'يخلي الهواء يطلع وما يرجع، حتى يبقى إلك كم دعسة والمحرك طافي.', 'يخرب فالمساعدة تختفي من تطفي.', Role.pins)
    ..rod(dark, p(24, 70), p(48, 86), 8, sides: 20)
    ..pipe(rubber, [p(46, 84), p(66, 98), p(92, 112), p(122, 112)], 7, sides: 14, steps: 14);
  // the master cylinder
  k('master', 'جسم الماستر', 'أسطوانة بيها خطين: كل خط لعجلتين.', 'ينخدش من داخل من زيت وسخ، والدواسة تنزل على مهلها.', Role.friction, cut: 126)
    .turn(alloy, const [(40, 12.6), (40, 30), (46, 30), (48, 20), (150, 20), (156, 16), (156, 0), (149, 0), (149, 12.6)], soft: 1, sides: 44);
  k('piston1', 'البستم الأول', 'يدفع زيت الخط الأول.', 'جلدته تتقلب فما يعصر.', Role.bearing, cut: 0, motion: go)
    .turn(gold, const [(36, 0), (36, 8), (60, 8), (60, 12), (64, 12), (64, 6), (80, 6), (80, 12), (84, 12), (84, 0)], soft: .4, sides: 30);
  k('piston2', 'البستم الثاني', 'يدفع الخط الثاني ويشتغل حتى لو الأول سرّب.', 'نفس الشي، جلدته تتلف.', Role.magnet, motion: go)
    .turn(gold, const [(100, 0), (100, 12), (104, 12), (104, 6), (118, 6), (118, 12), (122, 12), (122, 0)], soft: .4, sides: 30);
  final cups = k('cups', 'جلد الضغط', 'تسد على الجدار وتعصر الزيت.', 'تنفخ إذا انحط زيت محرك بالغلط بدل زيت البريك.', Role.wire, motion: go);
  for (final h in const [66.5, 86.5, 106.5, 124.5]) {
    cups.turn(rubber, [(h - 1.6, 5.8), (h - 1.6, 12.4), (h + 2, 12.8), (h + 2, 10), (h, 5.8)], soft: .3, sides: 30);
  }
  final springs = k('springs', 'سبرنگات البساتم', 'ترجّع البساتم وتفتح فتحات الزيت.', 'تضعف فالدواسة ترجع ببطء.', Role.heater);
  springs
    ..spring(steel, s * 89, s * 99, 7, 1, turns: 3)
    ..spring(steel, s * 127, s * 148, 7, 1, turns: 5);
  k('tank', 'علبة زيت البريك', 'مقسومة نصين، نص لكل خط.', 'زيتها أسود يعني قديم وماص رطوبة.', Role.passage, cut: 1)
    ..crate(white, p(96, 48), const V(92, 36, 44), 2, gone: const [V.right, V.up], axes: (s, V.up, Work.near))
    ..box(white, p(96, 40), const V(2, 18, 40), axes: (s, V.up, Work.near), cut: .4)
    ..rod(white, p(72, 20), p(72, 32), 6)
    ..rod(white, p(116, 20), p(116, 32), 6);
  k['tank'].box(amber, p(96, 40), const V(87, 16, 39), axes: (s, V.up, Work.near), cut: .6);
  k('level', 'عوامة المستوى', 'تشغّل لمبة البريك من ينقص الزيت.', 'تعلگ فاللمبة تكذب.', Role.sense)
    .box(orange, p(112, 50), const V(20, 5, 16), axes: (s, V.up, Work.near), cut: 1);
  k('press', 'حساس ضغط البريك', 'يخبر كمبيوتر الـABS شگد دايس.', 'يقرا وأنت ما دايس، فيطلع كود.', Role.chip)
    ..rod(gold, s * 156, s * 168, 7, sides: 20)
    ..nut(steel, 168, 176, 12);
  k.plug(s * 176, s, on: 'press', wiring: '5 فولت، أرضي، وإشارة الضغط.', pins: 3);
  for (final (id, x, y) in const [('push', -60.0, 0.0), ('filter', -40.0, -60.0), ('hub', -50.0, -90.0), ('shell', -34.0, 0.0), ('diaphragm', 4.0, -100.0), ('spring', 50.0, -100.0), ('check', -34.0, 30.0), ('piston1', 40.0, -60.0), ('cups', 40.0, -60.0), ('springs', 40.0, -60.0), ('piston2', 40.0, -60.0), ('master', 40.0, 0.0), ('tank', 40.0, 40.0), ('level', 40.0, 74.0), ('press', 64.0, 0.0), ('plug', 74.0, 0.0), ('wires', 74.0, 0.0)]) {
    k[id].piece.away = p(x, y);
  }
  k
    ..way('water', [p(72, 44), p(72, 24), p(74, 6), p(90, 4), p(98, -6), p(98, -30), p(98, -70)])
    ..way('air', [p(-10, 40), p(10, 50), p(26, 66), p(48, 86), p(92, 112), p(140, 112)]);
}

void _caliper(Work k) {
  // the side of the piston is turned to the viewer
  const s = V(-1, 0, 0);
  k.axis = s;
  final turn = const Spin(V.zero, s, .9);
  k('disc', 'الديسك', 'قرص مهوّى يلف وية العجلة.', 'ينعوج أو ينحفر من فحمات خالصة، فترجف السيارة.', Role.friction, motion: turn)
    ..ring(iron, -11, -4, 44, 100, sides: 72, soft: .6)
    ..ring(iron, 4, 11, 44, 100, sides: 72, soft: .6)
    ..turn(iron, const [(8, 34), (8, 44), (11, 46), (30, 46), (30, 20), (27, 20), (27, 42), (10, 42)], sides: 52, soft: .8);
  for (var i = 0; i < 30; i++) {
    final v = V.up.turned(s, i * math.pi / 15);
    k['disc'].box(iron, v * 74, const V(8, 50, 3), axes: (s, v, s.cross(v)), cut: 0);
  }
  // the caliper stands above, in front of the axle
  final up = V.up.turned(s, .25), t = s.cross(up), axes = (s, up, t), at = up * 78;
  for (final (id, x, name) in const [('pad1', -20.0, 'الفحمة الداخلية'), ('pad2', 20.0, 'الفحمة الخارجية')]) {
    k(id, name, 'تنكبس على الديسك وتوقفه.', 'تخلص فيطلع صوت حديد وينحفر الديسك.', Role.contact)
      ..box(steel, at + s * (x * 1.12), const V(5, 44, 100), axes: axes, cut: 1)
      ..box(copper, at + s * (x * .78), const V(9, 40, 84), axes: axes, cut: 1.6)
      ..box(dark, at + s * (x * .56), const V(.6, 41, 3), axes: axes, cut: 0);
  }
  final m = at - s * 24;
  k('body', 'جسم الكاليبر', 'يلم الفحمتين حوالين الديسك.', 'مجاريه تصدي فيعلگ وتبقى العجلة قابضة.', Role.body, cut: 126)
    ..turn(alloy, const [(0, 25.4), (0, 34), (-44, 34), (-48, 28), (-48, 8), (-42, 8), (-42, 25.4)], at: m, axis: s, sides: 44, soft: 1)
    ..box(alloy, at + s * -2 + up * 34 + t * 20, const V(64, 14, 34), axes: axes, cut: 3)
    ..box(alloy, at + s * -2 + up * 34 - t * 20, const V(64, 14, 34), axes: axes, cut: 3, gone: true)
    ..box(alloy, at + s * 33 + up * 14, const V(11, 52, 74), axes: axes, cut: 3);
  k('piston', 'البستم', 'ضغط الزيت يدفعه على الفحمة.', 'يصدي وجهه فيعلگ بنص الطريق.', Role.move, cut: 120, motion: const Slide(s, 1.6, speed: .8)).turn(steel, const [(-34, 19), (-34, 25), (-2, 25), (-2, 21), (-28, 21), (-28, 0), (-34, 0)], at: m, axis: s, sides: 40, soft: .6);
  k('square', 'الجلدة المربعة', 'تسد الزيت وترجّع البستم شعرة.', 'تيبس فالبستم ما يرجع والفحمات تحك.', Role.seal, cut: 126).ring(rubber, -14, -9.6, 24.6, 28.4, at: m, axis: s, sides: 40, soft: .3);
  k('boot', 'جلدة الغبار', 'تمنع الماي والتراب عن البستم.', 'تنشق فالبستم يصدي. ابدي بيها دايماً.', Role.filter, cut: 126).turn(rubber, const [(-3, 25), (-1, 29), (-4, 31), (1, 33), (2, 31), (0, 27), (1, 25)], at: m, axis: s, sides: 40, soft: .2);
  k('pins2', 'مسامير الانزلاق', 'الكاليبر يمشي عليها يمين ويسار.', 'ينشف شحمها فالفحمة الخارجية ما تخلص وية الداخلية.', Role.bearing)
    ..rod(steel, at + t * 48 + up * 24 - s * 50, at + t * 48 + up * 24 + s * 14, 5, sides: 16)
    ..rod(steel, at - t * 48 + up * 24 - s * 50, at - t * 48 + up * 24 + s * 14, 5, sides: 16);
  k('wear', 'سلك تآكل الفحمة', 'ينبري وية الفحمة وينقطع فتشتغل اللمبة.', 'لازم ينبدل كل مرة وية الفحمات.', Role.sense)
    ..box(dark, at - s * 15 + t * 34 + up * 6, const V(6, 7, 8), axes: axes, cut: 1)
    ..pipe(dark, [at - s * 16 + t * 34 + up * 10, at - s * 20 + t * 44 + up * 44, at - s * 40 + t * 40 + up * 66], 1.6, sides: 8, steps: 12);
  k('screw', 'اللولب والصامولة', 'بالبريك الكهربائي: يلف فيدفع البستم وما يرجع وحده.', 'ينبري سنه أو يصدي.', Role.gear, motion: Spin(m, s, .8))
    ..thread(steel, m - s * 58, m - s * 12, 6, 2.6)
    ..nut(gold, -24, -14, 14, at: m, axis: s);
  k('gears', 'تروس التقليل', 'تضاعف قوة الموتور أكثر من 50 مرة.', 'سن بلاستك ينكسر فتسمع الموتور يدور والبريك ما يقبض.', Role.gear, motion: Spin(m, s, .8)).cog(white, -64, -58, 26, 44, hole: 5, at: m, axis: s);
  final mot = m + t * 44 - s * 58;
  k('gears2', 'ترس الموتور', 'يعض على الترس الجبير.', 'ينبري.', Role.magnet, motion: Spin(mot, s, -2.4)).cog(gold, -6, 1, 19.6, 32, hole: 2, at: mot, axis: s);
  k.motor(mot + s * 44, s * -1, 15, 38, shaft: 12, turns: 'اللولب', speed: 2.4, name: 'موتور بريك اليد');
  k('hose', 'هوز البريك', 'يوصّل الزيت من الماستر.', 'ينتفخ أو يتشقق فالدواسة تصير إسفنجية.', Role.passage)
    ..pipe(rubber, [m - s * 30 + up * 30, m - s * 30 + up * 54, m - s * 50 + up * 76, m - s * 84 + up * 84], 4.4, sides: 12, steps: 14)
    ..nut(steel, 26, 34, 8, at: m - s * 30, axis: up);
  k.plug(mot + s * 6 + t * 16, t, on: 'can', wiring: 'سلكين سميكين لموتور بريك اليد.', up: V.up);
  for (final (id, x, y, z) in const [('disc', 0.0, -20.0, 0.0), ('pad2', 60.0, 10.0, 0.0), ('pad1', -34.0, 10.0, 0.0), ('piston', -60.0, 10.0, 0.0), ('boot', -48.0, 10.0, 0.0), ('square', -76.0, 60.0, 0.0), ('body', -20.0, 64.0, 0.0), ('pins2', -20.0, 100.0, 0.0), ('wear', -34.0, 30.0, 0.0), ('screw', -92.0, 10.0, 0.0), ('gears', -116.0, 10.0, 0.0), ('gears2', -116.0, 10.0, 0.0), ('can', -60.0, 10.0, 90.0), ('hose', -20.0, 90.0, 0.0), ('plug', -60.0, 10.0, 100.0), ('wires', -60.0, 10.0, 100.0)]) {
    k[id].piece.away = V(-x, y, -z);
  }
  k['armature'].piece.away = const V(150, 10, -100);
  k.way('water', [m - s * 84 + up * 84, m - s * 50 + up * 76, m - s * 30 + up * 50, m - s * 38 + up * 16, m - s * 38]);
}

void _steering(Work k) {
  k.grain = .19;
  const s = Work.side, d = Work.near;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  final turn = const Sway(V.zero, V.up, 2.4, speed: .5), go = const Slide(s, 26, speed: .5);
  k('shaft', 'عمود الستيرن', 'يجي من المقود.', 'مفصله يرتخي فتسمع طگة.', Role.gear, motion: turn)
    ..rod(steel, p(0, 96), p(0, 170), 7, sides: 20)
    ..gear(steel, p(0, 162), V.up, 8.6, 14, 18, deep: .14);
  k('bar', 'عمود الالتواء', 'رفيع ويلتوي كم درجة وية قوة إيدك.', 'نادراً يخرب.', Role.spring, motion: turn).rod(gold, p(0, 6), p(0, 122), 2.8, sides: 14);
  k
    ..at = V.zero
    ..axis = V.up;
  k('torque', 'حساس العزم', 'يقيس الالتواء فيعرف شگد تريد مساعدة.', 'قراءته تنحرف فالستيرن يلف وحده أو يثقل.', Role.sense, motion: turn);
  for (var i = 0; i < 16; i++) {
    k['torque'].arc(i.isEven ? red : blue, 92, 100, 9, 15, i * 22.5, i * 22.5 + 22, soft: 0, sides: 3);
  }
  k['torque']
    ..ring(iron, 82, 84, 9, 18, soft: .2)
    ..ring(iron, 88, 90, 9, 18, soft: .2);
  k.circuit(k('board', 'كمبيوتر الستيرن', 'يحسب المساعدة حسب السرعة: خفيف بالوقوف وثقيل بالسرعة.', 'يحمى أو يدخله ماي فالمساعدة توقف.', Role.chip), p(70, 96, -18), s, V.up, 60, 56, chips: const [(-10, 8, 14), (16, -10, 9), (14, 16, 7)], seed: 41);
  k('wheel', 'الترس الدودي الجبير', 'بلاستك قوي يضاعف قوة الموتور.', 'سن ينكسر فتحس بخشونة بمكان واحد.', Role.friction, motion: turn)
    ..cog(white, 50, 66, 34, 44, hole: 16)
    ..ring(steel, 49, 67, 5, 16);
  k.motor(p(96, 58, 40), s * -1, 21, 54, shaft: 74, turns: 'الترس الدودي', speed: 2);
  k.worm(k['armature'], p(28, 58, 40), p(-30, 58, 40), 7);
  final ball = k('worm_ring', 'بيرنگ الدودي', 'يمسك طرف الدودي ويشيل اللعب.', 'يخلص فتسمع طگطگة على الطسات.', Role.bearing);
  k.bearing(ball, p(-34, 58, 40), s, 5, 13, 8);
  k('pinion', 'الترس الصغير', 'يعض على الجريدة ويحرّكها.', 'أسنانه تنبري بالنص فالستيرن يلعب.', Role.gear, motion: turn)
    ..cog(steel, -16, 18, 13, 11, hole: 3, deep: 5)
    ..rod(steel, p(0, 18), p(0, 50), 8, sides: 20);
  const rack = -14.0;
  k('rack', 'الجريدة', 'تمشي يمين ويسار وتلف العجلتين.', 'تصدي أو تنبري من جلدة مشقوقة.', Role.move, motion: go).rod(steel, p(-150, 0, rack - 5), p(150, 0, rack - 5), 9, sides: 20);
  for (var i = -13; i <= 13; i++) {
    k['rack'].box(steel, p(i * 7.4, 0, rack + 3.6), const V(3.4, 17, 5), axes: (s, V.up, d), cut: 0);
  }
  k('yoke', 'ضاغطة الجريدة', 'سبرنگ يبقيها لازگة على الترس.', 'ترتخي فتسمع طگطگة.', Role.contact)
    ..rod(dark, p(0, 0, rack - 14), p(0, 0, rack - 28), 11, sides: 22)
    ..spring(steel, p(0, 0, rack - 28), p(0, 0, rack - 42), 8, 1.4, turns: 3);
  k('house', 'جسم الستيرن', 'ألمنيوم يلم التروس والجريدة.', 'ينشق من ضربة رصيف.', Role.body, cut: 150)
    .turn(alloy, const [(-128, 12), (-128, 17), (-24, 17), (-24, 22), (24, 22), (24, 17), (128, 17), (128, 12)], at: p(0, 0, rack - 5), axis: s, sides: 32, soft: 1);
  final boots = k('boots', 'جلد الجريدة', 'أكورديون يمنع الماي والتراب.', 'تنشق وما ينتبه أحد، والجريدة تخرب.', Role.seal), rods = k('ends', 'أذرع العجلات', 'توصّل الجريدة بالعجلة.', 'مفصلها يرتخي فالستيرن يرجف.', Role.pins, motion: go);
  for (final a in const [-1.0, 1.0]) {
    for (var i = 0; i < 6; i++) {
      boots.turn(rubber, [(-3.6, 12.6), (0, 18.6 - i * .9), (3.6, 12.6), (3.6, 11), (-3.6, 11)], at: p(a * (134 + i * 7.4), 0, rack - 5), axis: s, sides: 24, soft: .2);
    }
    rods
      ..ball(steel, p(a * 152, 0, rack - 5), 8)
      ..rod(steel, p(a * 152, 0, rack - 5), p(a * 206, -8, rack + 2), 4.6, sides: 14);
  }
  k.plug(p(100, 96, -18), s, on: 'board', wiring: 'تغذية سميكة 60 إلى 100 أمبير، وشبكة CAN.', pins: 4, size: 1.3, colours: const [red, dark, amber, green]);
  for (final (id, x, y, z) in const [('shaft', 0.0, 40.0, 0.0), ('bar', -60.0, 30.0, 0.0), ('torque', 0.0, 26.0, 0.0), ('board', 50.0, 20.0, 0.0), ('wheel', 0.0, 10.0, 0.0), ('worm_ring', -40.0, 0.0, 40.0), ('can', 70.0, -6.0, 40.0), ('pinion', 0.0, -14.0, 0.0), ('rack', 0.0, -50.0, 0.0), ('yoke', 0.0, -50.0, -40.0), ('house', 0.0, -90.0, 0.0), ('boots', 0.0, -90.0, 0.0), ('ends', 0.0, -50.0, 0.0), ('plug', 66.0, 20.0, 0.0), ('wires', 66.0, 20.0, 0.0)]) {
    k[id].piece.away = p(x, y, z);
  }
  k['armature'].piece.away = p(20, -8, 70);
}

void _clockSpring(Work k) {
  const d = Work.near, s = Work.side;
  k.axis = d;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  final turn = const Sway(V.zero, d, 1.6, speed: .4);
  k('base', 'القاعدة الثابتة', 'مربوطة على عمود الستيرن وما تلف.', 'لسانها ينكسر من التركيب الغلط.', Role.body, cut: 1)
    ..ring(dark, -14, -11, 20, 62, sides: 60, soft: .6)
    ..ring(dark, -11, 8, 59, 62, sides: 60, soft: .4, whole: true)
    ..ring(dark, -11, 8, 20, 22, sides: 40, soft: .4, whole: true);
  for (final a in const [.6, 2.7, 4.8]) {
    final v = V.up.turned(d, a);
    k['base'].box(dark, v * 68 - d * 10, const V(12, 16, 6), axes: (d.cross(v), v, d), cut: 1.4);
  }
  k('ribbon', 'الشريط المسطح', 'ملفوف لفات رخوة، ينلم وينفتح وية الستيرن خمس لفات.', 'ينقطع من كثر اللف: لمبة إيرباگ وهورن ما يشتغل.', Role.wire)
    .leaf(orange, [for (var i = 0; i <= 110; i++) () {
          final a = i * .30, v = V.up.turned(d, a) * (25 + i * .28);
          return [v - d * 9.4, v - d * 1, v + d * 7.4];
        }()], .7);
  final traces = k('traces', 'خطوط الشريط', 'كل خط لشي: إيرباگ، هورن، أزرار الصوت، مثبت السرعة.', 'خط واحد ينقطع فشي واحد بس يوقف.', Role.contact);
  for (final (h, stuff) in const [(-6.4, copper), (-2.4, copper), (1.6, copper), (5.2, gold)]) {
    traces.pipe(stuff, [for (var i = 60; i <= 110; i++) V.up.turned(d, i * .30) * (25.7 + i * .28) + d * h], .5, sides: 4, steps: 50);
  }
  k('rotor', 'الجزء الدوّار', 'يلف وية المقود وعليه فيشة الإيرباگ.', 'ينكسر مسماره فيلف غلط.', Role.move, cut: 1, motion: turn)
    .ring(grey, 9, 12, 20, 56, sides: 56, soft: .5);
  final face = k['rotor'];
  face.lid!.skins.addAll(face.piece.skins);
  face.piece.skins.clear();
  face
    ..ring(grey, 9, 22, 18, 22, sides: 40, soft: .5, whole: true)
    ..box(orange, p(0, 34, 14), const V(24, 10, 9), axes: (s, V.up, d), cut: 1)
    ..box(gold, p(-4, 34, 19), const V(1.4, 5, 3), axes: (s, V.up, d), cut: 0)
    ..box(gold, p(4, 34, 19), const V(1.4, 5, 3), axes: (s, V.up, d), cut: 0)
    ..box(green, p(-32, -12, 13), const V(12, 14, 8), axes: (s, V.up, d), cut: 1);
  k('shaft', 'عمود الستيرن', 'يمر من نص القطعة.', 'سنه لازم يركب على العلامة.', Role.bearing, motion: turn)
    ..rod(steel, d * -70, d * 52, 11, sides: 26)
    ..gear(steel, d * 42, d, 12.6, 14, 24, deep: .12);
  k('lock', 'قفل النص', 'مسمار يمسك الشريط بالنص وقت الفك.', 'إذا انكسر عدّ اللفات بإيدك وارجعه للنص.', Role.filter).box(red, p(40, 34, 10), const V(9, 16, 5), axes: (s, V.up, d), cut: 1);
  // the angle sensor behind it
  k('ring', 'ترس الزاوية الجبير', 'يلف وية الستيرن ويدوّر الاثنين الصغار.', 'سن ينكسر فالزاوية تطفر.', Role.gear, motion: turn).cog(white, -34, -29, 42, 60, hole: 15);
  for (final (i, id, x, y, teeth, r) in const [(0, 'small', 43.0, 32.0, 20, 13.2), (1, 'small', 50.0, -20.0, 18, 12.0)]) {
    final at = p(x, y), motion = Sway(at, d, -1.6 * 42 / r, speed: .4);
    (i == 0 ? k(id, 'الترسين الصغار والمغناطيس', 'عدد أسنانهم مختلف، ومن الفرق ينعرف رقم اللفة والزاوية.', 'المغناطيس يرتخي فتطلع لمبة الثبات.', Role.magnet, motion: motion) : k.more(id, motion))
      ..cog(alloy, -34, -29, r, teeth, hole: 6, at: at)
      ..disc(red, -34, -28.6, 5.8, at: at);
  }
  final sheet = k('board', 'لوحة حساس الزاوية', 'تقرا المغناطيسين وتدز الزاوية على الشبكة.', 'تضيع الصفر بعد فصل البطارية أو الميزان.', Role.chip);
  k.circuit(sheet, p(48, 6, -42), s, V.up, 52, 92, chips: const [(-5, 26, 9), (2, -26, 9), (-12, 0, 8)], seed: 51);
  k.plug(p(-62, -10, -4), s * -1, on: 'base', wiring: 'أسلاك صفرا للإيرباگ، والباقي للهورن والأزرار.', pins: 6, colours: const [amber, amber, dark, blue, green, white]);
  for (final (id, x, y, z) in const [('rotor', 30.0, 26.0, 110.0), ('lock', 50.0, 60.0, 110.0), ('ribbon', 0.0, 0.0, 40.0), ('traces', 0.0, 0.0, 56.0), ('base', -30.0, 0.0, 0.0), ('ring', -60.0, -20.0, -80.0), ('small', -40.0, -20.0, -80.0), ('board', -20.0, -20.0, -150.0), ('shaft', 90.0, -60.0, 0.0), ('plug', -50.0, 0.0, 0.0), ('wires', -50.0, 0.0, 0.0)]) {
    k[id].piece.away = p(x, y, z);
  }
}

void _airSuspension(Work k) {
  const s = Work.side, d = Work.near;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  const go = Slide(V.up, 9, speed: .5);
  k('top', 'القاعدة العليا', 'تثبت الدبل ببدن السيارة.', 'مطاطها يتلف فتسمع طگة.', Role.body, cut: 124)
    .turn(alloy, const [(150, 6), (150, 44), (158, 44), (164, 24), (172, 20), (172, 6)], soft: 1, sides: 44);
  for (final a in const [2.2, 4.0, 5.9]) {
    k['top'].rod(steel, V(34 * math.cos(a), 156, 34 * math.sin(a)), V(34 * math.cos(a), 178, 34 * math.sin(a)), 3.6);
  }
  k('bellows', 'البالون المطاط', 'مطاط وخيوط قوية، الهواء بداخله يشيل السيارة.', 'يتشقق من الطيّة، والسيارة تنزل بالليل.', Role.seal, cut: 124)
    .turn(rubber, const [(150, 40), (150, 45), (96, 47), (72, 46), (62, 40), (62, 33), (68, 30), (96, 31), (96, 28), (66, 27), (58, 32), (58, 42), (70, 50), (96, 51), (152, 49)], soft: .8, sides: 48);
  k('air', 'الهواء المضغوط', 'مو قطعة: 5 إلى 10 بار يشيل وزن السيارة.', 'يهرب من أصغر شق.', Role.passage)
    .arc(lamp, 100, 146, 36, 37, 160, 300, soft: .1, sides: 14);
  k('piston', 'مكبس البالون', 'البالون ينطوي عليه وهو يصعد وينزل.', 'يتوسخ برمل فيجرح المطاط.', Role.friction, cut: 124, motion: go)
    .turn(dark, const [(20, 22), (20, 30), (92, 28), (100, 22), (100, 19.4), (30, 19.4)], soft: 1, sides: 40);
  k('tube', 'جسم الدبل', 'بيه زيت وبستم يهدّي النطّة.', 'يسرّب زيت فالسيارة تتطوطح.', Role.gear, cut: 118, motion: go)
    .turn(steel, const [(-90, 0), (-90, 18), (84, 18), (84, 6), (80, 6), (80, 16), (-86, 16), (-86, 0)], soft: .8, sides: 36);
  k('oil', 'زيت الدبل', 'يعبر من فتحات ضيقة فياخذ قوة الطسة.', 'يقدم ويخف فالدبل يضعف.', Role.filter, cut: 122, motion: go).turn(amber, const [(-85, 0), (-85, 15.6), (26, 15.6), (26, 0)], soft: .2, sides: 32);
  k('rod', 'عمود الدبل وبستمه', 'ثابت بالبدن ويمشي داخل الزيت.', 'وجهه ينخدش فتتلف الجلدة.', Role.contact)
    ..rod(steel, p(0, -16), p(0, 176), 5, sides: 18)
    ..rod(steel, p(0, -24), p(0, -12), 15.2, sides: 28);
  k['rod'].seal(-18, 15.2, 1.2, stuff: rubber);
  k('valve', 'صمام القساوة', 'ملف صغير يضيّق طريق الزيت فيصير الدبل أقسى.', 'سلكه ينقطع فيثبت على وضع واحد.', Role.coil)
    ..rod(copper, p(0, -36), p(0, -26), 9, sides: 22)
    ..rod(iron, p(0, -42), p(0, -36), 6, sides: 20);
  k('stop', 'المطاطة', 'آخر حماية من الضربة القوية.', 'تتفتت فتسمع ضربة حديد.', Role.spring, cut: 124).turn(amber, const [(116, 6), (116, 13), (124, 16), (130, 13), (136, 17), (148, 17), (148, 6)], soft: 1);
  k('eye', 'عين التثبيت', 'تربط الدبل بذراع العجلة.', 'جلبتها ترتخي.', Role.bearing, motion: go)
    ..ring(steel, -12, 12, 8, 17, at: p(0, -106), axis: d)
    ..ring(rubber, -13, 13, 5, 8, at: p(0, -106), axis: d);
  // height sensor
  k('height', 'حساس الارتفاع', 'ذراع صغير يلف وية العجلة ويخبر الكمبيوتر.', 'وصلته تنكسر من الطسات فالسيارة ترتفع وحدها.', Role.sense)
    ..box(dark, p(72, -40, 6), const V(30, 30, 16), axes: (s, V.up, d), cut: 3)
    ..box(steel, p(56, -52, 16), const V(50, 6, 2.6), axes: ((s + V.up * .4).unit, d.cross((s + V.up * .4).unit), d), cut: .6)
    ..rod(steel, p(32, -62, 18), p(24, -100, 14), 2);
  // compressor
  final c = p(-110, -40);
  k('pump', 'الكمبروسر', 'ينفخ البالونات ويفرّغها.', 'ينحرق من الشغل الطويل إذا أكو تسريب.', Role.chip)
    ..rod(dark, c + s * -26, c + s * 14, 20, sides: 30)
    ..rod(alloy, c + s * 14, c + s * 34, 17, sides: 28)
    ..rod(alloy, c + s * 24 + V.up * 10, c + s * 24 + V.up * 44, 12, sides: 24);
  for (var i = 0; i < 5; i++) {
    k['pump'].rod(alloy, c + s * 24 + V.up * (16 + i * 6.0), c + s * 24 + V.up * (18.0 + i * 6.0), 15.4, sides: 24, cut: 0);
  }
  k('dryer', 'المجفف', 'حبات تمص رطوبة الهواء.', 'تتشبع فالماي يصدّي الصمامات ويتجمّد بالشتا.', Role.magnet).rod(white, c + s * -30 + V.up * 32, c + s * 6 + V.up * 32, 10, sides: 24);
  k('line', 'خط الهواء', 'أنبوب بلاستك رفيع لكل بالون.', 'وصلته تنفس. ماي وصابون يبيّنها.', Role.wire).pipe(blue, [c + s * 24 + V.up * 44, c + s * 30 + V.up * 90, p(-60, 176), p(-20, 188), p(-14, 172)], 3, sides: 10, steps: 24);
  k.plug(p(88, -40, 6), s, on: 'height', wiring: '5 فولت، أرضي، وإشارة الارتفاع.', pins: 3);
  for (final (id, x, y) in const [('top', 0.0, 56.0), ('stop', -60.0, 30.0), ('bellows', 0.0, 26.0), ('air', 60.0, 26.0), ('piston', 0.0, -10.0), ('rod', 70.0, 0.0), ('valve', 70.0, 0.0), ('tube', 0.0, -46.0), ('oil', -50.0, -50.0), ('eye', 0.0, -60.0), ('height', 60.0, -30.0), ('plug', 60.0, -30.0), ('wires', 60.0, -30.0), ('pump', -40.0, 0.0), ('dryer', -40.0, 24.0), ('line', -30.0, 56.0)]) {
    k[id].piece.away = p(x, y);
  }
  k.way('air', [c + s * 24 + V.up * 30, c + s * 30 + V.up * 90, p(-60, 176), p(-20, 188), p(-14, 160), p(-20, 130), p(-26, 104)]);
}

void _tpms(Work k) {
  const s = Work.side, d = Work.near;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  const axes = (s, V.up, d);
  final out = (V.up * .8 - s * .6).unit;
  final root = p(-34, 6);
  k('box', 'علبة الحساس', 'خفيفة حتى ما تخرب توازن العجلة.', 'تنكسر من فك التاير الغلط.', Role.body, cut: 1).crate(dark, p(8, 0), const V(76, 20, 34), 1.8, gone: const [V.up, V.right], axes: axes);
  k.circuit(k('board', 'اللوحة', 'تصحى كل كم ثانية، تقيس وتدز وترجع تنام.', 'تتلف من مادة لصق البنچر الزيتة.', Role.chip), p(-9, -5, 0), d * -1, s * -1, 28, 34, chips: const [(0, -6, 9), (-6, 9, 5)], seed: 61);
  k('cell', 'البطارية', 'ليثيوم 3 فولت تعيش 5 إلى 10 سنين.', 'تخلص فتختفي العجلة من الشاشة. ما تنبدل وحدها.', Role.spring)
    ..rod(steel, p(29, -7), p(29, -1), 13.4, sides: 32)
    ..rod(lamp, p(29, -1), p(29, .4), 11.6, sides: 30)
    ..box(gold, p(16, 1, 0), const V(16, .6, 4), axes: axes, cut: 0);
  k('press', 'خلية الضغط', 'غشا سيليكون ينحني وية ضغط التاير.', 'فتحتها تنسد من وسخ أو مادة البنچر.', Role.sense)
    ..rod(steel, p(-14, -4, 6), p(-14, 1, 6), 4.4, sides: 20)
    ..rod(dark, p(-14, 1, 6), p(-14, 1.6, 6), 1.2, sides: 12);
  k('accel', 'حساس الدوران', 'يعرف إن العجلة تلف حتى يزيد الإرسال.', 'يخرب فالحساس يبقى نايم.', Role.magnet).box(amber, p(-1, -2.8, -9), const V(5, 2, 5), axes: axes, cut: .3);
  k('aerial', 'الهوائي', 'سلك يدز الرقم براديو 315 أو 433 ميغاهرتز.', 'ينكسر لحامه فالإشارة تضعف.', Role.wire).pipe(gold, [p(-22, -3, -12), p(-22, 4, -13), p(0, 6, -14), p(24, 6, -14), p(42, 4, -13), p(42, 4, 10)], .8, sides: 7, steps: 26);
  k('potting', 'مادة الحشو', 'تحمي القطع من الماي والاهتزاز.', 'تتشقق فتدخل رطوبة.', Role.filter).box(amber, p(8, -8.4, 0), const V(72, 1.2, 30), axes: axes, cut: .3);
  k
    ..at = root
    ..axis = out;
  k('stem', 'السبابة', 'منها تنفخ التاير وبيها مجرى الهواء.', 'ألمنيومها يصدي وينكسر من يم الصامولة.', Role.passage, cut: 118)
    .turn(alloy, [(0, 2.6), (0, 8), (6, 8), (8, 4.6), ...Stock.thread(10, 30, 5, 1.6), (31, 4.2), ...Stock.thread(40, 52, 4.2, 1.4), (53, 3.6), (53, 2.6)], soft: 0, sides: 28);
  k('core', 'بلف السبابة', 'لسان صغير يحبس الهواء.', 'ينفس وتحسبه بنچر. نص دولار يحلها.', Role.move, motion: Slide(out, -2, speed: .7, hard: true))
    ..rod(gold, root + out * 26, root + out * 50, 1.3)
    ..rod(red, root + out * 26, root + out * 29, 2.4)
    ..spring(steel, root + out * 31, root + out * 42, 2, .3, turns: 6);
  k('rim', 'الجنط', 'السبابة تعبر من فتحته.', 'يصدي حوالين الفتحة فيهرب الهواء.', Role.friction, cut: 100).ring(grey, 9, 13, 5.6, 34, sides: 40, soft: .6);
  k('grommet', 'الجلدة', 'تسد بين السبابة والجنط.', 'تيبس. بدّلها كل مرة تنزع التاير.', Role.seal, cut: 118)
    ..turn(rubber, const [(6.2, 5), (6.2, 11), (9, 11), (9, 7), (9, 5)], soft: .5)
    ..ring(rubber, 13, 15, 5, 9, soft: .5);
  k('nut', 'الصامولة', 'تشد السبابة على الجنط بعزم خفيف.', 'الشد الزايد يكسر السبابة.', Role.contact, cut: 118)
    ..ring(steel, 15.2, 17, 5, 10, soft: .2)
    ..nut(steel, 17, 24, 9.4, hole: 5);
  k('cap', 'غطاء السبابة', 'يمنع التراب والماي عن البلف.', 'لا تركّب غطاء حديد على سبابة ألمنيوم، يلزگ.', Role.pins).turn(dark, const [(50, 5.6), (50, 6.8), (62, 6.4), (62, 0), (60, 0), (60, 5.2)], soft: .5);
  k
    ..at = V.zero
    ..axis = V.up;
  k('wave', 'إشارة الراديو', 'مو قطعة: رقم الحساس والضغط والحرارة والبطارية.', 'معدن أو جهاز يشوش عليها يقطعها.', Role.gear);
  for (var i = 0; i < 3; i++) {
    k['wave'].arc(lamp, -.6, .6, 16.0 + i * 9, 17.4 + i * 9, -50, 50, at: p(42, 4, -4), axis: d, soft: .1, sides: 10);
  }
  for (final (id, a) in const [('grommet', 12.0), ('rim', 24.0), ('nut', 38.0), ('core', 62.0), ('cap', 78.0)]) {
    k[id].piece.away = out * a;
  }
  for (final (id, x, y, z) in const [('box', 0.0, -26.0, 0.0), ('potting', 0.0, -12.0, 0.0), ('board', 0.0, 6.0, 0.0), ('press', -6.0, 24.0, 10.0), ('accel', 4.0, 24.0, -6.0), ('cell', 14.0, 14.0, 0.0), ('aerial', 0.0, 40.0, 0.0), ('wave', 26.0, 40.0, 0.0)]) {
    k[id].piece.away = p(x, y, z);
  }
  k.way('air', [p(20, 40, 10), p(0, 26, 10), p(-14, 12, 6), p(-14, 2, 6)]);
}

/// A tiny mass on springs that feels every movement, or only a [crash].
void _motion(Work k, {bool crash = false}) {
  const x = V.front, z = V.right;
  k('box', 'العلبة', crash ? 'مربوطة بحديد المقدمة أو الباب حتى توصلها الضربة أول شي.' : 'مربوطة زين بنص السيارة حتى تحس بكل حركة.', crash ? 'تنعوج أو تصدي، أو برغيها يرتخي.' : 'برغيها يرتخي فالقراءة ترجف.', Role.body, cut: 1).crate(alloy, const V(0, -34, 0), const V(130, 30, 92), 2.6, gone: const [V.up, V.right, V.front]);
  for (final a in const [-74.0, 74.0]) {
    k['box'].box(alloy, V(a, -46, 0), const V(22, 5, 30), cut: 2);
    k.bolt(k['box'], V(a * 1.04, -43.4, 0), V.up, 3.6, 18);
  }
  final sheet = k('board', 'لوحة الحساس', crash ? 'تقرر إذا الضربة قوية وتخبر كمبيوتر الإيرباگ.' : 'تجمع القراءات وتدزها على شبكة CAN.', crash ? 'ماي المطر والغسل ياكل خطوطها.' : 'رطوبة أرضية السيارة تاكل خطوطها.', Role.chip);
  k.circuit(sheet, const V(0, -34, 0), x, z * -1, 116, 78, chips: const [(-32, 14, 14), (34, 18, 10), (36, -18, 8)], seed: 71);
  k('chip', 'شريحة الحركة', 'بگد ظفر الإصبع، وبداخلها ميكانيك كامل.', 'تتلف من ضربة قوية أو كهرباء زايدة.', Role.contact)
    ..box(dark, const V(-4, -31, 4), const V(18, 4, 18), cut: .5)
    ..box(steel, const V(-4, -28.7, 4), const V(10, .8, 10), cut: 0);
  k('beam', 'التكبير', 'مو قطعة: اللي فوق هو نفس الشريحة مكبّرة مئات المرات.', 'ما بيه عطل.', Role.filter);
  for (final (a, c) in const [(-1.0, -1.0), (1.0, -1.0), (1.0, 1.0), (-1.0, 1.0)]) {
    k['beam'].rod(lamp, V(-4 + a * 5, -28, 4 + c * 5), V(a * 48, 18, c * 34), .5, sides: 5, cut: 0);
  }
  // the inside of the chip, many hundred times larger
  k('frame', 'إطار السيليكون', 'محفور من قطعة وحدة بالضوء والحامض.', 'يتشقق من سقطة.', Role.friction)
    ..box(blue, const V(0, 20, -36), const V(104, 8, 6), cut: .6)
    ..box(blue, const V(0, 20, 36), const V(104, 8, 6), cut: .6)
    ..box(blue, const V(-49, 20, 0), const V(6, 8, 66), cut: .6)
    ..box(blue, const V(49, 20, 0), const V(6, 8, 66), cut: .6)
    ..box(grey, const V(0, 14.6, 0), const V(104, 2, 78), cut: .4);
  const go = Slide(x, 5, speed: 1.6);
  k('mass', 'الكتلة المعلّقة', 'تتأخر عن السيارة من تتحرك، وهذا التأخر هو القياس.', 'تلزگ من رطوبة أو ضربة فتثبت القراءة.', Role.move, motion: go).box(gold, const V(0, 21, 0), const V(52, 7, 34), cut: .6);
  final teeth = k('fingers', 'المشط المتحرك', 'أسنانه تقرب وتبعد عن المشط الثابت.', 'سن ينكسر فالحساسية تنقص.', Role.sense, motion: go), fixed = k('combs', 'المشط الثابت', 'وية المتحرك يصير مكثف تتغيّر سعته بالمسافة.', 'غبار ميكروي يسوي تماس.', Role.pins);
  for (var i = 0; i < 9; i++) {
    final a = -22.0 + i * 5.5;
    for (final c in const [-1.0, 1.0]) {
      teeth.box(gold, V(a, 21, c * 22), const V(1.5, 5, 12), cut: 0);
      fixed.box(steel, V(a + 2.7, 21, c * 26.4), const V(1.5, 5, 13), cut: 0);
    }
  }
  final arms = k('springs', 'النوابض الميكروية', 'أرفع من الشعرة، تمسك الكتلة وترجعها للنص.', 'تنكسر من سقطة فالحساس يموت.', Role.spring, motion: const Slide(x, 2.4, speed: 1.6));
  for (final a in const [-1.0, 1.0]) {
    for (final c in const [-9.0, 9.0]) {
      arms.pipe(copper, [V(a * 26, 21, c), V(a * 32, 21, c), V(a * 32, 21, c + 5), V(a * 38, 21, c + 5), V(a * 38, 21, c), V(a * 46, 21, c)], .9, sides: 6, smooth: false);
    }
  }
  if (!crash) {
    k('gyro', 'قرص اللف (الجايرو)', 'يهتز دايماً، ومن السيارة تلف ينحرف شوية.', 'اهتزازه يضعف فيطلع كود معدل الدوران.', Role.magnet, motion: Sway(const V(-32, -31, -14), V.up, .5, speed: 3))
      ..box(green, const V(-32, -30.8, -14), const V(13, 3.4, 13), cut: .4)
      ..disc(gold, -29, -28.2, 4.6, at: const V(-32, 0, -14), axis: V.up);
  }
  k('arrows', 'اتجاهات القياس', crash ? 'مو قطعة: الجهة اللي تجي منها الضربة.' : 'مو قطعة: قدام، جنب، واللف حوالين نفسها.', 'العلبة راكبة بالمقلوب تعكسها.', Role.passage)
    ..rod(red, const V(-60, 44, 0), const V(54, 44, 0), 1.6)
    ..rod(red, const V(54, 44, 0), const V(66, 44, 0), 5, r2: .4)
    ..rod(blue, const V(0, 44, -44), const V(0, 44, 44), 1.6)
    ..rod(blue, const V(0, 44, 44), const V(0, 44, 56), 5, r2: .4);
  k.plug(const V(65, -34, 0), x, on: 'box', wiring: crash ? 'سلكين ملفوفين على بعض من كمبيوتر الإيرباگ، وفيشتهن صفرة.' : '12 فولت، أرضي، وسلكين شبكة CAN.', pins: crash ? 2 : 4);
  for (final (id, y, a) in const [('box', -26.0, 0.0), ('board', -10.0, 0.0), ('chip', 4.0, 0.0), ('gyro', 4.0, 0.0), ('beam', 4.0, 0.0), ('frame', 14.0, 0.0), ('combs', 34.0, 0.0), ('springs', 46.0, 0.0), ('fingers', 58.0, 0.0), ('mass', 58.0, 0.0), ('arrows', 76.0, 0.0), ('plug', -26.0, 16.0), ('wires', -26.0, 16.0)]) {
    if (k.has(id)) k[id].piece.away = V(a, y, 0);
  }
}
