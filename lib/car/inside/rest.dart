import 'dart:math' as math;

import 'stock.dart';
import 'work.dart';

/// Parts that everybody sees on a car and that hardly any code names: the wheel, the belt, the silencer.
const restParts = <Inside>[
  Inside(
    'wheel', 'العجلة والتاير', _wheel,
    works: 'التاير مو بس مطاط: طبقات خيوط وأحزمة فولاذ ملفوفة على حبلين قويين. الهواء المضغوط هو اللي يشيل السيارة، والمطاط يلزم الأرض ويطلّع الماي من حزوزه.',
    checks: [
      'عمق الحزوز أقل من 1.6 ملم: بدّل التاير. وللمطر الأحسن فوق 3 ملم.',
      'أكل من النص: هواء زايد. من الجانبين: هواء ناقص. من جهة وحدة: ميزان.',
      'تاريخ الصنع أربع أرقام بالجانب: 2319 يعني الأسبوع 23 من سنة 2019.',
      'رجفة بالستيرن على سرعة 100: ترصيص. انتفاخ بالجانب: بدّله قبل ما تسافر.',
    ],
  ),
  Inside(
    'cv_joint', 'عمود العجلة (العكس)', _axle,
    works: 'يوصّل العزم من الگير للعجلة وهي تلف وتصعد وتنزل. بكل نهاية جوزة: الخارجية بست كرات تسمح للعجلة تلف، والداخلية بثلاث بكرات تتزحلگ وية السسبنشن.',
    checks: [
      'طگطگة وأنت تلف على الآخر: الجوزة الخارجية.',
      'رجفة وية الدعسة وتروح من ترفع رجلك: الجوزة الداخلية.',
      'شحم مرشوش على الجنط من داخل: الجلدة مشقوقة.',
      'الجلدة انشقت وبعده ماكو صوت: بدّل الجلدة والشحم بس، أرخص هواي من الجوزة.',
    ],
  ),
  Inside(
    'arm', 'ذراع العجلة (المقص)', _arm,
    works: 'يمسك العجلة من تحت ويخليها تصعد وتنزل بدون ما تروح لقدام ولا لورا. يلف على جلدتين يم الشاصي، ونهايته كرة بجوزة حتى العجلة تلف.',
    checks: [
      'ارفع العجلة وهزها من فوق وتحت: أي حركة تعني الكرة ماكلة.',
      'طگة وية الطسات الصغيرة: الجلد أو مسمار البالانس.',
      'تاير ياكل من جهة وحدة أو السيارة تسحب: الجلد، وبعد التبديل ميزان.',
      'شد براغي الجلد والسيارة نازلة على عجلاتها، مو وهي مرفوعة، وإلا تتمزق بسرعة.',
    ],
  ),
  Inside(
    'belt_drive', 'قايش المحرك والشدّاد', _belt,
    works: 'بكرة الكرنك تدوّر قايش واحد طويل، والقايش يدوّر الدينمو وطرمبة الماي وكمبروسر المكيّف. الشدّاد بيه سبرنگ يبقي القايش مشدود مهما انمط.',
    checks: [
      'صفير أول التشغيل أو وية الماي: القايش قديم أو الشدّاد ضعيف.',
      'لف القايش وشوف بطنه: شقوق هواي أو قطع طايحة يعني بدّله.',
      'مؤشر الشدّاد لازم بين العلامتين والمحرك واقف.',
      'انقطع وأنت تمشي: لمبة البطارية تشتعل والحرارة تصعد. اوقف مباشرة.',
    ],
  ),
  Inside(
    'oil_filter', 'فلتر الزيت', _oilFilter,
    works: 'الزيت يدخل من الفتحات الصغيرة يم الحافة، يعبر من الورق لداخل، ويرجع للمحرك من النص. إذا انسد الورق أو الزيت ثخين بالبرد، صمام التجاوز ينفتح حتى ما يبقى المحرك بدون زيت.',
    checks: [
      'بدّله وية كل تبديل زيت.',
      'زيّت الجلدة الجديدة بإصبعك، وشدّه بالإيد بس: ثلاث أرباع لفة بعد ما تلامس.',
      'تأكد الجلدة القديمة طلعت وية الفلتر القديم. جلدتين فوق بعض يفضّون الزيت كله.',
      'طگطگة أول ثانيتين وتروح: جلدة منع الرجوع تالفة.',
    ],
  ),
  Inside(
    'intercooler', 'الانتركولر', _intercooler,
    works: 'التيربو يكبس الهواء فيحمى فوق 120 درجة، والهواء الحار خفيف. هنا يمر بمجاري رفيعة وهواء الطريق يبرّده من برا، فيدخل للمحرك أبرد وأثقل والعزم يزيد.',
    checks: [
      'هسهسة وية الدعسة وعزم ناقص: هوز مشقوق أو كلبس راخي.',
      'شوية زيت بداخله طبيعي. إذا يتجمّع هواي فشوف التيربو.',
      'سد نهاياته وانفخه بضغط 1 بار داخل الماي، والفقاعات تبيّن الثقب.',
      'اغسل وجهه بماي خفيف. الضغط العالي يعوج الزعانف.',
    ],
  ),
  Inside(
    'condenser', 'كوندنسر المكيّف', _condenser,
    works: 'الغاز يجي من الكمبروسر حار ومضغوط. يمشي يمين ويسار بمجاري رفيعة وينزل، وهواء المروحة ياخذ حرارته فيصير سائل. المجفف بالجنب يسحب الرطوبة منه.',
    checks: [
      'المكيّف يبرّد وأنت تمشي وما يبرّد بالزحام: مروحة أو كوندنسر مسدود بالتراب.',
      'بقعة زيت على الزعانف: من هنا يسرّب الغاز.',
      'إذا انفتحت الدورة للهواء فترة، بدّل المجفف وياها.',
      'الضغط العالي يكون بالصيف تقريباً 14 إلى 18 بار. فوق 25 بار: التبريد ضعيف أو الغاز زايد.',
    ],
  ),
  Inside(
    'manifold', 'مجمّع العادم والوصلة المرنة', _manifold,
    works: 'يلم عادم كل السلندرات بأنبوب واحد ويوديه لدبة البيئة. المحرك يرجف والأنبوب ثابت بالشاصي، فالوصلة المرنة تاخذ الرجفة بينهم.',
    checks: [
      'تكتكة والمحرك بارد وتخف من يحمى: برغي مكسور أو جلدة المجمّع.',
      'خط أسود يم الجلدة يبيّن مكان التسريب.',
      'تسريب قبل حساس الأوكسجين يدخّل هواء، فيطلع كود خليط فقير والبنزين سليم.',
      'سد أنبوب العادم بخرقة ثواني: إذا سمعت نفخ من تحت، أكو ثقب.',
    ],
  ),
  Inside(
    'muffler', 'دبة الصوت', _muffler,
    works: 'العادم يدخل من أنبوب مثقّب ويتوزع على غرف. الصوت ينضرب بالجدران ويرجع عكس نفسه فيختفي، وصوف الزجاج ياكل الباقي.',
    checks: [
      'الصوت علا فجأة: ثقب بالدبة أو وصلة انفكت.',
      'خشخشة وية الهز: جدار داخلي انكسر.',
      'ماي ينقط منها أول التشغيل طبيعي. يبقى بيها فيصديها من داخل إذا كل مشاويرك قصيرة.',
      'المحرك مكتوم وما يسحب: الدبة أو الكتلايزر مسدود، قيس ضغط العادم.',
    ],
  ),
  Inside(
    'radar', 'رادار المسافة', _radar,
    works: 'يدز موجات راديو 77 غيغاهرتز لقدام ويستلم اللي يرجع من السيارات. وقت الرجوع يعطيه المسافة، وتغيّر الموجة يعطيه السرعة. على أساسه يشتغل مثبّت السرعة والبريك التلقائي.',
    checks: [
      'رسالة «الرادار محجوب»: امسح الطين والثلج عن الغطاء أول شي.',
      'بعد تبديل الدعامية أو ضربة خفيفة ينراد عيار، درجة وحدة تخليه يشوف المسرب الثاني.',
      'لا تركّب شعار أو لزگة معدن قدامه.',
      'شيّك الفيوز والفيشة قبل القطعة، هي غالية.',
    ],
  ),
];

V _at(double x, double y, [double z = 0]) => Work.side * x + V.up * y + Work.near * z;
const _axes = (Work.side, V.up, Work.near);

/// Gives every piece its place when the part is taken apart: to the right, up, and towards the eye.
void _spread(Work k, Map<String, (double, double, double)> to) {
  for (final MapEntry(key: id, value: (x, y, z)) in to.entries) {
    k[id].piece.away = _at(x, y, z);
  }
}

void _wheel(Work k) {
  final a = (Work.near * .80 + Work.side * .60).unit, turn = Spin(V.zero, a, .35);
  final (_, u, w) = around(a);
  k
    ..axis = a
    ..soft = .5
    ..grain = .2;
  V p(double h, double angle, double r) => a * h + (u * math.cos(angle) + w * math.sin(angle)) * r;
  // a skin of the tyre from one edge over the top to the other one, so far inside its outer line
  const line = [(-28.0, 69.0), (-33.0, 75.0), (-36.0, 83.0), (-34.5, 91.0), (-28.0, 96.0), (28.0, 96.0), (34.5, 91.0), (36.0, 83.0), (33.0, 75.0), (28.0, 69.0)];
  (double, double) inwards((double, double) q, double by) {
    final x = q.$1 - q.$1.clamp(-24.0, 24.0), y = q.$2 - 82, l = math.sqrt(x * x + y * y);
    return (q.$1 - x / l * by, q.$2 - y / l * by);
  }

  List<(double, double)> skin(double from, double to) => [for (final q in line) inwards(q, from), for (final q in line.reversed) inwards(q, to)];
  final tread = k('tread', 'المداس', 'مطاط قاسي بيه حزوز تطلّع الماي من تحته.', 'يخلص أو ييبس، فالسيارة تزلگ بالمطر.', Role.friction, cut: 128, motion: turn)
    ..turn(rubber, const [(-34, 99), (-34, 102.4), (-31, 104.4), (-22, 105.2), (-22, 101), (-19, 101), (-19, 105.4), (-8, 105.8), (-8, 101), (-4, 101), (-4, 105.9), (4, 105.9), (4, 101), (8, 101), (8, 105.8), (19, 105.4), (19, 101), (22, 101), (22, 105.2), (31, 104.4), (34, 102.4), (34, 99)], sides: 72, soft: .3);
  final (from, to) = tread.gap(a);
  for (var i = 0; i < 48; i++) {
    final angle = 2 * math.pi * i / 48, open = (angle - from) % (2 * math.pi) < to - from, out = (p(0, angle, 1)).unit;
    for (final h in const [-27.5, -13.5, 13.5, 27.5]) {
      tread.box(dark, p(h, angle, h.abs() > 20 ? 104.6 : 105.4), V(1.3, 1.2, h.abs() > 20 ? 8 : 9), axes: (a.cross(out), out, a), cut: 0, lift: .5, gone: open);
    }
  }
  k('nylon', 'حزام النايلون', 'يلم الأحزمة على السرعات العالية.', 'ينفصل من السرعة والحر.', Role.spring, cut: 112, motion: turn).winding(-29, 29, 97.2, 98.8, turns: 26, layers: 1, stuff: orange, between: amber);
  k('belts', 'أحزمة الفولاذ', 'أسلاك فولاذ متقاطعة تثبّت شكل المداس.', 'تنفصل من طسة قوية، فيصير انتفاخ ورجفة.', Role.wire, cut: 96, motion: turn).winding(-27, 27, 95.6, 97.2, turns: 20, layers: 1, stuff: steel);
  k('ply', 'خيوط الهيكل', 'تمتد من حافة لحافة وتتحمل ضغط الهواء.', 'تنقطع من ضربة رصيف، فيطلع انتفاخ بالجانب.', Role.contact, cut: 78, motion: turn).turn(amber, skin(.9, 2.2), sides: 72, soft: .2);
  k('liner', 'البطانة', 'مطاط ما يعبر منه الهواء، بدل الچوب القديم.', 'تنهرس من المشي والتاير فاضي.', Role.seal, cut: 60, motion: turn).turn(blue, skin(2.4, 3.6), sides: 72, soft: .2);
  final side = k('side', 'الجانب', 'ينثني وية كل لفة، ومكتوب عليه القياس وتاريخ الصنع.', 'أضعف مكان بالتاير: الجرح بيه ما يتصلّح.', Role.body, cut: 122, motion: turn);
  for (final s in const [1.0, -1.0]) {
    final wall = [(s * 29.0, 67.6), (s * 34.4, 74.4), (s * 37.6, 83.0), (s * 36.6, 92.0), (s * 34.2, 99.0), (s * 31.0, 97.4), (s * 34.4, 91.0), (s * 35.6, 83.0), (s * 32.8, 75.4), (s * 27.6, 69.4)];
    side.turn(rubber, s > 0 ? wall.reversed.toList() : wall, sides: 72, soft: .3);
  }
  for (final h in const [1.0, -1.0]) {
    (h > 0 ? k('bead', 'حبل الحافة', 'أسلاك فولاذ تمسك التاير بالجنط.', 'ينعوج من الفك الغلط فيهرب الهواء.', Role.magnet, motion: turn) : k['bead']).seal(h * 29, 70.6, 1.9, stuff: copper, sides: 64);
  }
  k('rim', 'الجنط', 'يشيل التاير، والهواء محبوس بيناتهم.', 'ينعوج من طسة أو تصدي حافته، فينقص الهواء كل كم يوم.', Role.passage, cut: 54, motion: turn)
      .turn(alloy, const [(-31, 69), (-31, 72), (-29.6, 72), (-29, 67), (-20, 66), (-14, 60), (4, 60), (10, 66), (29, 67), (29.6, 72), (31, 72), (31, 69), (28, 64.4), (11, 63.4), (5, 57.4), (-15, 57.4), (-21, 63.4), (-28, 64.4)], sides: 72, soft: .5);
  final arms = k('spokes', 'أذرع الجنط', 'توصّل الحمل من النص للحافة.', 'تنشق من ضربة قوية، ولحامها خطر.', Role.body, motion: turn);
  for (final t in const [-10.0, 10.0]) {
    arms.blades(alloy, V.zero, a, 15, 64.4, 12, 24, 5, thick: 5.4, turn: t, top: (t) => 23 + 4 * t, foot: (t) => 12 + 6 * t, steps: 3);
  }
  arms
    ..ring(alloy, 8, 23, 7, 20, soft: 1)
    ..ring(dark, 7.6, 8.2, 7.2, 19);
  final nuts = k('nuts', 'الصواميل', 'تشد العجلة على الهب، وعزمها بين 100 و120 نيوتن متر بأغلب السيارات.', 'ترتخي بعد تبديل التاير. ارجع شيّكها بعد 50 كيلو.', Role.contact, motion: turn);
  for (var i = 0; i < 5; i++) {
    nuts.nut(steel, 0, 6, 3.5, at: p(22.6, 2 * math.pi * i / 5 + .2, 13.4), axis: a);
  }
  k('cap', 'غطاء النص', 'يحمي الهب من التراب والماي.', 'تنكسر مشابكه فيطيح.', Role.filter, motion: turn)
    ..disc(dark, 21, 25, 8, top: 7)
    ..disc(lamp, 25, 25.6, 3.4);
  final edge = k['rim'].gap(a).$2 + .16, s = p(20, edge, 62), out = p(0, edge, 1).unit;
  k('valve', 'السبابة وحساس الضغط', 'منها تنفخ التاير، والحساس بداخل يخبر السيارة بالضغط.', 'جلدتها تيبس فتنفّس، أو بطارية الحساس تخلص.', Role.sense, motion: turn)
    ..rod(rubber, s + out * 2, s + a * 9 - out * 2, 2.6)
    ..rod(gold, s + a * 9 - out * 2, s + a * 17 - out * 4, 1.5)
    ..box(dark, p(13, edge + .05, 70), const V(13, 6, 9), axes: (a.cross(out), out, a), cut: 1.2)
    ..box(green, p(13, edge + .05, 73.2), const V(9, .5, 5), axes: (a.cross(out), out, a), cut: 0);
  final far = k['rim'].gap(a).$1 - .5, o = p(0, far, 1).unit;
  k('weight', 'وزن الترصيص', 'كم غرام توازن العجلة حتى ما ترجف.', 'يطيح فترجف السيارة على السرعة.', Role.move, motion: turn).box(steel, p(31.6, far, 69.4), const V(13, 4.4, 2.6), axes: (a.cross(o), o, a), cut: .8);
  for (final (id, far) in const [('side', -150.0), ('tread', -104.0), ('nylon', -72.0), ('belts', -42.0), ('ply', -8.0), ('liner', 26.0), ('bead', 52.0), ('rim', 92.0), ('weight', 112.0), ('valve', 118.0), ('spokes', 134.0), ('nuts', 166.0), ('cap', 186.0)]) {
    k[id].piece.away = a * far;
  }
}

void _axle(Work k) {
  const s = Work.side, turn = Spin(V.zero, Work.side, .6);
  final (_, u, w) = around(s);
  k
    ..axis = s
    ..soft = .5;
  V p(double h, double angle, double r) => s * h + (u * math.cos(angle) + w * math.sin(angle)) * r;
  k('nut', 'صامولة الهب', 'تشد الجوزة بالهب والبيرنگ.', 'عزمها عالي، فوق 200 نيوتن متر. إذا ارتخت يخرب البيرنگ.', Role.contact, motion: turn)
    ..nut(steel, -123, -112, 17, hole: 8)
    ..ring(steel, -112, -109, 8, 18);
  k('bell', 'بيت الجوزة الخارجية', 'كوب بيه ست مجاري للكرات، وسنونه تدخل بالهب.', 'مجاريه تنحفر فيبدي يطگطگ باللفة.', Role.passage, cut: 124, motion: turn)
    ..turn(steel, const [(-128, 0), (-128, 7.6), (-92, 8), (-90, 14), (-84, 18), (-78, 30), (-46, 31), (-46, 27), (-74, 26), (-80, 18), (-80, 0)], sides: 44)
    ..cog(steel, -108, -93, 9.8, 24, hole: 7, whole: true);
  k('ring', 'حلقة أسنان الـABS', 'أسنانها تمر يم حساس سرعة العجلة.', 'تصدي وتنشق، فيطلع كود حساس سرعة العجلة وهو سليم.', Role.gear, cut: 118, motion: turn).cog(iron, -63, -55, 37, 40, hole: 31, deep: 3);
  final balls = k('balls', 'الكرات الست', 'توصّل العزم مهما كانت الزاوية.', 'تتآكل إذا دخل رمل بالشحم.', Role.bearing, motion: turn);
  for (var i = 0; i < 6; i++) {
    balls.ball(lamp, p(-62, i * math.pi / 3, 20.4), 5.8, sides: 16);
  }
  k('cage', 'القفص', 'يخلي الكرات بنص الزاوية دايماً.', 'يتكسر فالجوزة تتفكك.', Role.body, cut: 96, motion: turn).ring(gold, -67, -57, 18.6, 21.8);
  k('inner', 'النجمة الداخلية', 'مركّبة على العمود وتدفع الكرات.', 'مجاريها تنحفر وية العمر.', Role.move, motion: turn).cog(alloy, -70, -54, 17.4, 6, hole: 8, deep: 4, turn: math.pi / 6);
  k('clip', 'حلقة القفل', 'تمنع العمود يطلع من الجوزة.', 'تنط من مكانها إذا ركبت غلط.', Role.spring, motion: turn).ring(red, -53.4, -51.4, 8.2, 11);
  k('shaft', 'العمود', 'فولاذ مقسّى، وسنون بالطرفين.', 'ينعوج من حادث فترجف السيارة.', Role.body, motion: turn)
    ..turn(iron, const [(-72, 0), (-72, 7.8), (-52, 7.8), (-50, 9.6), (-12, 9.6), (-8, 8.2), (38, 8.2), (42, 9.6), (64, 9.6), (66, 7.8), (88, 7.8), (88, 0)])
    ..cog(steel, -71, -53, 8.5, 22, hole: 6)
    ..cog(steel, 67, 87, 8.5, 22, hole: 6);
  k('damper', 'وزن منع الرجفة', 'كتلة على مطاط تسكت الاهتزاز.', 'مطاطه ينفك فيتزحلگ على العمود.', Role.magnet, cut: 110, motion: turn)
    ..ring(iron, 2, 24, 11, 18)
    ..ring(rubber, 0, 26, 8.2, 11);
  final boot = k('boot', 'جلدة الشحم', 'أكورديون مطاط يحبس الشحم ويمنع الرمل.', 'تنشق من العمر، وهي أول سبب لخراب الجوزة.', Role.seal, cut: 110, motion: turn);
  for (final (a, b, wide, narrow) in const [(-45.0, -13.0, 31.0, 11.0), (62.0, 42.0, 31.0, 11.0)]) {
    final n = a < 0 ? 9 : 7, way = [for (var i = 0; i <= n; i++) (a + (b - a) * i / n, wide + (narrow - wide) * i / n + (i == 0 || i == n ? 0 : (i.isEven ? 2.6 : -2.2)))], back = [for (final (h, r) in way.reversed) (h, r - 1.5)];
    boot.turn(rubber, a < b ? [...way, ...back] : [...way.reversed, ...back.reversed], sides: 44, soft: .3);
  }
  k('grease', 'الشحم', 'شحم خاص بالموليبدنوم يتحمل ضغط عالي.', 'يطلع من شق الجلدة ويدخل بمكانه رمل وماي.', Role.filter, cut: 84, motion: turn)
    ..turn(amber, const [(-50, 11), (-50, 24), (-42, 23), (-32, 15), (-32, 10)])
    ..turn(amber, const [(54, 10), (54, 15), (62, 23), (68, 24), (68, 10)]);
  final clamps = k('clamps', 'الكلبسات', 'تشد الجلدة من الجهتين.', 'ترتخي فينقط الشحم.', Role.pins, motion: turn);
  for (final (h, r) in const [(-45.6, 31.4), (-13.4, 11.2), (42.4, 11.2), (63.0, 31.4)]) {
    clamps
      ..ring(steel, h - 2, h + 2, r, r + 1.1)
      ..box(steel, p(h, .9, r + 2), const V(4, 2.4, 5), axes: (s, p(0, .9, 1), s.cross(p(0, .9, 1))), cut: .5);
  }
  final tripod = k('tripod', 'الثلاثي والبكرات', 'ثلاث بكرات على إبر، تتزحلگ بمجاريها من العجلة تصعد وتنزل.', 'تنحفر فترجف السيارة وية الدعسة.', Role.coil, motion: turn)..ring(steel, 71, 85, 7.8, 13);
  for (var i = 0; i < 3; i++) {
    final a = i * 2 * math.pi / 3 + .5;
    tripod
      ..rod(steel, p(78, a, 11), p(78, a, 26), 4, sides: 14)
      ..rod(gold, p(78, a, 15), p(78, a, 24), 8, sides: 26, cut: 1);
  }
  k('tulip', 'بيت الجوزة الداخلية', 'ياخذ العزم من الگير، والبكرات تمشي بداخله.', 'مجاريه تتآكل وية الكيلومترات.', Role.body, cut: 124, motion: turn)
    ..turn(iron, const [(100, 0), (100, 27), (62, 27), (62, 31), (100, 31), (106, 22), (110, 12), (140, 11), (140, 0)], sides: 44)
    ..cog(steel, 122, 139, 12.4, 26, hole: 9, whole: true);
  k('seal', 'جلدة الگير', 'تلم على العمود وتمنع زيت الگير يطلع.', 'تنقط زيت إذا انسحب العمود بالقوة.', Role.heater, cut: 112)
    ..ring(rubber, 112, 119, 12, 20)
    ..ring(steel, 111.4, 119.6, 20, 21.4);
  _spread(k, const {
    'nut': (-62, 0, 0), 'ring': (-34, 62, 0), 'bell': (-38, 0, 0), 'cage': (-20, 66, 0), 'balls': (12, 66, 0), 'inner': (36, 62, 0), 'clip': (44, 44, 0), 'shaft': (0, 0, 0), 'damper': (0, -40, 0), 'boot': (0, -78, 0), //
    'grease': (0, -78, 0), 'clamps': (0, -78, 30), 'tripod': (8, 62, 0), 'tulip': (46, 0, 0), 'seal': (76, 0, 0),
  });
}

void _arm(Work k) {
  // leaned to the eye, so that one looks at it from above
  final up = (V.up * .84 + Work.near * .54).unit, near = (Work.near * .84 - V.up * .54).unit;
  V p(double x, double y, [double z = 0]) => Work.side * x + up * y + near * z;
  final ball = p(88, 0, 10), front = p(-62, 0, 46), rear = p(-72, 0, -66), pivot = (front - rear).unit;
  final swing = Sway(V.mix(front, rear, .5), pivot, -.10, speed: .8);
  final lift = Slide(up, 14, speed: .8);
  k.soft = .6;
  // pressed out of sheet: an outline that runs along both legs
  final plate = k('plate', 'جسم الذراع', 'حديد مكبوس أو ألمنيوم يشيل العجلة.', 'ينعوج من طسة قوية أو رصيف، فالميزان ما ينضبط.', Role.body, motion: swing);
  final edge = smoothLine([p(76, 0, 24), p(20, 0, 42), p(-34, 0, 60), p(-50, 0, 46), p(-34, 0, 30), p(-18, 0, 6), p(-34, 0, -30), p(-54, 0, -58), p(-58, 0, -76), p(-36, 0, -72), p(-4, 0, -40), p(36, 0, -18), p(78, 0, -6), p(90, 0, 8), p(76, 0, 24)], 44);
  plate
    ..plate(iron, edge.sublist(0, edge.length - 1), up * 9)
    ..rod(dark, p(18, 4.2, 8), p(18, 5, 8), 9, sides: 24, cut: 0)
    ..rod(dark, p(46, 4.2, 6), p(46, 5, 6), 6, sides: 20, cut: 0);
  for (final (at, r) in [(front, 15.0), (rear, 17.0)]) {
    plate.ring(iron, -14, 14, r, r + 3, at: at, axis: pivot, sides: 32);
  }
  k('bush', 'الجلدة الأمامية', 'تلوي وترجع، فالذراع يلف بدون شحم ولا صوت.', 'تتشقق وتنفصل، فتطگ وية الطسات والتاير ياكل.', Role.seal, cut: 128).ring(rubber, -15, 15, 7, 15, at: front, axis: pivot, soft: 2);
  k('bush2', 'الجلدة الخلفية', 'أنعم من الأمامية وبيها فراغات، تاخذ ضربة الطسات لقدام وورا.', 'تنفس زيتها أو تنقطع، والستيرن يرتخي بالبريك.', Role.friction, cut: 128)
    ..ring(rubber, -16, 16, 13, 17, at: rear, axis: pivot, soft: 1.5)
    ..ring(amber, -12, 12, 10.6, 13, at: rear, axis: pivot)
    ..ring(rubber, -15, 15, 7, 10.6, at: rear, axis: pivot);
  k('sleeve', 'الجلبة الحديد', 'تنشد بالشاصي وتبقى واقفة، والمطاط يلف حواليها.', 'تصدي وتلزگ بالبرغي.', Role.pins)
    ..ring(steel, -19, 19, 4.6, 7, at: front, axis: pivot)
    ..ring(steel, -19, 19, 4.6, 7, at: rear, axis: pivot);
  final bolts = k('bolts', 'براغي الشاصي', 'تثبّت الذراع بالشاصي.', 'إذا انشدت والسيارة مرفوعة تتمزق الجلد.', Role.contact);
  for (final at in [front, rear]) {
    k.bolt(bolts, at + pivot * 20, pivot, 4.2, 48);
  }
  final frame = k('frame', 'ماسك الشاصي', 'الذراع معلّق بيناته.', 'يصدي وتوسع فتحته.', Role.passage);
  for (final at in [front, rear]) {
    frame
      ..box(red, at + pivot * 23.5 * (at == front ? -1 : 1) + p(-3, 4), const V(34, 42, 3.4), axes: (Work.side, up, pivot), cut: 1)
      ..box(red, at + p(-22, 4), V(3.4, 42, 44), axes: (Work.side, up, pivot), cut: 1);
  }
  k
    ..at = ball
    ..axis = up;
  k('house', 'بيت الكرة', 'كوب حديد مكبوس بنهاية الذراع.', 'يوسع فترگص العجلة.', Role.spring, cut: 126, motion: lift).turn(steel, const [(-16, 0), (-16, 12), (-13, 17), (8, 17), (11, 14), (11, 11), (5, 14), (-10, 14), (-13, 10), (-13, 0)]);
  k('seat', 'مقعد البلاستك', 'تزلگ عليه الكرة بدون لعب.', 'ينبري فيصير لعب وطگة خفيفة.', Role.bearing, cut: 112, motion: lift).turn(white, const [(-12.6, 0), (-12.6, 9.6), (-9.6, 13.4), (4.6, 13.4), (7, 11.4), (5, 10), (0, 11.2), (-6, 9.4), (-10, 5), (-11.2, 0)], soft: .2);
  k('ball', 'الكرة ومسمارها', 'تخلي العجلة تلف وتصعد بنفس الوقت.', 'إذا انفلتت تنام العجلة والسيارة تمشي. لا تأجلها.', Role.move, motion: lift)
    ..ball(lamp, ball, 11, sides: 26)
    ..turn(steel, const [(8, 0), (8, 6), (22, 7.4), (38, 5.2), (40, 4.2), (52, 4.2), (52, 0)]);
  k('boot', 'جلدة الكرة', 'تحبس الشحم وتمنع التراب.', 'تنشق فيدخل رمل وتخلص الكرة بأشهر.', Role.filter, cut: 118, motion: lift).turn(rubber, const [(10, 12.6), (10, 16), (14, 19.4), (18, 18), (23, 9.6), (23, 7.4), (20, 7.4), (17, 15), (14, 16.4), (12, 12.6)], soft: .8);
  k('grease', 'الشحم', 'يكفي عمر الكرة كله إذا الجلدة سليمة.', 'ينغسل بالماي من تنشق الجلدة.', Role.heater, cut: 100, motion: lift).turn(amber, const [(9, 7), (9, 11.6), (13, 15.4), (16, 14), (18, 8.6), (18, 7)], soft: .4);
  k('knuckle', 'ركبة العجلة', 'تشيل الهب والبيرنگ، والمسمار يدخل بيها.', 'فتحتها توسع إذا ارتخت الصامولة.', Role.magnet, cut: 128, motion: lift)
    ..ring(alloy, 24, 38, 7, 18)
    ..ring(alloy, 37.6, 38.4, 5.4, 12);
  k('nut', 'صامولة التاج', 'تسحب المسمار داخل الركبة.', 'بدّلها وية كل فك.', Role.gear, motion: lift)
    ..nut(steel, 39, 46, 9, hole: 4.2)
    ..ring(steel, 46, 49.6, 4.2, 7);
  k('pin', 'المسمار المشقوق', 'يمنع الصامولة تنفتح وحدها.', 'نسيانه يعني عجلة تنفلت.', Role.wire, motion: lift)
    ..rod(gold, ball + up * 48 - Work.side * 10, ball + up * 48 + Work.side * 10, 1)
    ..ball(gold, ball + up * 48 + Work.side * 11, 2);
  _spread(k, const {
    'plate': (0, 0, 0), 'bush': (-52, 0, 10), 'bush2': (-52, 0, -10), 'sleeve': (-88, 0, 0), 'bolts': (-88, 40, 0), 'frame': (-136, 0, 0), //
    'house': (34, -26, 0), 'seat': (34, 0, 0), 'ball': (34, 34, 0), 'grease': (72, 46, 0), 'boot': (72, 46, 0), 'knuckle': (34, 72, 0), 'nut': (34, 88, 0), 'pin': (34, 108, 0),
  });
}

void _belt(Work k) {
  const d = Work.near, r = Work.side;
  V p(double x, double y, [double z = 0]) => r * x + V.up * y + d * z;
  k.grain = .2;
  final crank = p(0, 0), pump = p(62, 62), alternator = p(-74, 118), ac = p(-84, 4), idler = p(4, 104), tight = p(-114, 66);
  void wheel(Made m, V at, double rr, double wide, Stuff stuff, {bool ribs = true, double hub = 8}) {
    m.turn(stuff, [
      (-wide / 2, hub),
      (-wide / 2, rr),
      if (ribs)
        for (var i = 0; i < 5; i++) ...[(-wide / 2 + wide * (.12 + i * .17), rr), (-wide / 2 + wide * (.18 + i * .17), rr - 2.2)],
      (wide / 2, rr),
      (wide / 2, rr - 3),
      (wide * .1, rr - 5),
      (wide * .1, hub + 4),
      (wide / 2, hub + 4),
      (wide / 2, hub),
    ], at: at, axis: d, sides: 44, soft: .2);
  }

  final turn = Spin(crank, d, -1);
  k('crank', 'بكرة الكرنك', 'تاخذ العزم من المحرك وتدوّر القايش.', 'ينفك حديدها الخارجي فيطلع صوت والقايش يلعب.', Role.body, cut: 118, motion: turn)
    .turn(iron, [(-9, 27), (-9, 34), for (var i = 0; i < 5; i++) ...[(-7 + i * 3.1, 34), (-5.6 + i * 3.1, 31.6)], (9, 34), (9, 27)], at: crank, axis: d, sides: 48, soft: .2);
  k('rubber', 'حلقة المطاط بالبكرة', 'تسكت رجفة الكرنك قبل ما توصل للقايش.', 'تتشقق فتتزحلگ الحلقة والمحرك يرجف.', Role.seal, cut: 110, motion: turn).ring(rubber, -8, 8, 22.6, 27, at: crank, axis: d, sides: 44);
  k('hub', 'نص البكرة وبرغيها', 'مشدود على الكرنك بعزم عالي.', 'خابور مكسور يخلي التوقيت غلط.', Role.contact, motion: turn)
    ..turn(steel, const [(-9, 7), (-9, 22.6), (9, 22.6), (9, 18), (2, 15), (2, 7)], at: crank, axis: d, sides: 40)
    ..nut(steel, 2, 12, 10, at: crank, axis: d);
  k('pump', 'بكرة طرمبة الماي', 'تدوّر ريش الماي حتى المحرك يبرد.', 'ميلانها يعني بيرنگ الطرمبة خلص.', Role.passage, motion: Spin(pump, d, -1.2));
  wheel(k['pump'], pump, 27, 16, steel);
  k.bolt(k['pump'], pump + d * 3, d, 5, 8);
  k('alternator', 'بكرة الدينمو', 'أصغر بكرة وأسرع وحدة، وبأغلبها كلتش داخلي.', 'كلتشها يعلگ فالقايش يرجف ويصفّر.', Role.coil, motion: Spin(alternator, d, -2.4));
  wheel(k['alternator'], alternator, 15, 16, alloy, hub: 5);
  k.bolt(k['alternator'], alternator + d * 3, d, 4, 8);
  k('ac', 'بكرة الكمبروسر', 'تلف دايماً، والكلتش يشبكها من تشغّل المكيّف.', 'بيرنگها يجن ويصير صوت حتى والمكيّف طافي.', Role.magnet, motion: Spin(ac, d, -1.3));
  wheel(k['ac'], ac, 25, 16, iron);
  k['ac'].ring(copper, 8, 10, 11, 19, at: ac, axis: d);
  k('idler', 'البكرة الحرة', 'تغيّر طريق القايش حتى يلف على البكرات زين.', 'شحمها يخلص فتطلع صوت مثل الصفارة.', Role.gear, motion: Spin(idler, d, 2));
  wheel(k['idler'], idler, 16, 17, dark, ribs: false, hub: 7);
  k.bolt(k['idler'], idler + d * 4, d, 4.4, 10);
  final foot = p(-146, 34, -16), swing = Sway(foot, d, .05, speed: 2);
  k('tension', 'بكرة الشدّاد', 'تكبس على ظهر القايش.', 'بيرنگها يخشن فتطلع صوت وتميل.', Role.bearing, cut: 130, motion: Spin(tight, d, 2));
  final t = k['tension'];
  t.ring(dark, -8.5, 8.5, 12.4, 17, at: tight, axis: d, sides: 40);
  k.bearing(t, tight, d, 5, 12.4, 9, balls: 8);
  k('arm', 'ذراع الشدّاد', 'يتحرك وية كل تغيير بسرعة المحرك.', 'محوره يتآكل فيميل القايش وياكل من الجنب.', Role.move, motion: swing)
    ..plate(alloy, [for (var i = 0; i <= 10; i++) foot + (r * math.cos(-math.pi * 1.25 + i * math.pi / 10) + V.up * math.sin(-math.pi * 1.25 + i * math.pi / 10)) * 17, for (var i = 0; i <= 10; i++) tight - d * 16 + (r * math.cos(-math.pi * .25 + i * math.pi / 10) + V.up * math.sin(-math.pi * .25 + i * math.pi / 10)) * 10], d * 6)
    ..rod(alloy, tight - d * 14, tight + d * 5, 4.8, sides: 20);
  k('coil', 'سبرنگ الشدّاد', 'يدفع الذراع على القايش دايماً.', 'يضعف فالقايش يصفّر ويتزحلگ.', Role.spring).spring(steel, foot - d * 22, foot - d * 5, 11, 1.7, turns: 4);
  k('base', 'بيت الشدّاد', 'مثبّت ببدن المحرك، وعليه علامة مدى الشد.', 'ينكسر أو يعلگ من الماي والتراب.', Role.friction, cut: 130).turn(alloy, const [(-26, 0), (-26, 18), (-6, 18), (-6, 15), (-23, 15), (-23, 0)], at: foot, axis: d, sides: 36);
  // the belt: round the ribbed wheels with its belly, past the idler and the tensioner with its back
  final way = <V>[];
  void round(V at, double rr, double from, double to) {
    final n = math.max(4, ((to - from).abs() / 9).round());
    for (var i = 0; i <= n; i++) {
      final a = (from + (to - from) * i / n) * math.pi / 180;
      way.add(at + (r * math.cos(a) + V.up * math.sin(a)) * rr);
    }
  }

  round(crank, 35.4, -80, -10);
  round(pump, 28.4, -12, 128);
  round(idler, 17.4, 305, 232);
  round(alternator, 16.4, 62, 187);
  round(tight, 17.4, 22, -28);
  round(ac, 26.4, 156, 278);
  way.add(way.first);
  final line = evenly(way, 150), belt = k('belt', 'القايش', 'مطاط بيه خيوط قوية وست أسنان بالطول.', 'يتشقق أو يلمع بطنه ويصفّر. عمره 80 إلى 100 ألف كيلو تقريباً.', Role.wire);
  final ribs = k('cords', 'خيوط القايش', 'تحمل الشد كله، والمطاط بس يمسك البكرات.', 'تبيّن من الجنب يعني باقيله أيام.', Role.filter);
  V normal(int i) => d.cross((line[(i + 1) % (line.length - 1)] - line[(i + line.length - 2) % (line.length - 1)]).unit) * -1;
  for (final (h, high) in const [(-7.5, 15.0)]) {
    belt.leaf(rubber, [for (var i = 0; i < line.length; i++) [for (var j = 0; j <= 2; j++) line[i] + d * (h + high * j / 2) + normal(i % (line.length - 1)) * 1.1]], 2.2);
  }
  for (final z in const [-5.5, -2.0, 1.5, 5.0]) {
    ribs.pipe(orange, [for (var i = 0; i < line.length; i += 2) line[i] + d * z + normal(i % (line.length - 1)) * 2.4], .55, sides: 5, smooth: false);
  }
  _spread(k, const {
    'belt': (0, 0, 52), 'cords': (0, 0, 84), 'crank': (0, -24, 0), 'rubber': (0, -24, -30), 'hub': (0, -24, 34), 'pump': (34, 0, 0), 'alternator': (-34, 20, 0), 'ac': (-34, -14, 0), 'idler': (16, 30, 0), //
    'tension': (-56, 0, 0), 'arm': (-56, 0, -28), 'coil': (-56, 0, -60), 'base': (-56, 0, -96),
  });
}

void _oilFilter(Work k) {
  k.soft = .5;
  k('can', 'العلبة', 'صفيح يتحمل ضغط الزيت، أكثر من 10 بار.', 'تصدي أو تنثقب من حصوة فينزل الزيت.', Role.body, cut: 132).turn(orange, const [(0, 0), (0, 26), (3, 33), (9, 37), (90, 37), (93, 38.4), (93, 36), (90, 35.8), (10, 35.8), (5, 32), (1.4, 25), (1.4, 0)], sides: 56);
  final plate = k('plate', 'قاعدة الفتحات', 'منها يدخل الزيت من برا ويطلع من النص.', 'سنونها تتلف من الشد الزايد.', Role.pins, cut: 124)..turn(steel, const [(86, 10.6), (86, 35.6), (90, 35.6), (90, 14), (94, 13), (94, 10.6)], sides: 52);
  final (from, to) = plate.gap(V.up);
  final (_, u, w) = around(V.up);
  for (var i = 0; i < 9; i++) {
    final a = i * 2 * math.pi / 9 + .2, at = (u * math.cos(a) + w * math.sin(a)) * 21;
    if ((a - from) % (2 * math.pi) > to - from + .15 && (a - from) % (2 * math.pi) < 2 * math.pi - .15) plate.rod(dark, at + V.up * 89.8, at + V.up * 90.4, 3.4, sides: 18, cut: 0);
  }
  k('gasket', 'الجلدة الخارجية', 'تسد بين الفلتر والمحرك.', 'إذا بقت القديمة لازگة ينزل الزيت كله بدقايق.', Role.seal, cut: 120).seal(93.6, 31, 2.6, sides: 52);
  k('anti', 'جلدة منع الرجوع', 'تنضغط وية الضغط، وتسد من يوقف المحرك حتى يبقى الفلتر مليان.', 'تيبس فيفضى الفلتر، وتسمع طگطگة أول التشغيل.', Role.friction, cut: 120, motion: const Slide(V.up, -2.4, speed: 1, hard: true)).turn(red, const [(78, 13), (78, 16), (84, 28), (85.4, 28), (81, 15), (81, 13)], sides: 48, soft: .2);
  const n = 46;
  double wave(double a, double r) => r + 6.4 * (math.asin(math.sin(a * n)) * 2 / math.pi);
  k('paper', 'الورق المطوي', 'يمسك حبيبات أرفع من الشعرة بثلاث مرات.', 'ينسد إذا تأخر تبديل الزيت، فيمر الزيت بدون فلترة.', Role.filter, cut: 116).shape(paper, 16, 74, (a) => wave(a, 24.6) + .55, (a) => wave(a, 24.6) - .55, sides: n * 4);
  k('caps', 'أغطية الورق', 'تلزم الورق من فوق وتحت حتى ما يعبر الزيت من الجنب.', 'ينفك لصقها فالزيت يتخطى الورق.', Role.contact, cut: 116)
    ..ring(steel, 74, 76, 12, 32.4, sides: 52)
    ..ring(steel, 14, 16, 9, 32.4, sides: 52);
  k('tube', 'الأنبوب المثقّب', 'يشيل الورق من داخل ويجمع الزيت النظيف.', 'ينطوي إذا ضغط الزيت عالي والورق مسدود.', Role.passage, cut: 108)
    ..ring(steel, 16, 78, 11.6, 13)
    ..holes(const [24, 34, 44, 54, 64], 13, 1.9, 9);
  k('bypass', 'صمام التجاوز', 'ينفتح إذا الورق انسد أو الزيت ثخين بالبرد.', 'يعلگ مفتوح فيمشي الزيت وسخ.', Role.move, motion: const Slide(V.up, -2, speed: .5, hard: true, late: 2))
    ..disc(gold, 11.4, 13.6, 8.4)
    ..rod(gold, const V(0, 4, 0), const V(0, 12, 0), 1.6);
  k.coiled(const V(0, 5, 0), const V(0, 11.4, 0), 4.6, .7, id: 'spring', name: 'سبرنگ الصمام', job: 'يبقي الصمام مسدود لحد تقريباً 1 بار فرق.', turns: 4);
  final holder = k('leaf', 'الصفيحة النابضة', 'تدفع الورق لفوق وتبقيه لازم.', 'ترتخي فيخشخش الفلتر.', Role.spring);
  for (var i = 0; i < 3; i++) {
    final a = i * 2 * math.pi / 3 + .4, o = u * math.cos(a) + w * math.sin(a);
    holder.leaf(steel, [for (var j = 0; j <= 5; j++) [for (final z in const [-3.6, 3.6]) o * (8 + j * 4.2) + V.up.cross(o) * z + V.up * (4.4 + 9 * math.sin(j / 5 * math.pi / 2))]], .8);
  }
  holder.ring(steel, 3.4, 4.6, 2, 10);
  k('stud', 'مسمار المحرك المسنّن', 'الفلتر ينفتل عليه، والزيت النظيف يرجع من داخله.', 'ينفتح وية الفلتر إذا كان مشدود زايد.', Role.gear, cut: 110).turn(iron, [(82, 6.4), (82, 9.6), ...Stock.thread(84, 108, 10.5, 2.4), (110, 9.6), (110, 6.4)], sides: 32, soft: 0);
  final dirt = k('dirt', 'الوسخ المحبوس', 'كاربون وبرادة حديد مسكها الورق.', 'برادة تلمع بالورق: بيرنگات المحرك تعبانة.', Role.magnet), dice = math.Random(5);
  final (a0, a1) = k['can'].gap(V.up);
  for (var i = 0; i < 46; i++) {
    final a = a1 + dice.nextDouble() * (2 * math.pi - (a1 - a0)), at = (u * math.cos(a) + w * math.sin(a)) * (31.8 + dice.nextDouble() * 1.6);
    dirt.ball(i % 5 == 0 ? lamp : dark, at + V.up * (18 + dice.nextDouble() * 54), .7 + dice.nextDouble() * .9, sides: 6);
  }
  for (final a in const [2.4, 4.4]) {
    V q(double r, double y) => (Work.side * math.cos(a) + Work.near * math.sin(a)) * r + V.up * y;
    k.way('oil', [q(21, 122), q(21, 92), q(28, 82), q(34, 70), q(34, 40), q(24, 36), q(12, 40), q(5, 56), q(3, 90), q(3, 126)]);
  }
  _spread(k, const {'can': (-92, 0, 0), 'leaf': (-92, 62, 0), 'spring': (-44, -36, 0), 'bypass': (-44, -16, 0), 'paper': (0, 0, 0), 'caps': (0, 0, 0), 'dirt': (86, 0, 0), 'tube': (70, 0, 0), 'anti': (0, 26, 0), 'plate': (0, 42, 0), 'gasket': (0, 56, 0), 'stud': (0, 66, 0)});
}

void _intercooler(Work k) {
  final hot = k('tubes', 'المجاري', 'هواء التيربو يمر بيها وهي محاطة بهواء الطريق.', 'تنثقب من حصوة أو اهتزاز، فيضيع الضغط.', Role.passage, cut: 1), fins = k('fins', 'الزعانف الخارجية', 'تكبّر المساحة اللي يضربها هواء الطريق.', 'تنسد بالحشرات والطين، أو تنعوج.', Role.filter);
  final turbulators = k('inner', 'الزعانف الداخلية', 'تخلط الهواء داخل المجرى حتى كله يبرد.', 'تتجمع عليها طبقة زيت فتعزل الحرارة.', Role.friction);
  for (var i = 0; i < 6; i++) {
    final y = -40.0 + i * 16;
    hot
      ..box(alloy, _at(0, y + 3.2), const V(150, 1, 30), axes: _axes, cut: .2)
      ..box(alloy, _at(0, y - 3.2), const V(150, 1, 30), axes: _axes, cut: .2)
      ..box(alloy, _at(0, y, -14.6), const V(150, 6, 1), axes: _axes, cut: .2)
      ..box(alloy, _at(-22, y, 14.6), const V(106, 6, 1), axes: _axes, cut: .2)
      ..box(alloy, _at(53, y, 14.6), const V(44, 6, 1), axes: _axes, cut: .2, gone: true);
    turbulators.folds(steel, _at(31, y, 13.4), _at(74, y, 13.4), V.up * 5.2, Work.near * -4, 9);
    if (i < 5) fins.folds(i.isEven ? alloy : steel, _at(-74, y + 8), _at(74, y + 8), V.up * 8.6, Work.near * 28, 42);
  }
  k('sides', 'صفائح الجوانب', 'تلم المجاري وتحمي الزعانف.', 'تصدي من الملح والطين.', Role.body)
    ..box(alloy, _at(0, 47), const V(156, 2.4, 32), axes: _axes)
    ..box(alloy, _at(0, -47), const V(156, 2.4, 32), axes: _axes);
  k('tank_in', 'الخزان الحار', 'يستلم الهواء من التيربو ويوزعه على المجاري.', 'بلاستيكه ينفك من الألمنيوم وية الضغط.', Role.heater, cut: 1).crate(dark, _at(88, 0), const V(28, 102, 40), 2.4, gone: const [V.right, V.front], axes: _axes);
  k('tank_out', 'الخزان البارد', 'يجمع الهواء المبرّد ويوديه للثروتل.', 'يتجمع بقاعه زيت وماي.', Role.pins).box(dark, _at(-88, 0), const V(28, 102, 40), axes: _axes, cut: 5);
  k('seal', 'جلدات الخزان', 'تسد بين البلاستك والألمنيوم.', 'تيبس فيهس الهواء وية الدعسة.', Role.seal)
    ..box(rubber, _at(74.6, 0, 17), const V(2.4, 98, 2.4), axes: _axes, cut: .6)
    ..box(rubber, _at(74.6, 0, -17), const V(2.4, 98, 2.4), axes: _axes, cut: .6)
    ..box(rubber, _at(-74.6, 0, 17), const V(2.4, 98, 2.4), axes: _axes, cut: .6);
  k('pipe_in', 'هوز التيربو', 'سيليكون بيه نسيج، يتحمل الحرارة والضغط.', 'ينتفخ أو ينشق من تحت، مكان ما ينشاف.', Role.wire).pipe(orange, [_at(98, 30), _at(118, 30), _at(134, 42, -4), _at(138, 66, -12), _at(138, 92, -20)], 12.6, sides: 22, steps: 20);
  k('pipe_out', 'هوز الثروتل', 'ياخذ الهواء البارد للمحرك.', 'يطلع من مكانه وية الدعسة، فالمحرك يختنگ.', Role.chip).pipe(blue, [_at(-98, 30), _at(-118, 30), _at(-134, 42, -4), _at(-138, 66, -12), _at(-138, 92, -20)], 12.6, sides: 22, steps: 20);
  final clamps = k('clamps', 'الكلبسات', 'تلزم الهوزات على الخزان.', 'ترتخي فينفلت الهوز وية الضغط.', Role.contact);
  for (final (x, s) in const [(111.0, 1.0), (-111.0, -1.0)]) {
    clamps
      ..ring(steel, -3, 3, 12.8, 14, at: _at(x, 30), axis: Work.side * s, sides: 32)
      ..rod(steel, _at(x, 45, -5), _at(x, 45, 8), 2.2)
      ..nut(steel, 0, 3, 3.6, at: _at(x, 45, 8), axis: Work.near);
  }
  final s = _at(-88, 51);
  k('sensor', 'حساس الضغط والحرارة', 'يخبر الكمبيوتر شكد الهواء بارد ومضغوط.', 'يتغطى بالزيت فيقرا متأخر.', Role.sense)
    ..rod(dark, s, s + V.up * 10, 8, sides: 24)
    ..box(dark, s + V.up * 14, const V(20, 8, 14), axes: _axes, cut: 1.6)
    ..rod(gold, s, s - V.up * 7, 2.6, sides: 14);
  k.plug(s + V.up * 14 - Work.side * 10, Work.side * -1, on: 'sensor', wiring: 'تغذية 5 فولت، أرضي، إشارة الضغط، وإشارة الحرارة.', pins: 4, size: .7);
  k('foot', 'القواعد المطاط', 'تشيله وتعزل الاهتزاز عنه.', 'تنقطع فيحك بالراديتر.', Role.spring)
    ..rod(rubber, _at(-50, -57), _at(-50, -48), 6, sides: 20)
    ..rod(rubber, _at(50, -57), _at(50, -48), 6, sides: 20)
    ..rod(steel, _at(-50, -63), _at(-50, -56), 2.6)
    ..rod(steel, _at(50, -63), _at(50, -56), 2.6);
  k('oil', 'بقعة الزيت', 'بخار زيت من الكارتير، القليل منه طبيعي.', 'نص گلاص أو أكثر: جلد التيربو تعبان.', Role.magnet).box(amber, _at(88, -46, -1), const V(23, 4, 34), axes: _axes, cut: 1);
  for (final y in const [-24.0, 8.0, 40.0]) {
    k.way('air', [_at(138, 92, -20), _at(134, 42, -4), _at(112, 30), _at(90, y * .8 + 4), _at(70, y), _at(0, y), _at(-70, y), _at(-90, y * .8 + 4), _at(-112, 30), _at(-134, 42, -4), _at(-138, 92, -20)]);
  }
  _spread(k, const {
    'tubes': (0, 0, 0), 'inner': (0, 0, 46), 'fins': (0, 0, -60), 'sides': (0, 0, -96), 'tank_in': (36, 0, 0), 'oil': (36, -30, 0), 'tank_out': (-36, 0, 0), 'seal': (0, 0, 24), 'clamps': (0, 46, 0), 'pipe_in': (64, 10, 0), 'pipe_out': (-64, 10, 0), //
    'sensor': (-36, 30, 0), 'foot': (0, -26, 0),
  });
  for (final id in ['pins', 'plug', 'wires']) {
    if (k.has(id)) k[id].piece.away = (k[id].piece.away ?? V.zero) + _at(-36, 30);
  }
}

void _condenser(Work k) {
  final tubes = k('tubes', 'المجاري', 'ألمنيوم مسطح، وبكل وحدة كم قناة أرفع من عود الثقاب.', 'تنثقب من حصوة فيهرب الغاز.', Role.passage), fins = k('fins', 'الزعانف', 'تسلّم حرارة الغاز للهواء.', 'تنسد بالتراب والحشرات فالضغط يصعد.', Role.filter);
  for (var i = 0; i < 12; i++) {
    final y = -55.0 + i * 10;
    tubes.box(i < 7 ? alloy : copper, _at(0, y), const V(150, 2.4, 16), axes: _axes, cut: .6);
    for (var c = 0; c < 5 && i % 3 == 1; c++) {
      tubes.box(dark, _at(75.1, y, -6 + c * 3.0), const V(.5, 1.3, 1.8), axes: _axes, cut: 0);
    }
    if (i < 11) fins.folds(i.isEven ? alloy : steel, _at(-72, y + 5), _at(72, y + 5), V.up * 7, Work.near * 14, 40);
  }
  k
    ..axis = V.up
    ..at = _at(80, 0);
  k('left', 'عمود الدخول', 'يوزع الغاز الحار على المجاري العليا.', 'لحامه ينشق من حادث بسيط بالمقدمة.', Role.heater, cut: 120).turn(alloy, const [(-64, 0), (-64, 7.4), (64, 7.4), (64, 0), (62.6, 0), (62.6, 6), (-62.6, 6), (-62.6, 0)], sides: 30);
  k.at = _at(-80, 0);
  k('right', 'عمود الرجوع', 'يجمع الغاز ويرجعه بصف ثاني.', 'يصدي من يم ماسك المجفف.', Role.body, cut: 120).turn(alloy, const [(-64, 0), (-64, 7.4), (64, 7.4), (64, 0), (62.6, 0), (62.6, 6), (-62.6, 6), (-62.6, 0)], sides: 30);
  k('walls', 'القواطع', 'أقراص داخل الأعمدة تجبر الغاز يمشي يمين ويسار.', 'تنفك فيعبر الغاز الحار وما يبرد.', Role.contact)
    ..disc(red, -1, 1, 6, at: _at(80, 10), axis: V.up)
    ..disc(red, -1, 1, 6, at: _at(-80, -20), axis: V.up)
    ..disc(red, -1, 1, 6, at: _at(80, -40), axis: V.up);
  final drier = k.at = _at(-102, -14);
  k('drier', 'المجفف', 'علبة تخزن السائل وتسحب منه الرطوبة.', 'يشبع رطوبة إذا بقت الدورة مفتوحة.', Role.chip, cut: 124)
    ..turn(alloy, const [(-46, 0), (-46, 10), (-43, 12), (43, 12), (46, 10), (46, 0), (44, 0), (44, 9), (42, 10.6), (-42, 10.6), (-44, 9), (-44, 0)], sides: 34)
    ..box(alloy, _at(-90, 20), const V(8, 7, 10), axes: _axes)
    ..box(alloy, _at(-90, -46), const V(8, 7, 10), axes: _axes);
  final beads = k('beads', 'حبيبات التجفيف', 'كرات صغيرة تشرب الماي، والماي وية الغاز يصير حامض.', 'تتفتت وتسد صمام التمدد.', Role.seal), dice = math.Random(9);
  for (var i = 0; i < 120; i++) {
    final a = dice.nextDouble() * 2 * math.pi, r = math.sqrt(dice.nextDouble()) * 8.6;
    beads.ball(i % 4 == 0 ? white : amber, drier + Work.side * (r * math.cos(a)) + Work.near * (r * math.sin(a)) + V.up * (-22 + dice.nextDouble() * 48), 1.9, sides: 7);
  }
  k('mesh', 'المصفاة', 'تمسك البرادة قبل صمام التمدد.', 'تنسد من برادة الكمبروسر إذا انكسر.', Role.magnet, cut: 116)
    ..turn(green, const [(-42, 0), (-42, 7), (-28, 9.6), (-26, 9.6), (-26, 0)], sides: 30)
    ..ring(rubber, -33, -31, 9, 10.6);
  final blocks = k('ports', 'مدخل ومخرج الغاز', 'العالي حار وغاز، والواطي دافي وسائل.', 'البرغي يصدي وينكسر وقت الفك.', Role.pins);
  for (final y in const [44.0, -52.0]) {
    blocks
      ..box(alloy, _at(94, y), const V(16, 14, 16), axes: _axes, cut: 1.4)
      ..rod(dark, _at(102, y), _at(102.6, y), 4, sides: 20, cut: 0);
  }
  k('rings', 'جلدات الوصلات', 'تحبس ضغط يوصل 25 بار.', 'أكثر مكان يسرّب منه الغاز. زيّتها وبدّلها وية كل فك.', Role.friction)
    ..seal(0, 5.4, 1.1, stuff: green, at: _at(105, 44), axis: Work.side, sides: 24)
    ..seal(0, 5.4, 1.1, stuff: green, at: _at(105, -52), axis: Work.side, sides: 24);
  k('pipes', 'الأنابيب', 'وحدة من الكمبروسر ووحدة لصمام التمدد.', 'تحك بالبدي فتنثقب.', Role.wire)
    ..pipe(alloy, [_at(108, 44), _at(122, 44), _at(132, 52), _at(134, 76)], 5, sides: 14, steps: 14)
    ..pipe(alloy, [_at(108, -52), _at(122, -52), _at(130, -44), _at(132, -14), _at(132, 20)], 3.4, sides: 12, steps: 16);
  final hub = _at(0, 0, -34);
  k('fan', 'المروحة', 'تسحب الهواء والسيارة واقفة.', 'ما تشتغل أو تلف بالعكس، فالضغط يصعد والكمبروسر يفصل.', Role.move, motion: Spin(hub, Work.near, 1.5))
    ..disc(dark, -6, 7, 14, at: hub, axis: Work.near)
    ..blades(dark, hub, Work.near, 13, 52, -5, 6, 7, sweep: 20, twist: 26, thick: 1.6, steps: 3);
  k('frame', 'صفائح الجوانب', 'تلم المجاري وتربطه بالراديتر.', 'تصدي براغيها.', Role.spring)
    ..box(steel, _at(0, 62), const V(156, 2, 18), axes: _axes)
    ..box(steel, _at(0, -62), const V(156, 2, 18), axes: _axes);
  k
    ..way('gas', [_at(134, 76), _at(128, 46), _at(100, 44), _at(80, 40), _at(60, 35), _at(-60, 35), _at(-80, 24), _at(-80, 6), _at(-60, 5), _at(60, 5), _at(80, -8), _at(60, -15), _at(-60, -15), _at(-80, 2)])
    ..way('gas', [_at(-88, 20), _at(-102, 18), _at(-102, -20), _at(-102, -52), _at(-88, -46), _at(-80, -45), _at(-60, -45), _at(60, -45), _at(80, -50), _at(100, -52), _at(128, -48), _at(132, 20)]);
  _spread(k, const {
    'tubes': (0, 0, 0), 'fins': (0, 0, 50), 'frame': (0, 0, -30), 'fan': (0, 0, -70), 'left': (26, 0, 0), 'ports': (44, 0, 0), 'rings': (58, 0, 0), 'pipes': (74, 0, 0), 'right': (-26, 0, 0), 'walls': (0, 82, 0), //
    'drier': (-52, 0, 0), 'beads': (-88, 0, 0), 'mesh': (-88, -34, 0),
  });
}

void _manifold(Work k) {
  const up = V.up;
  final low = _at(0, -36, 30);
  k('flange', 'شفة المجمّع', 'صفيحة ثخينة تنشد على راس المحرك.', 'تنعوج من الحرارة فيسرّب العادم.', Role.body).box(iron, _at(0, 40, -18), const V(190, 30, 8), axes: _axes, cut: 2);
  final gasket = k('gasket', 'جلدة المجمّع', 'صفائح فولاذ رقيقة تسد بين المجمّع والراس.', 'تنحرق فتسمع تكتكة وية الدعسة.', Role.seal)..box(copper, _at(0, 40, -23.4), const V(194, 32, 1.6), axes: _axes, cut: .3);
  final pipes = k('runners', 'أنابيب السلندرات', 'وحدة لكل سلندر، وطولها متقارب حتى ما يزاحم واحد الثاني.', 'تنشق من يم اللحام بسبب الحرارة والبرودة.', Role.passage), studs = k('studs', 'البراغي والصواميل', 'تتحمل حرارة فوق 600 درجة.', 'تنكسر الطرفية أول وحدة، وهي أشهر سبب للتكتكة.', Role.contact);
  for (var i = 0; i < 4; i++) {
    final x = -72.0 + i * 48, end = low + _at((i - 1.5) * 9, 34);
    pipes.pipe(iron, [_at(x, 40, -14), _at(x, 40, 8), _at(x * .86, 32, 26), _at(x * .5, 14, 32), end], 10, sides: 18, steps: 22);
    gasket.rod(dark, _at(x, 40, -24.6), _at(x, 40, -24.2), 9.4, sides: 26, cut: 0);
    for (final s in const [-1.0, 1.0]) {
      final at = _at(x + s * 17, 40 + s * 9, -14);
      studs
        ..rod(steel, at - Work.near * 16, at + Work.near * 9, 2.6)
        ..nut(gold, 0, 5, 4.6, at: at, axis: Work.near);
    }
  }
  k
    ..at = low
    ..axis = up
    ..soft = .6;
  k('collector', 'ملتقى الأنابيب', 'هنا يتجمع عادم الأربعة.', 'ينشق من النص، وصوته يعلى وية الدعسة.', Role.heater, cut: 110).turn(iron, const [(-6, 15), (-6, 18), (6, 19), (30, 27), (40, 27), (40, 24), (30, 24), (7, 16)], sides: 40);
  final boss = low + _at(18, 14, 6), out = _at(.9, .25, .35).unit;
  k('sensor', 'حساس الأوكسجين', 'يقيس الخليط قبل دبة البيئة.', 'تسريب قبله يخليه يقرا هواء زايد.', Role.sense)
    ..rod(iron, boss, boss + out * 9, 8, sides: 24)
    ..nut(steel, 9, 16, 8.4, at: boss, axis: out)
    ..rod(steel, boss + out * 16, boss + out * 36, 5.4, sides: 20)
    ..rod(steel, boss - out * 8, boss, 3.6, sides: 16)
    ..pipe(dark, [boss + out * 36, boss + out * 50, boss + out * 62 + up * 10, boss + out * 66 + up * 30], 2.4, sides: 9, steps: 14);
  k('joint', 'شفة الأنبوب وبراغيها', 'وصلة تنفك بين المجمّع والأنبوب.', 'براغيها تصدي وتنكسر وقت الفك.', Role.gear)
    ..ring(iron, -12, -6, 16, 30, sides: 40)
    ..ring(iron, -20, -14, 16, 30, sides: 40);
  for (final s in const [-1.0, 1.0]) {
    k.bolt(k['joint'], low + _at(s * 25, -5), up, 3, 24);
    k['joint'].spring(steel, low + _at(s * 25, -30), low + _at(s * 25, -20), 4.4, .8, turns: 3);
  }
  k('donut', 'حلقة السد', 'حلقة گرافيت بين الشفتين.', 'تتفتت فيبدي يسرّب ويطلع ريحة عادم.', Role.friction, cut: 112).ring(grey, -14.6, -11.4, 15.4, 21, sides: 40);
  final flex = k('bellows', 'الأكورديون الداخلي', 'ينثني وية رجفة المحرك وما يسرّب.', 'ينشق بالنص فيصير صوت مثل الدراجة.', Role.spring, cut: 126);
  final folds = [for (var i = 0; i <= 16; i++) (-88.0 + i * 3.6, i.isEven ? 18.0 : 22.4)];
  flex.turn(steel, [(-92, 16), ...folds, (-26, 16), (-26, 14.8), for (final (h, r) in folds.reversed) (h, r - 1.2), (-92, 14.8)], sides: 40, soft: .3);
  k('liner', 'البطانة', 'تخلي العادم يمشي سلس وتحمي الأكورديون.', 'تنفك وتخشخش أو تسد الطريق.', Role.move, cut: 116).ring(alloy, -88, -32, 12.4, 13.4);
  final braid = k('braid', 'الضفيرة الفولاذ', 'تلم الأكورديون وما تخليه ينمط.', 'تتفتل وتتقطع، وهاي أول علامة على خراب الوصلة.', Role.wire, cut: 140);
  braid
    ..ring(steel, -94, -86, 23.6, 25.4, sides: 40)
    ..ring(steel, -34, -26, 23.6, 25.4, sides: 40)
    ..turn(steel, [(-86, 22.8), for (var i = 0; i <= 12; i++) (-86.0 + i * 4.3, i.isEven ? 24.0 : 24.9), (-34, 22.8)], sides: 40, soft: 0);
  k('pipe', 'الأنبوب الأمامي', 'يكمّل لدبة البيئة.', 'يصدي من تحت وينثقب.', Role.pins)
    ..ring(iron, -26, -20, 14.8, 17, sides: 36)
    ..pipe(iron, [low - up * 92, low - up * 106, low - up * 118 - Work.near * 10, low - up * 124 - Work.near * 34], 15.4, sides: 26, steps: 16);
  List<List<V>> sheet(int from, int to) => [
        for (var i = from; i <= to; i++) [for (var j = 0; j <= 6; j++) _at(-88 + i * 14.6, 60 - j * 11.0, 27 + 26 * math.sin(j / 6 * math.pi * .56) - math.pow((i - 6).abs() / 6, 4) * 15 + (j.isEven || i % 3 == 0 ? 0 : 1.8))],
      ];
  final shield = k('shield', 'درع الحرارة', 'يحمي الأسلاك والبلاستك من وهج المجمّع.', 'ترتخي براغيه فيرن مثل الصفيح.', Role.filter, cut: 1)..leaf(alloy, sheet(0, 4), 1.2);
  shield.lid!.of(alloy).leaf(sheet(4, 12), 1.2);
  for (var i = 0; i < 4; i++) {
    final x = -72.0 + i * 48;
    k.way('exhaust', [_at(x, 40, -30), _at(x, 40, 8), _at(x * .86, 32, 26), _at(x * .5, 14, 32), low + up * 20, low - up * 20, low - up * 60, low - up * 106, low - up * 124 - Work.near * 40]);
  }
  _spread(k, const {
    'gasket': (0, 26, -60), 'flange': (0, 26, -30), 'studs': (0, 26, 4), 'runners': (0, 26, 0), 'shield': (0, 62, 70), 'collector': (0, 0, 0), 'sensor': (40, 8, 0), 'joint': (0, -18, 0), 'donut': (-62, -18, 0), //
    'braid': (-86, -30, 0), 'bellows': (0, -30, 0), 'liner': (62, -30, 0), 'pipe': (0, -52, 0),
  });
}

void _muffler(Work k) {
  const s = Work.side, up = V.up;
  k
    ..axis = s
    ..soft = .7
    ..grain = .17;
  k('shell', 'الغلاف', 'طبقتين صفيح بيناتهم عازل.', 'يصدي من داخل لبرا بسبب الماي والحامض.', Role.body, cut: 138)
    ..turn(steel, const [(-84, 16), (-84, 40), (-80, 44), (80, 44), (84, 40), (84, 16), (82, 16), (82, 39), (79, 42.4), (-79, 42.4), (-82, 39), (-82, 16)], sides: 56)
    ..ring(iron, -84, -80, 44, 45.6, sides: 56)
    ..ring(iron, 80, 84, 44, 45.6, sides: 56);
  final walls = k('walls', 'الجدران', 'تقسم الدبة لغرف، والصوت ينضرب بيها ويرجع.', 'ينكسر لحامها فتخشخش من تهزها.', Role.contact, cut: 122);
  for (final x in const [-36.0, 34.0]) {
    walls.ring(alloy, x - 1, x + 1, 12, 42.2, sides: 52);
  }
  final up1 = up * 14, down = up * -14;
  // the gas comes in on the right, goes through the whole length and back, and leaves on the left
  final inlet = k('inlet', 'أنبوب الدخول المثقّب', 'العادم يطلع من ثقوبه للغرفة والصوف.', 'ثقوبه تنسد بالكاربون إذا المحرك يحرق زيت.', Role.passage)..ring(iron, -36, 118, 9.4, 11, at: up1, axis: s, sides: 30);
  for (var h = -24.0; h < 32; h += 8) {
    for (var i = 0; i < 9; i++) {
      final a = 2 * math.pi * (i + (h ~/ 8).abs() % 2 * .5) / 9, o = up * math.cos(a) + Work.near * math.sin(a);
      inlet.rod(dark, up1 + s * h + o * 10.8, up1 + s * h + o * 11.3, 1.7, sides: 9, cut: 0);
    }
  }
  k('back', 'أنبوب الرجوع', 'يرجّع العادم للغرفة الثانية حتى يطول طريقه.', 'ينفك فيصير صوت خشن.', Role.coil).ring(copper, -58, 58, 6.4, 7.8, at: Work.near * 20 - up * 4, axis: s, sides: 26);
  k('outlet', 'أنبوب الخروج', 'ياخذ العادم الهادي لبرا.', 'يصدي من يم الدبة وينقطع.', Role.pins).ring(iron, -116, 34, 9.4, 11, at: down, axis: s, sides: 30);
  k('tip', 'الفوهة', 'كروم، للمنظر.', 'سخام أسود ورطب يعني خليط غني أو حرق زيت.', Role.sense).turn(lamp, const [(-142, 12), (-142, 15), (-112, 14), (-112, 11.4)], at: down, axis: s, sides: 36);
  k('wool', 'صوف الزجاج', 'ياكل الصوت الرفيع.', 'يطير وية السنين، فالصوت يعلى شوية شوية.', Role.filter, cut: 104).ring(amber, -33, 31, 26, 41.6, sides: 48, soft: 2);
  final holes = k('mesh', 'الأسطوانة المثقّبة', 'تلزم الصوف وما تخليه يطير.', 'تنثقب فيطلع الصوف من العادم.', Role.friction, cut: 112)..ring(alloy, -34, 32, 24.6, 25.6, sides: 48);
  holes.holes([for (var i = 0; i < 7; i++) -27.0 + i * 9], 25.6, 1.7, 16);
  k('drain', 'فتحة الماي', 'ثقب صغير ينزل منه ماي العادم.', 'ينسد بالطين فتتجمع ماي وتصدي.', Role.heater)
    ..rod(dark, up * -44.4 + s * 58, up * -43 + s * 58, 2.4, sides: 14, cut: 0)
    ..ball(blue, up * -49 + s * 58, 2)
    ..ball(blue, up * -56 + s * 58, 1.5);
  final hangers = k('hangers', 'المعاليگ المطاط', 'تعلّق الدبة بالبدي وتاخذ رجفتها.', 'تنقطع فتطگ الدبة بالأرضية.', Role.spring);
  for (final x in const [-58.0, 62.0]) {
    hangers
      ..pipe(iron, [up * 44 + s * x, up * 54 + s * x, up * 57 + s * (x + 8), up * 57 + s * (x + 18)], 2.2, sides: 10, steps: 12)
      ..ring(rubber, -4, 4, 3, 8, at: up * 57 + s * (x + 14), axis: s, sides: 24)
      ..ring(rubber, -4, 4, 3, 8, at: up * 71 + s * (x + 14), axis: s, sides: 24)
      ..box(rubber, up * 64 + s * (x + 14), const V(8, 10, 6), axes: (s, up, Work.near), cut: 1)
      ..rod(iron, up * 71 + s * (x + 4), up * 71 + s * (x + 26), 2.4);
  }
  k('joint', 'الوصلة والكلبس', 'تربط الدبة بأنبوب العادم.', 'تلزگ من الصدأ، فكها يحتاج حرارة.', Role.gear)
    ..ring(steel, 106, 120, 11.2, 13, at: up1, axis: s, sides: 32)
    ..rod(steel, up1 + s * 113 - Work.near * 12 + up * 15, up1 + s * 113 + Work.near * 12 + up * 15, 2.2)
    ..nut(steel, 0, 4, 4, at: up1 + s * 113 + Work.near * 12 + up * 15, axis: Work.near);
  k('soot', 'السخام', 'كاربون ناعم يلزگ على الجدران.', 'هواي سخام: المحرك يحرق بنزين زايد.', Role.magnet, cut: 128).ring(dark, 36, 78, 41.2, 42.3, sides: 48, soft: .2);
  k
    ..way('exhaust', [up1 + s * 130, up1 + s * 60, up1 + s * 10, up1 + s * -30, up * 4 + s * -52, Work.near * 20 - up * 4 + s * -62, Work.near * 20 - up * 4, Work.near * 20 - up * 4 + s * 60, up * -12 + s * 62, down + s * 40, down + s * -40, down + s * -110, down + s * -160])
    ..way('exhaust', [up1 + s * 130, up1 + s * 40, up1 + s * 12 + Work.near * 6, up * 10 + s * 4 + Work.near * 22, up * -4 + s * 2 + Work.near * 26]);
  _spread(k, const {
    'shell': (0, 0, -46), 'soot': (0, 0, -46), 'walls': (0, 78, 0), 'inlet': (30, 0, 0), 'back': (0, -46, 30), 'outlet': (-30, -18, 0), 'tip': (-56, -18, 0), 'wool': (0, 0, 92), 'mesh': (0, -78, 30), 'drain': (0, -28, -46), //
    'hangers': (0, 34, -46), 'joint': (56, 0, 0),
  });
}

void _radar(Work k) {
  // it looks to the right and a little to the eye, where the car in front is
  final s = (Work.side * .80 + Work.near * .60).unit, d = (Work.near * .80 - Work.side * .60).unit, axes = (d, V.up, s);
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  k('cover', 'الغطاء', 'بلاستك خاص، الموجة تعبر منه بدون ما تضعف.', 'طين أو ثلج أو صبغ عليه يعميه.', Role.filter, cut: 1)
    ..crate(dark, p(20, 0), const V(78, 66, 10), 2, gone: const [V.right, V(0, 0, -1)], axes: axes)
    ..box(red, p(25.4, -20, 20), const V(14, 5, .6), axes: axes, cut: 0, gone: true);
  k('antenna', 'لوحة الهوائيات', 'مربعات نحاس، صفوف تدز وصفوف تستلم.', 'تنشق من ضربة حصوة قوية.', Role.sense).box(green, p(12, 0), const V(70, 58, 1.6), axes: axes, cut: .3);
  final send = k('send', 'صفوف الإرسال', 'تدز الموجة مثل مصباح ضيق لقدام.', 'عطل بيها يقصّر المدى.', Role.heater), take = k('take', 'صفوف الاستلام', 'كم صف، والفرق بيناتها يبيّن الاتجاه.', 'ميلان درجة وحدة يخليه يشوف المسرب الثاني.', Role.contact);
  for (var r = 0; r < 7; r++) {
    final z = -27.0 + r * 9, m = r < 2 ? send : take;
    for (var i = 0; i < 9; i++) {
      m.box(r < 2 ? gold : copper, p(13.1, -22 + i * 5.0, z), const V(4, 3.2, .7), axes: axes, cut: 0);
    }
    m.box(r < 2 ? gold : copper, p(13, -3, z), const V(.8, 44, .4), axes: axes, cut: 0);
  }
  k('shield', 'صفيحة العزل', 'تمنع تشويش الكمبيوتر على الهوائي.', 'تصدي من الرطوبة إذا الجلدة تالفة.', Role.magnet).box(alloy, p(6, 0), const V(70, 58, 2), axes: axes, cut: .5);
  k.chip(k('wave_chip', 'شريحة الموجات', 'تصنع موجة 77 غيغاهرتز وتقيس اللي يرجع.', 'تحمى وتضعف بالصيف، فيفصل النظام ويرجع وحده.', Role.coil), p(-.4, 8, 6), d * -1, V.up, 13);
  k.circuit(k('board', 'لوحة المعالج', 'تحسب المسافة والسرعة والزاوية 20 مرة بالثانية تقريباً.', 'رطوبة تاكل خطوطها.', Role.chip), p(-2, 0), d * -1, V.up, 70, 58, chips: const [(14, -14, 15), (-20, 12, 9), (-22, -14, 7)], seed: 77);
  k('house', 'الجسم الألمنيوم', 'يسحب الحرارة من الشرايح ويسد على الكل.', 'ينشق من حادث خفيف بالمقدمة.', Role.body, cut: 1).crate(alloy, p(-10, 0), const V(78, 66, 22), 2.4, gone: const [V.front, V.right], axes: axes);
  final ribs = k('ribs', 'زعانف التبريد', 'تبرّد القطعة بهواء الطريق.', 'تتغطى بالطين فتحمى.', Role.passage);
  for (var i = 0; i < 8; i++) {
    ribs.box(alloy, p(-24, -24.5 + i * 7), const V(60, 2, 6), axes: axes, cut: .4);
  }
  k('seal', 'الجلدة', 'تسد بين الغطاء والجسم.', 'تيبس فيدخل ماي ويتضبب الغطاء من داخل.', Role.seal)
    ..box(blue, p(14.4, 31.4), const V(74, 1.8, 2), axes: axes, cut: .4)
    ..box(blue, p(14.4, -31.4), const V(74, 1.8, 2), axes: axes, cut: .4)
    ..box(blue, p(14.4, 0, -36.6), const V(1.8, 62, 2), axes: axes, cut: .4);
  k('bracket', 'القاعدة', 'تثبّته على جسر المقدمة.', 'تنعوج من ضربة ما تنشاف من برا.', Role.friction)
    ..box(iron, p(-34, 0), const V(104, 74, 3), axes: axes, cut: 1)
    ..box(iron, p(-27, 0, -47), const V(4, 74, 16), axes: axes, cut: 1)
    ..box(iron, p(-27, 0, 47), const V(4, 26, 16), axes: axes, cut: 1);
  final screws = k('screws', 'براغي العيار', 'تعدّل الزاوية لفوق وتحت ويمين ويسار.', 'لفة غلط تخلي البريك التلقائي يشتغل بدون سبب.', Role.gear);
  for (final (y, z) in const [(30.0, -44.0), (-30.0, -44.0), (30.0, 44.0)]) {
    screws
      ..rod(white, p(-34, y, z), p(-20, y, z), 5, sides: 20)
      ..nut(steel, 0, 5, 6, at: p(-40.6, y, z), axis: s);
  }
  k('vent', 'فلتر الرطوبة', 'غشا يعبّر الهواء وما يعبّر الماي.', 'ينسد فيتعرق من داخل.', Role.pins)
    ..rod(white, p(-10, 33, -18), p(-10, 35, -18), 5, sides: 22)
    ..rod(dark, p(-10, 35, -18), p(-10, 35.6, -18), 2, sides: 14, cut: 0);
  final sent = k('waves', 'الموجة الرايحة', 'مو قطعة: تمشي بسرعة الضوء وتوصل 200 متر.', 'المطر القوي يقصّرها.', Role.move), back = k('echo', 'الموجة الراجعة', 'مو قطعة: أضعف من الرايحة بملايين المرات.', 'سيارة صغيرة أو دراجة ترجّع أقل.', Role.wire);
  for (var i = 0; i < 4; i++) {
    sent.arc(lamp, -.6, .6, 24.0 + i * 16, 25.6 + i * 16, -24, 24, at: p(20, 10), axis: d, soft: .1, sides: 12);
  }
  for (var i = 0; i < 3; i++) {
    back.arc(green, -.6, .6, 16.0 + i * 16, 17.4 + i * 16, 158, 202, at: p(114, -14), axis: d, soft: .1, sides: 12);
  }
  final car = k('target', 'السيارة اللي قدامك', 'مو قطعة: كل ما تقرب يقصر وقت الرجوع.', 'الواقفة تماماً ما يشوفها زين كل رادار. خلي عينك أنت.', Role.spring);
  car
    ..box(blue, p(146, -16), const V(34, 14, 66), axes: axes, cut: 4)
    ..box(dark, p(148, -4), const V(27, 12, 36), axes: axes, cut: 4)
    ..box(red, p(112.6, -14, -11), const V(8, 4, 1.4), axes: axes, cut: .4)
    ..box(red, p(112.6, -14, 11), const V(8, 4, 1.4), axes: axes, cut: .4)
    ..box(white, p(112.6, -19, 0), const V(9, 3, 1.2), axes: axes, cut: .3);
  for (final x in const [126.0, 166.0]) {
    car
      ..rod(rubber, p(x, -23, -17.6), p(x, -23, -11), 6, sides: 22)
      ..rod(rubber, p(x, -23, 11), p(x, -23, 17.6), 6, sides: 22);
  }
  k.plug(p(-14, -33, 14), V.up * -1, on: 'house', wiring: '12 فولت، أرضي، وخطين شبكة للكمبيوترات.', pins: 4, size: .8, up: d, fall: s * -1);
  for (final x in const [(10.0, 0.0), (-16.0, -8.0)]) {
    k.way('wire', [p(-14, -70, 14), p(-14, -44, 14), p(-8, -30, 14), p(-3, -14 + x.$2 * .2, x.$1), p(4, 0, x.$1), p(13, 10, x.$1)]);
  }
  _spread(k, const {
    'bracket': (-72, 0, 0), 'screws': (-92, 0, 0), 'ribs': (-44, 0, 0), 'house': (-38, 0, 0), 'vent': (-38, 20, 0), 'board': (-10, 0, 0), 'wave_chip': (4, 0, 0), 'shield': (16, 0, 0), 'antenna': (34, 0, 0), 'send': (44, 0, 0), //
    'take': (44, 0, 0), 'seal': (58, 0, 0), 'cover': (72, 0, 0), 'waves': (78, 0, 0), 'echo': (78, 0, 0), 'target': (78, 0, 0),
  });
  for (final id in ['pins', 'plug', 'wires']) {
    if (k.has(id)) k[id].piece.away = (k[id].piece.away ?? V.zero) + p(-38, 0);
  }
}
