import 'dart:math' as math;

import 'stock.dart';
import 'work.dart';

const _danger = 'أسلاكها البرتقالية بيها مئات الفولتات وتقتل. لا تفكها بنفسك، فقط فني هايبرد.';

/// The high-voltage half of hybrid and electric cars.
final hybridParts = [
  const Inside(
    'hv_battery', 'بطارية الهايبرد', _pack,
    works: 'عشرات الخلايا مربوطة ورا بعض حتى تجمع مئات الفولتات. لوحة صغيرة تراقب فولتية وحرارة كل خلية، ومروحة تبردها، وكونتاكتر يفصلها من تطفي السيارة.',
    checks: [
      _danger,
      'أول شي نظّف فلتر ومروحة البطارية، يمها فتحة بالكشن الخلفي.',
      'خلية وحدة ضعيفة تنزّل الكل، والفحص يبين فرق الفولتية بينهن.',
      'لا تخلي السيارة أشهر بدون تشغيل.',
    ],
  ),
  const Inside(
    'contactor', 'الكونتاكتر وحساس التيار', _contactor,
    works: 'ريليه عملاق يوصّل ويفصل مئات الفولتات. قبله مقاومة تشحن المكثف ببطء حتى ما تصير شرارة، وحلقة حوالين السلك تقيس التيار.',
    checks: [
      _danger,
      'اسمع: طگة أو طگتين من تشغّل. ماكو صوت يعني ما وصّل.',
      'بطارية الـ12 فولت الضعيفة تمنعه يوصّل، شيّكها أول.',
      'لازگ من جوّا: السيارة ترفض تشتغل حماية إلك.',
    ],
  ),
  const Inside(
    'hv_plug', 'الفيشة البرتقالية والعزل', _orangePlug,
    works: 'فيشة بيها سنين سميكين للفولتية العالية وسنين صغار للأمان. من تنسحب ينفصلون الصغار أول، فالكمبيوتر يفصل البطارية قبل لا تطلع شرارة.',
    checks: [
      _danger,
      'كود العزل يطلع هواي من رطوبة أو من سائل تبريد وصل للأسلاك.',
      'الكود يطلع بس بالمطر؟ ماي داخل لفيشة.',
      'فيشة ما مسدودة للآخر بعد تصليح تطلع كود الأمان.',
    ],
  ),
  const Inside(
    'charge_port', 'فتحة الشحن', _port,
    works: 'الشاحن والسيارة يتفاهمون أول بسلك صغير. بعدها مسمار يقفل الفيشة ويبدي التيار، وحساسات حرارة توقفه إذا حمت السنون.',
    checks: [
      'جرّب شاحن ثاني قبل كل شي.',
      'شوف السنون: سواد أو ذوبان يعني لا تشحن بيها.',
      'الفيشة عالگة؟ افتح أقفال السيارة، وأكو سحبة طوارئ بالصندوق.',
      'الفيش العادية بالبيت لازم سلكها سميك وتأريضها شغّال.',
    ],
  ),
  const Inside(
    'charger', 'الشاحن الداخلي والمحوّل', _charger,
    works: 'تحول كهرباء البيت المتناوبة لفولتية البطارية: ترانزستورات تقطّعها آلاف المرات بالثانية، ومحوّلة تنقلها بدون تلامس. ونفس الطريقة تنزّلها إلى 12 فولت بدل الدينمو.',
    checks: [
      _danger,
      'بطارية الـ12 فولت تفرغ وماكو دينمو؟ هذا المحوّل.',
      'مرات العطل بفيشة البيت مو بالسيارة، جرّب مكان ثاني.',
      'شيّك سائل تبريدها، تطفي من الحرارة.',
    ],
  ),
  const Inside(
    'inverter', 'الإنفرتر', _inverter,
    works: 'يحول تيار البطارية المستمر لثلاث موجات تلف الموتور. ستة مفاتيح إلكترونية تفتح وتسد آلاف المرات بالثانية، والماي يبردها من تحت.',
    checks: [
      _danger,
      'مضخة ماي الإنفرتر أول مشتبه بيه: شوف السائل يتحرك بخزانه.',
      'لا تفتح خزانه وهو حار.',
      'شوف إذا على سيارتك حملة استدعاء، صارت لهواي أنواع.',
    ],
  ),
  const Inside(
    'motor', 'موتور السحب الكهربائي', _motor,
    works: 'ثلاث موجات كهرباء تخلي المغناطيسية تدور داخل الملفات، والعضو بيه مغناطيس يلحقها. ومن تترك البنزين ينعكس ويصير دينمو يشحن البطارية.',
    checks: [
      _danger,
      'زيت گير بنوع غلط يخرب عزل الملفات.',
      'صوت صفير عالي يزيد وية السرعة: البيرنگات.',
      'بعد تبديل الموتور لازم معايرة حساس الزاوية.',
    ],
  ),
  const Inside(
    'fuel_cell', 'خلية الهيدروجين', _fuelCell,
    works: 'الهيدروجين يمر من جهة والهواء من جهة، وبينهم غشاء. الغشاء يمرر البروتون بس، فالإلكترون يلف من السلك ويصير كهرباء. وما يطلع منها غير ماي.',
    checks: [
      'الهيدروجين ينفجر ويتسرب بسهولة. لا تقرب، فقط وكالة.',
      'فلتر هواء الخلية إله موعد تبديل.',
      'ضعف بالشتا يصير من ماي يتجمد داخلها.',
    ],
  ),
];

void _pack(Work k) {
  const x = V.front, z = V.right;
  k.grain = .24;
  k('case', 'صندوق البطارية', 'فولاذ مربوط بالبدي ومختوم.', 'ضربة من تحت أو ماي داخله: عطل خطر.', Role.body, cut: 1).crate(grey, const V(0, -6, 0), const V(300, 86, 170), 3, gone: const [V.up, V.right, V.front]);
  final cells = k('cells', 'الخلايا', 'كل وحدة فولتية قليلة، ومربوطة وية اللي يمها.', 'وحدة تضعف فتنزّل السيارة كلها، وتگدر تتبدل وحدها.', Role.heater);
  final bars = k('bars', 'صفائح التوصيل', 'نحاس يربط الموجب بالسالب.', 'تخضر أو ترتخي: فولتية تقفز وتنزل.', Role.pins);
  for (var i = 0; i < 14; i++) {
    final a = -84.0 + i * 14.6;
    for (final c in const [-34.0, 34.0]) {
      cells.box(i.isEven ? blue : grey, V(a, -8, c), const V(12.6, 58, 60), cut: 1.4);
      for (final s in const [-1.0, 1.0]) {
        cells.rod(s * (i.isEven ? 1 : -1) > 0 ? red : steel, V(a, 21, c + s * 20), V(a, 26, c + s * 20), 3, sides: 12);
      }
      if (i < 13) bars.box(copper, V(a + 7.3, 27, c + (i.isEven ? 20 : -20)), const V(23, 2, 9), cut: .5);
    }
  }
  final taps = k('taps', 'أسلاك المراقبة', 'سلك من كل خلية للوحة.', 'واحد ينقطع: كود خلية وهي سليمة.', Role.wire);
  for (var i = 0; i < 13; i += 2) {
    final a = -76.7 + i * 14.6;
    taps.pipe([red, green, amber, white][(i ~/ 2) % 4], [V(a, 28, 54), V(a, 34, 58), V(a * .8 - 24, 36, 50), V(-104, 34, 30)], .8, sides: 6, steps: 14);
  }
  final sensor = k('ntc', 'حساسات الحرارة', 'بين الخلايا وعند دخول الهواء.', 'وحدة تنقطع فالسيارة تضعف القوة احتياط.', Role.sense);
  for (final a in const [-54.8, 3.6, 62.0]) {
    sensor
      ..ball(green, V(a, 24, 4), 3, sides: 12)
      ..pipe(dark, [V(a, 25, 4), V(a - 8, 31, 8), V(a * .8 - 26, 33, 20), const V(-104, 32, 20)], .7, sides: 5, steps: 12);
  }
  final sheet = k('board', 'لوحة المراقبة (BMS)', 'تقيس كل خلية وتوازن بينهن.', 'رطوبة أو تأكسد على فيشتها يطلع كودات كاذبة.', Role.chip);
  k.circuit(sheet, const V(-120, 22, 30), x, z * -1, 40, 96, chips: const [(-6, 26, 11), (-6, 4, 11), (-6, -20, 11), (11, 34, 5)], seed: 211);
  final box = k('relays', 'علبة الكونتاكترات', 'ثلاث ريليهات تفصل البطارية من تطفي السيارة.', 'تلزگ أو تحترق تماساتها.', Role.contact);
  for (final c in const [-62.0, -36.0]) {
    box
      ..rod(dark, V(-122, -44, c), V(-122, 4, c), 11, sides: 26)
      ..rod(copper, V(-126, 4, c), V(-126, 10, c), 3, sides: 12)
      ..rod(copper, V(-117, 4, c), V(-117, 10, c), 3, sides: 12);
  }
  k('current', 'حساس التيار', 'حلقة حوالين السلك تقيس الداخل والطالع.', 'قراءته تنحرف فمؤشر الشحن يخربط.', Role.magnet).ring(blue, -4, 4, 8, 13, at: const V(-140, -10, -10), axis: x, sides: 30, soft: .8);
  k('service', 'فيشة الأمان', 'من تنسحب تنقسم البطارية نصين وتصير أأمن.', 'مو راكبة للآخر: السيارة ما تشتغل.', Role.friction)
    ..box(orange, const V(134, 24, 40), const V(26, 22, 44), cut: 3)
    ..pipe(orange, const [V(134, 34, 24), V(134, 52, 26), V(134, 52, 54), V(134, 34, 56)], 3.4, sides: 10, steps: 18);
  k('fan', 'مروحة التبريد', 'تسحب هواء المقصورة على الخلايا.', 'تنسد بشعر وتراب: أشهر سبب لخراب البطارية.', Role.move, cut: 0, motion: const Spin(V(134, -8, -42), z, 2))
    ..blades(dark, const V(134, -8, -60), z, 12, 25, 0, 30, 20, sweep: -20, thick: 1.4, steps: 2)
    ..disc(dark, -32, -30, 25, at: const V(134, -8, -30), axis: z, sides: 32)
    ..rod(steel, const V(134, -8, -66), const V(134, -8, -20), 3);
  k('duct', 'مجرى الهواء', 'من فتحة يم الكشن الخلفي.', 'أغراض تسد الفتحة فتحمى البطارية.', Role.passage)
    ..box(dark, const V(134, 32, -42), const V(40, 3, 62), cut: 1)
    ..box(dark, const V(154, 6, -42), const V(3, 52, 62), cut: 1);
  k('filter', 'فلتر الهواء', 'يمسك الشعر والتراب.', 'نظّفه كل 20 ألف كيلو.', Role.filter).folds(paper, const V(134, 37, -70), const V(134, 37, -14), x * 34, V.up * 6, 14);
  k('cables', 'الأسلاك البرتقالية', 'تروح للإنفرتر. برتقالي يعني خطر.', 'عزلها ينجرح فالسيارة تفصل.', Role.plug)
    ..pipe(orange, const [V(-126, 12, -62), V(-138, 24, -62), V(-164, 20, -58), V(-184, -16, -54)], 5, sides: 12, steps: 18)
    ..pipe(orange, const [V(-126, 12, -36), V(-140, 22, -34), V(-166, 16, -30), V(-184, -18, -26)], 5, sides: 12, steps: 18);
  for (final (id, a, y, c) in const [('case', 0.0, -90.0, 0.0), ('cells', 0.0, 0.0, 0.0), ('bars', 0.0, 40.0, 0.0), ('ntc', 0.0, 64.0, 0.0), ('taps', 0.0, 88.0, 0.0), ('board', -50.0, 50.0, 30.0), ('relays', -60.0, 0.0, 0.0), ('current', -90.0, 0.0, 0.0), ('service', 50.0, 40.0, 30.0), ('fan', 60.0, 0.0, 0.0), ('duct', 100.0, 26.0, 0.0), ('filter', 100.0, 70.0, 0.0), ('cables', -80.0, 30.0, 0.0)]) {
    k[id].piece.away = V(a, y, c);
  }
  k
    ..way('current', const [V(100, 27, 54), V(40, 27, 54), V(-40, 27, 14), V(-100, 24, -20), V(-126, 14, -48), V(-184, -16, -54)])
    ..way('air', const [V(134, 70, -42), V(134, 40, -42), V(134, 0, -42), V(110, -10, -20), V(40, -10, 0), V(-60, -10, 0)]);
}

void _contactor(Work k) {
  const s = Work.side, d = Work.near;
  const axes = (s, V.up, d);
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  k
    ..axis = V.up
    ..grain = .2;
  k.solenoid(-46, -6, 22, moves: 'يصعد ويدفع الجسر للتماسات.', stuck: 'يعلگ أو تلتحم تماساته من شرارة.', back: 'يفصل الجسر أول ما تنقطع الكهرباء. هو أمانك.', stroke: 5, speed: .5, foot: 0);
  const go = Slide(V.up, 5, speed: .5, hard: true);
  k('rod', 'عمود الدفع', 'سيراميك يعزل الـ12 فولت عن العالي.', 'ينكسر فيصير صوت بدون توصيل.', Role.friction, motion: go).rod(white, p(0, -26), p(0, 13), 3.4, sides: 18);
  k('bridge', 'الجسر المتحرك', 'نحاس يوصّل الطرفين سوية.', 'ينحرق وجهه فترتفع حرارته.', Role.contact, motion: go)
    ..box(copper, p(0, 14), const V(50, 4, 15), axes: axes, cut: .8)
    ..rod(lamp, p(-18, 16), p(-18, 18.4), 5.4, sides: 22)
    ..rod(lamp, p(18, 16), p(18, 18.4), 5.4, sides: 22);
  k('fixed', 'التماسات الثابتة', 'رؤوس فضة على عمود نحاس سميك.', 'تلتحم من تشغيل المقاومة الأولية خربانة.', Role.pins);
  for (final a in const [-18.0, 18.0]) {
    k['fixed']
      ..rod(lamp, p(a, 23.6), p(a, 26), 5.4, sides: 22)
      ..rod(copper, p(a, 26), p(a, 58), 6, sides: 24)
      ..rod(copper, p(a, 58), p(a, 61), 9, sides: 28);
  }
  final chamber = k('chamber', 'حجرة الشرارة', 'سيراميك مليان غاز يطفي الشرارة.', 'تنشق فيتسرب الغاز وتطول الشرارة.', Role.seal, cut: 1);
  chamber
    ..crate(white, p(0, 22), const V(72, 46, 34), 3, gone: const [V.right], axes: axes)
    ..box(white, p(0, -2.5), const V(72, 3, 34), axes: axes, cut: .6);
  k('magnets', 'مغناطيس الإطفاء', 'يدفع الشرارة لبرّا حتى تنقطع.', 'راكب بالعكس بعد تصليح: ينفجر. لا تلعب بيه.', Role.magnet)
    ..box(iron, p(-39.4, 20), const V(5, 24, 20), axes: axes, cut: 1)
    ..box(iron, p(39.4, 20), const V(5, 24, 20), axes: axes, cut: 1);
  k('base', 'القاعدة', 'تعزل عن الصندوق.', 'تنكسر من البراغي.', Role.body)
    ..box(dark, p(0, -51), const V(76, 6, 50), axes: axes, cut: 2)
    ..box(dark, p(-34, -28), const V(5, 44, 40), axes: axes, cut: 1.4)
    ..box(dark, p(34, -28), const V(5, 44, 40), axes: axes, cut: 1.4);
  k('bus', 'صفائح البطارية', 'توصّل الطرف للكيبل.', 'برغي مرتخي يذوّب البلاستك.', Role.plug)
    ..box(copper, p(-42, 63), const V(64, 3.4, 16), axes: axes, cut: .8)
    ..box(copper, p(54, 63), const V(88, 3.4, 16), axes: axes, cut: .8);
  for (final a in const [-18.0, 18.0]) {
    k.bolt(k['bus'], p(a, 65), V.up, 3.4, 6);
  }
  final ring = p(72, 63);
  k('hall', 'حساس التيار', 'حلقة حديد مقطوعة وبالفتحة شريحة تحس بالمغناطيسية.', 'ينحرف صفره: مؤشر الشحن يخربط والسيارة تضعف.', Role.sense)
    ..arc(iron, -6, 6, 13, 20, 100, 440, at: ring, axis: s, sides: 44, soft: .6)
    ..box(blue, ring + V.up * 16.4 + d * 0, const V(10, 5, 5), axes: axes, cut: .4)
    ..box(board, ring + V.up * 24, const V(12, 1.4, 26), axes: axes, cut: .2);
  k('charge', 'مقاومة الشحن الأولي', 'تملي مكثف الإنفرتر على كيفه قبل التوصيل.', 'تنقطع: السيارة ما توصل لوضع READY.', Role.heater)
    ..box(white, p(-66, 30), const V(14, 40, 14), axes: axes, cut: 2)
    ..rod(steel, p(-66, 50), p(-66, 61), 1.8)
    ..pipe(copper, [p(-66, 10), p(-66, 2), p(-54, 0), p(-44, 4)], 1.8, sides: 8, steps: 12);
  k.plug(p(0, -40, 24), d, on: 'base', wiring: 'سلكين 12 فولت من كمبيوتر البطارية.', up: V.up);
  for (final (id, x, y) in const [('base', 0.0, -56.0), ('plug', 0.0, -56.0), ('wires', 0.0, -56.0), ('frame', -70.0, -20.0), ('coil', 0.0, -6.0), ('core', 60.0, 0.0), ('plunger', 60.0, -10.0), ('spring', 60.0, 0.0), ('rod', 0.0, 24.0), ('bridge', 0.0, 38.0), ('chamber', -90.0, 30.0), ('magnets', 0.0, 40.0), ('fixed', 0.0, 60.0), ('bus', 0.0, 90.0), ('hall', 40.0, 80.0), ('charge', -50.0, 60.0)]) {
    k[id].piece.away = p(x, y, id == 'plug' || id == 'wires' ? 30 : 0);
  }
  k.way('current', [p(-74, 65), p(-18, 65), p(-18, 40), p(-18, 18), p(0, 14), p(18, 18), p(18, 40), p(18, 65), p(98, 65)]);
}

void _orangePlug(Work k) {
  const s = Work.side, d = Work.near;
  k
    ..axis = s
    ..grain = .2;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  const axes = (s, V.up, d);
  k('socket', 'قاعدة الجهاز', 'على الإنفرتر أو البطارية.', 'تنشق فيدخل ماي.', Role.body, cut: 1)
    ..crate(orange, p(-26, 0), const V(40, 52, 66), 3, gone: const [V.right, V.front], axes: axes)
    ..box(alloy, p(-49, 0), const V(6, 78, 84), axes: axes, cut: 3);
  final cable = p(0, 0);
  for (final (i, c) in const [-15.0, 15.0].indexed) {
    void put(String id, String name, String job, String trouble, Role role, double cut, void Function(Made m) draw) => draw(i == 0 ? k(id, name, job, trouble, role, cut: cut) : k[id]);
    final at = cable + d * c;
    put('pins', 'السنون السميكة', 'تنقل مئات الفولتات وعشرات الأمبيرات.', 'ترتخي فتحمى وتذوب، أو تسود.', Role.pins, 0, (m) => m
      ..rod(lamp, at - s * 44, at - s * 8, 5, sides: 24)
      ..ball(lamp, at - s * 8, 5, sides: 20));
    put('grips', 'ماسكة السنون', 'صفائح نابض تلم السن من كل جهة.', 'تفقد قوتها من كثرة الفك.', Role.contact, 126, (m) => m..turn(gold, const [(-20, 5.4), (-20, 7.6), (16, 7.6), (16, 0), (12, 0), (12, 5.4)], at: at, sides: 28, soft: .4));
    put('cores', 'قلب الكيبل', 'مئات الشعيرات من نحاس.', 'ينكسر من الاهتزاز.', Role.wire, 0, (m) {
      for (var j = 0; j < 7; j++) {
        final v = j == 0 ? V.zero : (V.up * math.cos(j * math.pi / 3) + d * math.sin(j * math.pi / 3)) * 3.4;
        m.rod(copper, at + v + s * 14, at + v + s * 104, 1.7, sides: 8);
      }
    });
    put('sheath', 'العزل الداخلي', 'سيليكون يتحمل ألف فولت.', 'ينجرح أو يتشبع رطوبة: كود عزل.', Role.passage, 116, (m) => m..ring(white, 26, 90, 5.4, 7.4, at: at, sides: 30, soft: .3));
    put('braid', 'الشبكة المعدنية', 'تمنع التشويش على الراديو والحساسات.', 'تنفك من الفيشة: تشويش وكودات شبكة.', Role.filter, 122, (m) => m
      ..ring(steel, 32, 76, 7.6, 8.6, at: at, sides: 30, soft: .2)
      ..pipe(dark, [for (var j = 0; j <= 60; j++) at + s * (32 + j * .72) + (V.up * math.cos(j * .62) + d * math.sin(j * .62)) * 8.8], .35, sides: 4, smooth: false)
      ..pipe(dark, [for (var j = 0; j <= 60; j++) at + s * (32 + j * .72) + (V.up * math.cos(-j * .62) + d * math.sin(-j * .62)) * 8.8], .35, sides: 4, smooth: false));
    put('jacket', 'الغلاف البرتقالي', 'لونه تحذير بكل سيارات العالم.', 'أي جرح بيه يوقف السيارة.', Role.seal, 128, (m) => m..ring(orange, 38, 62, 9, 11.6, at: at, sides: 32, soft: .4));
    put('seals', 'جلدات الماي', 'وحدة على الكيبل ووحدة على الفيشة.', 'تتلف فيدخل ماي وينزل العزل.', Role.friction, 126, (m) {
      for (final h in const [28.0, 32.0]) {
        m.seal(h, 10.4, 1.7, stuff: rubber, at: at);
      }
    });
  }
  k('lock', 'سنون الأمان (HVIL)', 'دائرة 12 فولت صغيرة. من تنفك الفيشة تنقطع قبل العالي.', 'ما تلامس: السيارة تحسب الفيشة مفتوحة وترفض تشتغل.', Role.sense)
    ..rod(gold, p(-44, 16, -4), p(-18, 16, -4), 1.2, sides: 10)
    ..rod(gold, p(-44, 16, 4), p(-18, 16, 4), 1.2, sides: 10)
    ..box(green, p(-8, 16, 0), const V(18, 6, 15), axes: axes, cut: 1);
  k('house', 'جسم الفيشة', 'بلاستك مقاوم للحرارة.', 'تنكسر أذنه فتطلع من مكانها.', Role.plug, cut: 1)
    .crate(orange, p(8, 0), const V(54, 42, 58), 3, gone: const [V.right, V.front, V(-1, 0, 0)], axes: axes);
  k('lever', 'ذراع القفل', 'مرحلتين: يفصل الأمان أول، وبعده العالي.', 'ينكسر من سحبة قوية.', Role.move, motion: Sway(p(0, 0), d, .5, speed: .3))
    ..box(orange, p(0, 26, -32), const V(9, 60, 4), axes: axes, cut: 1)
    ..box(orange, p(0, 54, 0), const V(10, 6, 66), axes: axes, cut: 1.6)
    ..box(orange, p(0, 40, 32), const V(9, 32, 4), axes: axes, cut: 1);
  k('mark', 'ملصق التحذير', 'مثلث أصفر: فولتية عالية.', 'إذا انمسح لا تحسبها عادية.', Role.chip)
    .plate(amber, [p(-49, 32, 48), p(-49, 14, 38), p(-49, 14, 58)], s * 1.2);
  k.line(['socket', 'pins', 'lock', 'grips', 'house', 'seals', 'jacket', 'braid', 'sheath', 'cores'], gap: 10, stays: 'house');
  final h = k['house'].piece.away ?? V.zero;
  k['lever'].piece.away = h + V.up * 40;
  k['mark'].piece.away = k['socket'].piece.away! + V.up * 20;
  k['lock'].piece.away = k['lock'].piece.away! + V.up * 34;
  k.way('current', [p(104, 0, 15), p(40, 0, 15), p(0, 0, 15), p(-44, 0, 15)]);
}

void _port(Work k) {
  const s = Work.side, d = Work.near;
  const axes = (s, V.up, d);
  k
    ..axis = d
    ..grain = .2;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  final face = k('face', 'وجه الفتحة', 'شكله يخلي الفيشة تركب باتجاه واحد.', 'يتشقق من فيشة مسحوبة وهي شغّالة.', Role.body);
  face
    ..ring(dark, -30, 14, 32, 36, at: p(0, 26), sides: 52, soft: 1, whole: true)
    ..disc(dark, -10, -5, 32, at: p(0, 26), sides: 52)
    ..box(dark, p(0, -36, -8), const V(84, 42, 5), axes: axes, cut: 1)
    ..box(dark, p(0, -57, -8), const V(88, 4, 44), axes: axes, cut: 1.4)
    ..box(dark, p(-43, -36, -8), const V(4, 42, 44), axes: axes, cut: 1.4)
    ..box(dark, p(43, -36, -8), const V(4, 42, 44), axes: axes, cut: 1.4);
  final ac = k('ac', 'سنون الشحن العادي', 'كهرباء البيت: خطين وتعادل وتأريض.', 'تسود أو تذوب من ارتخاء.', Role.pins), hold = k('sleeves', 'أكمام السنون', 'تمنع إصبعك يوصل للسن.', 'تنكسر، وهسه الفتحة خطرة.', Role.seal);
  for (final (x, y, r) in const [(-15.0, 36.0, 4.4), (15.0, 36.0, 4.4), (-19.0, 16.0, 4.4), (19.0, 16.0, 4.4), (0.0, 10.0, 5.0)]) {
    ac.rod(lamp, p(x, y, -22), p(x, y, 6), r * .62, sides: 18);
    hold.ring(grey, -6, 9, r * .8, r * 1.5, at: p(x, y), sides: 26, soft: .5, whole: true);
  }
  k('talk', 'سنون التفاهم', 'وحد يخبر شگد التيار المسموح، والثاني يخبر إن الفيشة راكبة.', 'وسخ عليها: ما يبدي الشحن أبداً.', Role.sense)
    ..rod(gold, p(-9, 47, -22), p(-9, 47, 4), 1.8, sides: 14)
    ..rod(gold, p(9, 47, -22), p(9, 47, 4), 1.8, sides: 14)
    ..ring(grey, -6, 8, 2.4, 4.4, at: p(-9, 47), sides: 20, soft: .4, whole: true)
    ..ring(grey, -6, 8, 2.4, 4.4, at: p(9, 47), sides: 20, soft: .4, whole: true);
  k('dc', 'سنون الشحن السريع', 'تيار مستمر مباشرة للبطارية، لحد 500 أمبير.', 'تحمى فالشحن ينزل وحده.', Role.contact);
  for (final x in const [-20.0, 20.0]) {
    k['dc']
      ..rod(lamp, p(x, -36, -26), p(x, -36, 6), 7, sides: 26)
      ..ring(grey, -6, 10, 9, 14, at: p(x, -36), sides: 32, soft: .8, whole: true);
  }
  k('ntc', 'حساسات حرارة السنون', 'لازگة على السنون من ورا.', 'تنقطع: يشحن ببطء بس.', Role.heater)
    ..ball(green, p(-20, -26, -26), 3.4, sides: 14)
    ..ball(green, p(20, -26, -26), 3.4, sides: 14)
    ..pipe(dark, [p(-20, -26, -28), p(-10, -14, -40), p(0, -4, -48)], .9, sides: 6, steps: 12)
    ..pipe(dark, [p(20, -26, -28), p(10, -14, -40), p(0, -4, -48)], .9, sides: 6, steps: 12);
  k('bolt', 'مسمار القفل', 'يدخل بالفيشة حتى ما أحد يسحبها.', 'يعلگ فالفيشة ما تطلع.', Role.move, motion: const Slide(V.up, -9, speed: .4, hard: true)).rod(steel, p(0, 60, 2), p(0, 82, 2), 3, sides: 16);
  k('actuator', 'موتور القفل', 'يدفع المسمار ويسحبه.', 'يموت بالبرد أو من ماي.', Role.magnet)
    ..box(blue, p(0, 84, -10), const V(46, 24, 26), axes: axes, cut: 2.6)
    ..rod(white, p(16, 84, 3), p(16, 84, 8), 7, sides: 24);
  k('cables', 'الأسلاك البرتقالية', 'للشاحن الداخلي وللبطارية.', 'عزلها ينجرح: كود عزل.', Role.wire);
  for (final (x, y, r) in const [(-20.0, -36.0, 7.0), (20.0, -36.0, 7.0), (0.0, 26.0, 6.0)]) {
    k['cables'].pipe(orange, [p(x, y, -26), p(x, y, -50), p(x * .9, y - 14, -78), p(x * .8, y - 50, -96)], r, sides: 14, steps: 20);
  }
  k('ring', 'جلدة الفتحة', 'تمنع ماي الغسل يدخل.', 'تيبس.', Role.friction).box(rubber, p(0, 4, -31), const V(112, 140, 3), axes: axes, cut: 1.4);
  k('drain', 'تصريف الماي', 'ينزّل ماي المطر من الفتحة.', 'ينسد فيتجمع ماي داخلها.', Role.passage).pipe(rubber, [p(30, -58, 4), p(34, -70, -4), p(38, -92, -20)], 3, sides: 10, steps: 12);
  k('light', 'لمبة الحالة', 'أخضر يشحن، أحمر عطل.', 'لونها يخبرك قبل الفحص.', Role.chip)
    ..arc(green, 13, 15.4, 37, 40, 20, 160, at: p(0, 26), sides: 40, soft: .3)
    ..box(board, p(0, 66, 2), const V(30, 5, 1.4), axes: axes, cut: .2);
  final hinge = p(-62, 20, 14);
  k('flap', 'الباب', 'يسد الفتحة.', 'مفصله أو قفله يعلگ.', Role.gear, motion: Sway(hinge, V.up, .5, speed: .25))
    ..box(red, p(-100, 10, 40), const V(80, 120, 3), axes: ((s * -.84 + d * .54).unit, V.up, (d * .84 + s * .54).unit), cut: 1.2)
    ..rod(dark, p(-62, -10, 14), p(-62, 40, 14), 4, sides: 18);
  k.plug(p(14, 84, -23), d * -1, on: 'actuator', wiring: 'موتور القفل، حساساته، سنون التفاهم والحرارة، واللمبة.', pins: 8, fall: V.up * -1);
  for (final (id, x, y, z) in const [('flap', -50.0, 0.0, 40.0), ('light', 0.0, 40.0, 60.0), ('sleeves', 0.0, 0.0, 70.0), ('face', 0.0, 0.0, 30.0), ('ac', 60.0, 30.0, 30.0), ('talk', 60.0, 60.0, 30.0), ('dc', 70.0, -20.0, 30.0), ('ntc', 90.0, -60.0, 0.0), ('bolt', 0.0, 40.0, 0.0), ('actuator', 0.0, 66.0, -10.0), ('ring', -20.0, 0.0, -40.0), ('cables', -30.0, -40.0, -70.0), ('drain', 30.0, -40.0, 0.0), ('plug', 0.0, 66.0, -30.0), ('wires', 0.0, 66.0, -30.0)]) {
    k[id].piece.away = p(x, y, z);
  }
}

void _charger(Work k) {
  const x = V.front, z = V.right;
  k.grain = .22;
  k('case', 'الصندوق', 'ألمنيوم تحته مجرى سائل تبريد.', 'تنشق جلدته فيدخل ماي.', Role.body, cut: 1).crate(alloy, const V(0, -4, 0), const V(210, 58, 140), 4, gone: const [V.up, V.right, V.front]);
  final sheet = k('board', 'اللوحة الرئيسية', 'كل القطع ملحومة عليها.', 'لحام يبرد فتقطع وتوصل.', Role.chip);
  k.circuit(sheet, const V(0, -18, 0), x, z * -1, 192, 122, chips: const [(62, -40, 13), (62, -16, 8), (82, -40, 7)], seed: 221, thick: 2);
  k('choke', 'ملف التنعيم', 'يمنع التشويش يرجع لكهرباء البيت.', 'يزن أو يحمى.', Role.coil);
  for (final (a, c) in const [(-78.0, 36.0), (-78.0, -2.0)]) {
    k['choke']
      ..ring(iron, -7, 7, 7, 13, at: V(a, -2, c), axis: x, sides: 34, soft: 1.4, whole: true)
      ..pipe(copper, [for (var i = 0; i <= 96; i++) V(a, -2, c) + (V.up * math.cos(i * .0655) + z * math.sin(i * .0655)) * (10 + 4.6 * math.cos(i * 1.18)) + x * (8.4 * math.sin(i * 1.18))], .9, sides: 5, smooth: false);
  }
  k('bridge', 'مجموعة التعديل', 'تحول المتناوب لمستمر.', 'تنضرب من ارتفاع كهرباء المولدة. استعمل حماية.', Role.friction).box(dark, const V(-48, -9, 38), const V(20, 16, 6), cut: 1);
  final caps = k('caps', 'المكثفات', 'تخزن وتنعّم الفولتية.', 'تنتفخ: بطنها من فوق مو عدل.', Role.spring);
  for (final (a, c) in const [(-20.0, 42.0), (6.0, 42.0), (-20.0, 14.0), (6.0, 14.0)]) {
    caps
      ..rod(blue, V(a, -17, c), V(a, 16, c), 11.4, sides: 28)
      ..rod(steel, V(a, 16, c), V(a, 16.8, c), 9.4, sides: 26);
  }
  k('switches', 'الترانزستورات', 'تفتح وتسد 100 ألف مرة بالثانية.', 'أكثر شي ينحرق بيها.', Role.contact);
  k('sinks', 'ريش التبريد', 'تسحب حرارة الترانزستورات للسائل.', 'المعجون الحراري يجف.', Role.heater);
  for (var i = 0; i < 5; i++) {
    final a = -60.0 + i * 20;
    k['switches']
      ..box(dark, V(a, -4, -46), const V(12, 16, 4), cut: .6)
      ..box(steel, V(a, 7, -47), const V(12, 7, 1.4), cut: .3);
    for (final leg in const [-3.4, 0.0, 3.4]) {
      k['switches'].box(steel, V(a + leg, -14, -46), const V(1.1, 6, .8), cut: 0);
    }
  }
  k['sinks'].box(alloy, const V(-20, -3, -52), const V(110, 28, 5), cut: 1);
  for (var i = 0; i < 10; i++) {
    k['sinks'].box(alloy, V(-70.0 + i * 11, 0, -59), const V(2.4, 32, 11), cut: .3);
  }
  k('transformer', 'المحوّلة', 'تنقل الطاقة بالمغناطيسية، فالبيت ما يلامس البطارية.', 'صوت أزيز أو ريحة حرق.', Role.magnet)
    ..box(iron, const V(48, 16, 26), const V(48, 9, 26), cut: 1.4)
    ..box(iron, const V(48, -12, 26), const V(48, 9, 26), cut: 1.4)
    ..box(iron, const V(28.5, 2, 26), const V(9, 20, 26), cut: 1)
    ..box(iron, const V(67.5, 2, 26), const V(9, 20, 26), cut: 1)
    ..winding(-7, 11, 8, 14.6, at: const V(48, 0, 26), axis: V.up, turns: 10, layers: 3, sides: 30);
  k('out12', 'محوّل الـ12 فولت', 'يشحن البطارية الصغيرة بدل الدينمو.', 'يموت: تفرغ بطارية الـ12 والسيارة تطفي.', Role.gear)
    ..box(iron, const V(70, 0, -10), const V(30, 26, 22), cut: 2)
    ..box(copper, const V(70, 14, -10), const V(12, 2, 34), cut: .4);
  k('fuse', 'الفيوز', 'يحترق قبل لا يحترق غيره.', 'محروق يعني أكو سبب وراه.', Role.pins)
    ..rod(white, const V(-92, -8, -30), const V(-92, -8, -8), 4.4, sides: 20)
    ..rod(steel, const V(-92, -8, -34), const V(-92, -8, -30), 4.8, sides: 20)
    ..rod(steel, const V(-92, -8, -8), const V(-92, -8, -4), 4.8, sides: 20);
  k('water', 'مجرى التبريد', 'سائل تبريد يمر تحت كل شي.', 'ناقص أو بيه هواء: تطفي من الحرارة.', Role.passage)
    ..rod(alloy, const V(-104, -26, -50), const V(-128, -26, -50), 7, sides: 24)
    ..rod(alloy, const V(-104, -26, 50), const V(-128, -26, 50), 7, sides: 24)
    ..box(blue, const V(0, -27, 0), const V(190, 5, 120), cut: 1);
  k('seal', 'الجلدة', 'تختم الغطاء.', 'تنضغط غلط بعد تصليح.', Role.seal).pipe(rubber, const [V(-103, 26, 68), V(-103, 26, -68), V(103, 26, -68)], 1.6, sides: 8, smooth: false);
  k('lid', 'الغطاء', 'لا تفتحه: المكثفات تضل مشحونة.', 'ملصق التحذير عليه مو للزينة.', Role.filter, cut: 1)
    ..box(alloy, const V(0, 30, 20), const V(212, 4, 100), cut: 1.4, gone: true)
    ..box(alloy, const V(0, 30, -50), const V(212, 4, 40), cut: 1.4);
  k('hv', 'أسلاك البطارية', 'فولتية عالية طالعة.', 'فيشتها ما راكبة زين: كود أمان.', Role.wire)
    ..pipe(orange, const [V(104, 0, -40), V(124, 0, -40), V(146, -8, -38), V(160, -34, -36)], 5, sides: 12, steps: 16)
    ..pipe(orange, const [V(104, 0, -58), V(124, 0, -58), V(146, -8, -56), V(160, -34, -54)], 5, sides: 12, steps: 16);
  k.plug(const V(107, 4, -16), x, on: 'case', wiring: 'شبكة السيارة، إشارة التشغيل، وسلك الأمان.', pins: 8);
  for (final (id, a, y, c) in const [('case', 0.0, -60.0, 0.0), ('water', 0.0, -100.0, 0.0), ('board', 0.0, 0.0, 0.0), ('choke', -50.0, 20.0, 20.0), ('fuse', -60.0, 14.0, -10.0), ('bridge', -20.0, 60.0, 30.0), ('caps', 0.0, 44.0, 30.0), ('switches', 0.0, 40.0, -30.0), ('sinks', 0.0, 60.0, -60.0), ('transformer', 40.0, 50.0, 20.0), ('out12', 60.0, 24.0, 0.0), ('seal', 0.0, 96.0, 0.0), ('lid', 0.0, 126.0, 0.0), ('hv', 60.0, -40.0, 0.0), ('plug', 40.0, -60.0, 0.0), ('wires', 40.0, -60.0, 0.0)]) {
    k[id].piece.away = V(a, y, c);
  }
}

void _inverter(Work k) {
  const x = V.front, z = V.right;
  k.grain = .22;
  k('case', 'الصندوق', 'ألمنيوم يلم كل شي ويوصله بالأرضي.', 'ينشق من ضربة فيدخل ماي.', Role.body, cut: 1).crate(alloy, const V(0, 6, 0), const V(220, 66, 150), 4, gone: const [V.up, V.right, V.front]);
  final cooler = k('cooler', 'مبرّد الإبر', 'مئات الإبر الألمنيوم داخل الماي.', 'ينسد من سائل وسخ: يحمى ويفصل.', Role.heater);
  cooler.box(alloy, const V(-10, -12, -20), const V(176, 4, 78), cut: .8);
  for (var i = 0; i < 15; i++) {
    for (var j = 0; j < 5; j++) {
      cooler.rod(alloy, V(-88.0 + i * 11.2, -26, -48 + j * 14.0 + (i.isEven ? 0 : 5)), V(-88.0 + i * 11.2, -14, -48 + j * 14.0 + (i.isEven ? 0 : 5)), 1.9, sides: 6, cut: 0);
    }
  }
  k('water', 'مجرى الماي', 'مضخة صغيرة وحدها تدفعه.', 'مضخته تموت: كود حرارة الإنفرتر.', Role.passage)
    ..rod(alloy, const V(-110, -19, -46), const V(-134, -19, -46), 7.4, sides: 24)
    ..rod(alloy, const V(-110, -19, 6), const V(-134, -19, 6), 7.4, sides: 24);
  final power = k('power', 'وحدات القوة (IGBT)', 'ثلاث وحدات، بكل وحدة مفتاحين يفتحون ويسدون آلاف المرات.', 'لحامها يتشقق من حار وبارد لآلاف المرات.', Role.contact), chips = k('dies', 'شرائح السيليكون', 'التيار كله يمر من هذي القطع الصغيرة.', 'وحدة تنضرب فالسيارة توقف فوراً.', Role.gear);
  for (final a in const [-62.0, -8.0, 46.0]) {
    power
      ..box(dark, V(a, -7, -20), const V(48, 5, 72), cut: 1)
      ..box(white, V(a, -4, -20), const V(40, 1.4, 60), cut: .2);
    for (final (u, v) in const [(-10.0, -14.0), (10.0, -14.0), (-10.0, 14.0), (10.0, 14.0)]) {
      chips.box(lamp, V(a + u, -2.8, -20 + v), const V(12, 1, 11), cut: .1);
      for (var i = 0; i < 4; i++) {
        chips.pipe(gold, [V(a + u - 4 + i * 2.6, -2, -20 + v), V(a + u - 4 + i * 2.6, 1.6, -20 + v + 6), V(a + u - 4 + i * 2.6, -3, -20 + v + 11)], .35, sides: 4, steps: 5);
      }
    }
  }
  final sheet = k('driver', 'لوحة التشغيل', 'تعطي أمر الفتح والسد لكل مفتاح بلحظته.', 'رطوبة أو شرارة تخربها.', Role.chip);
  k.circuit(sheet, const V(-8, 16, -20), x, z * -1, 168, 74, chips: const [(-54, 8, 10), (0, 8, 10), (54, 8, 10), (-54, -22, 7), (0, -22, 7), (54, -22, 7)], seed: 231, thick: 1.6);
  k('cap', 'المكثف الجبير', 'يخزن ويصلّب الفولتية قبل المفاتيح.', 'يضل مشحون دقايق بعد الطفي. خطر.', Role.spring)
    ..box(dark, const V(-14, -4, 44), const V(168, 34, 34), cut: 3)
    ..box(copper, const V(-14, 14, 38), const V(156, 1.6, 12), cut: .2)
    ..box(copper, const V(-14, 17, 48), const V(156, 1.6, 12), cut: .2);
  final phases = k('phases', 'صفائح U V W', 'ثلاث نحاسات تاخذ الموجات للموتور.', 'برغي مرتخي يذوّبها.', Role.pins), sense = k('hall', 'حساسات التيار', 'حلقة حوالين كل نحاسة.', 'وحدة تنحرف: رجّة من الموتور الكهربائي.', Role.sense);
  final out = k('out', 'أسلاك الموتور', 'ثلاثة برتقالي.', 'تماس بينهن: كود طور.', Role.wire);
  for (final (i, a) in const [-62.0, -8.0, 46.0].indexed) {
    phases
      ..box(copper, V(a, 1, -58), const V(16, 3, 26), cut: .5)
      ..box(copper, V(a, 10, -70), const V(16, 20, 3), cut: .5);
    sense.arc([amber, green, red][i], -5, 5, 11, 15, 0, 360, at: V(a, 10, -70), axis: V.up, sides: 24, soft: .6);
    out.pipe(orange, [V(a, 20, -70), V(a, 34, -74), V(a, 44, -92), V(a, 30, -120)], 6, sides: 14, steps: 18);
  }
  k('temp', 'حساس الحرارة', 'لازگ على المبرّد.', 'ينقطع: السيارة تنزل قوتها.', Role.friction)
    ..rod(gold, const V(88, -10, -34), const V(88, 2, -34), 5, sides: 20)
    ..pipe(dark, const [V(88, 2, -34), V(88, 12, -32), V(80, 17, -24)], 1, sides: 6, steps: 10);
  final brain = k('brain', 'كمبيوتر الموتور', 'يحسب الزاوية والسرعة ويقرر الموجات.', 'يحتاج برمجة بعد تبديله.', Role.magnet);
  k.circuit(brain, const V(-20, 30, 10), x, z * -1, 130, 70, chips: const [(-20, 4, 20), (24, 14, 11), (24, -14, 9), (48, 2, 8)], seed: 233, sheet: blue);
  k('seal', 'الجلدة', 'تختم الغطاء من الماي.', 'لا تعيد استعمالها.', Role.seal).pipe(rubber, const [V(-108, 40, 72), V(-108, 40, -72), V(108, 40, -72)], 1.7, sides: 8, smooth: false);
  k('lid', 'الغطاء', 'بيه مفتاح أمان: إذا انفتح تفصل البطارية.', 'لا تفتحه.', Role.filter, cut: 1)
    ..box(alloy, const V(0, 43, 24), const V(222, 4, 104), cut: 1.4, gone: true)
    ..box(alloy, const V(0, 43, -52), const V(222, 4, 46), cut: 1.4);
  k('dc', 'داخل من البطارية', 'موجب وسالب، مئات الفولتات.', 'العزل ينزل من رطوبة.', Role.plug)
    ..pipe(orange, const [V(82, 14, 38), V(120, 16, 38), V(142, 8, 40), V(156, -20, 42)], 6, sides: 14, steps: 18)
    ..pipe(orange, const [V(82, 17, 56), V(120, 18, 56), V(142, 10, 58), V(156, -18, 60)], 6, sides: 14, steps: 18);
  for (final (id, a, y, c) in const [('case', 0.0, -80.0, 0.0), ('water', -30.0, -80.0, 0.0), ('cooler', 0.0, -36.0, 0.0), ('power', 0.0, 0.0, 0.0), ('dies', 0.0, 22.0, 0.0), ('temp', 40.0, 0.0, 0.0), ('driver', 0.0, 44.0, 0.0), ('phases', 0.0, 10.0, -40.0), ('hall', 0.0, 40.0, -40.0), ('out', 0.0, 40.0, -70.0), ('cap', 0.0, 0.0, 60.0), ('dc', 50.0, 0.0, 60.0), ('brain', 0.0, 76.0, 0.0), ('seal', 0.0, 104.0, 0.0), ('lid', 0.0, 130.0, 0.0)]) {
    k[id].piece.away = V(a, y, c);
  }
  k
    ..way('current', const [V(156, -18, 60), V(120, 18, 56), V(40, 17, 48), V(-8, 0, 0), V(-8, 0, -50), V(-8, 20, -70), V(-8, 44, -92), V(-8, 30, -120)])
    ..way('water', const [V(-150, -19, -46), V(-100, -19, -46), V(60, -19, -46), V(76, -19, -20), V(60, -19, 6), V(-100, -19, 6), V(-150, -19, 6)]);
}

void _motor(Work k) {
  const s = Work.side;
  k
    ..axis = s
    ..grain = .22;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + Work.near * z;
  const turn = Spin(V.zero, s, .8);
  k('jacket', 'الغلاف وقميص التبريد', 'سائل تبريد أو زيت يمر بقنواته الحلزونية.', 'ينسد أو يسرّب للداخل: عزل الملفات ينزل.', Role.body, cut: 120)
    .turn(alloy, [(-52, 70), (-52, 88), (52, 88), (52, 70), (46, 70), for (var i = 5; i >= 0; i--) ...[(-37.0 + i * 15, 70), (-37.0 + i * 15, 80), (-45.0 + i * 15, 80), (-45.0 + i * 15, 70)]], sides: 60, soft: .5);
  k('stator', 'العضو الثابت', 'مئات الصفائح الحديد الرقيقة، بيها مجاري للنحاس.', 'صفائحه تتلامس فيحمى.', Role.magnet, cut: 124)
    .shape(iron, -36, 36, (_) => 69, (t) => (t * 24 / math.pi).floor().isEven ? 46 : 58, sides: 192);
  final pins = k('hairpins', 'ملفات النحاس', 'قضبان نحاس مربعة، ثلاث أطوار: U و V و W.', 'العزل ينحرق أو طور ينقطع: السيارة توقف.', Role.coil, cut: 124);
  final colours = [copper, gold, orange];
  final (from, to) = pins.gap(s);
  final (_, u, w) = around(s);
  for (var i = 0; i < 24; i++) {
    final a = (i * 2 + 1.5) * math.pi / 24;
    final t = (a - from) % (2 * math.pi);
    if (t < (to - from) % (2 * math.pi)) continue;
    V q(double h, double angle, double r) => s * h + (u * math.cos(angle) + w * math.sin(angle)) * r;
    final c = colours[(i ~/ 2) % 3];
    pins
      ..rod(c, q(-36, a, 52), q(-42, a, 52), 2.6, sides: 6, cut: 0)
      ..pipe(c, [q(36, a, 49), q(42, a, 49), q(48, a + .13, 52), q(42, a + .26, 55), q(36, a + .26, 55)], 2.2, sides: 6, steps: 8)
      ..pipe(c, [q(-42, a, 52), q(-46, a - .06, 53), q(-49, a - .12, 54)], 2.2, sides: 6, steps: 5);
  }
  k('rotor', 'العضو الدوّار', 'حديد مغروس بداخله مغناطيس.', 'يلامس الثابت إذا البيرنگ تلف.', Role.move, cut: 128, motion: turn).turn(steel, const [(-35, 14), (-35, 44.6), (35, 44.6), (35, 14)], sides: 60, soft: .8);
  k('magnets', 'المغناطيس', 'من أقوى الأنواع، على شكل حرف V.', 'يضعف إذا حمى كلش: العزم ينزل للأبد.', Role.heater, motion: turn);
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4 + .2;
    for (final lean in const [-1.0, 1.0]) {
      final b = a + lean * .17, out = u * math.cos(b) + w * math.sin(b), side = s.cross(out), face = (side + out * (lean * .45)).unit;
      k['magnets']
        ..box(blue, out * 39 + s * 35.6, V(1.6, 13, 4), axes: (s, face, s.cross(face)), cut: .2, lift: .3)
        ..box(blue, out * 39 - s * 35.6, V(1.6, 13, 4), axes: (s, face, s.cross(face)), cut: .2, lift: .3);
    }
  }
  k('shaft', 'العمود', 'ينقل العزم لتروس السرعة.', 'سنونه تنبري من زيت ناقص.', Role.friction, motion: turn)
    ..rod(steel, p(-74, 0), p(66, 0), 13.6, sides: 34)
    ..cog(steel, 66, 86, 13, 18, hole: 5, whole: true);
  k('bearings', 'البيرنگات', 'اثنين، يشيلون لحد 20 ألف لفة بالدقيقة.', 'صفير يعلى وية السرعة.', Role.bearing, cut: 122);
  for (final h in const [-56.0, 56.0]) {
    k.bearing(k['bearings'], p(h, 0), s, 13.8, 28, 13, balls: 9);
  }
  k('caps', 'الأغطية', 'تمسك البيرنگات بالمركز.', 'تنشق من ضربة.', Role.gear, cut: 126)
    ..turn(alloy, const [(-66, 29), (-66, 40), (-58, 86), (-52, 86), (-52, 68), (-58, 40), (-62, 29)], sides: 52, soft: .8)
    ..turn(alloy, const [(66, 29), (66, 40), (58, 86), (52, 86), (52, 68), (58, 40), (62, 29)], sides: 52, soft: .8);
  k('resolver', 'حساس الزاوية (الريزولفر)', 'يعرف مكان العضو بالدرجة حتى الموجة تجي بوقتها.', 'ينحرف أو ينقطع: رجّة قوية وبعدها توقف.', Role.sense, cut: 124)
    ..ring(iron, -84, -76, 24, 30, sides: 44, soft: .6)
    ..ring(blue, -83, -77, 19, 24, sides: 44, soft: .4);
  k('target', 'قرص الحساس', 'شكله مو دائري، فالمسافة تتغير وية اللف.', 'ينفلت من العمود.', Role.filter, motion: turn).shape(steel, -83, -77, (t) => 16 + 2.2 * math.cos(t * 4), (_) => 9, sides: 64, whole: true);
  k('ntc', 'حساس حرارة الملفات', 'مغروس بين النحاس.', 'ينقطع: قوة نازلة احتياط.', Role.chip)
    ..ball(green, p(47, 50, 14), 3.6, sides: 14)
    ..pipe(dark, [p(47, 53, 14), p(48, 70, 18), p(52, 96, 16)], 1.1, sides: 6, steps: 12);
  k('phases', 'أسلاك الأطوار الثلاثة', 'تجي من الإنفرتر.', 'طرف مرتخي يحترق ويطلع كود طور.', Role.wire);
  for (final (i, c) in const [-16.0, 0.0, 16.0].indexed) {
    k['phases']
      ..rod(copper, p(-50, 56, c), p(-50, 92, c), 3, sides: 14)
      ..pipe(orange, [p(-50, 92, c), p(-50, 108, c), p(-66, 122, c), p(-92, 124.0 - i, c)], 5.4, sides: 12, steps: 16);
  }
  k('ports', 'فتحات التبريد', 'داخل وطالع للسائل.', 'هوز يسرّب.', Role.passage)
    ..rod(alloy, p(-30, 84, -20), p(-30, 104, -20), 6.4, sides: 22)
    ..rod(alloy, p(34, 84, -20), p(34, 104, -20), 6.4, sides: 22);
  k('seal', 'جلدة العمود', 'تفصل زيت الگير.', 'تسرّب فيدخل زيت للملفات.', Role.seal, cut: 120).ring(rubber, 64, 69, 14, 20, sides: 36, soft: .6);
  k.line(['target', 'resolver', 'caps', 'bearings', 'stator', 'hairpins', 'rotor'], gap: 16, stays: 'stator');
  for (final (id, x, y) in const [('target', -190.0, 0.0), ('resolver', -150.0, 0.0), ('caps', 0.0, -170.0), ('bearings', 0.0, 120.0), ('jacket', -10.0, 190.0), ('stator', -60.0, 0.0), ('hairpins', 60.0, 0.0), ('rotor', 170.0, 0.0), ('magnets', 170.0, 0.0), ('shaft', 170.0, -100.0), ('seal', 210.0, 0.0), ('ntc', 60.0, 40.0), ('phases', -90.0, 60.0), ('ports', -10.0, 230.0)]) {
    k[id].piece.away = p(x, y);
  }
}

void _fuelCell(Work k) {
  const s = Work.side, d = Work.near;
  const axes = (s, V.up, d);
  k
    ..axis = s
    ..grain = .22;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  k('ends', 'صفائح النهاية', 'تكبس مئات الخلايا على بعض بأطنان.', 'ترتخي براغيها فتسرّب.', Role.body)
    ..box(alloy, p(-86, 0), const V(12, 120, 92), axes: axes, cut: 2.4)
    ..box(alloy, p(86, 0), const V(12, 120, 92), axes: axes, cut: 2.4);
  k('collectors', 'صفائح جمع التيار', 'نحاس مطلي ذهب، موجب وسالب.', 'تتأكسد.', Role.pins)
    ..box(gold, p(-78, 8), const V(2.4, 124, 80), axes: axes, cut: .4)
    ..box(gold, p(78, 8), const V(2.4, 124, 80), axes: axes, cut: .4);
  final plates = k('plates', 'الصفائح ذات المجاري', 'بيها مجاري رفيعة: وجه للهيدروجين ووجه للهواء.', 'ماي ينحصر بيها أو تصدي.', Role.passage), skins = k('membranes', 'الغشاء', 'يمرر البروتون بس، وعليه بلاتين.', 'ينشف أو ينثقب: الهيدروجين يختلط بالهواء.', Role.heater), seals = k('gaskets', 'الجلدات', 'وحدة حوالين كل خلية.', 'تسرّب هيدروجين.', Role.seal);
  for (var i = 0; i < 12; i++) {
    final x = -66.0 + i * 12;
    plates.box(dark, p(x, 0), const V(4.6, 108, 78), axes: axes, cut: .4);
    if (i < 11) {
      skins.box(i.isEven ? white : lamp, p(x + 6, 0), const V(1.2, 104, 74), axes: axes, cut: 0);
      seals
        ..box(orange, p(x + 6, 53, 0), const V(5, 3, 78), axes: axes, cut: .4)
        ..box(orange, p(x + 6, -53, 0), const V(5, 3, 78), axes: axes, cut: .4)
        ..box(orange, p(x + 6, 0, 38), const V(5, 104, 2), axes: axes, cut: .4);
    }
  }
  // one cell shown open at the right end
  final open = k('open', 'خلية مفتوحة', 'هيچ شكل المجاري من داخل.', 'مجرى مسدود بماي متجمد.', Role.filter);
  open.box(grey, p(128, 0), const V(5, 108, 78), axes: axes, cut: .6);
  final way = <V>[];
  for (var i = 0; i < 9; i++) {
    final y = -40.0 + i * 10;
    way.addAll(i.isEven ? [p(131, y, -28), p(131, y, 28)] : [p(131, y, 28), p(131, y, -28)]);
  }
  open.pipe(blue, way, 2.2, sides: 6, smooth: false, lift: .2);
  k('bolts', 'براغي الشد', 'أعمدة طويلة وسبرنگات تعادل التمدد.', 'لا تلمسها: عيارها دقيق.', Role.spring);
  for (final y in const [-54.0, 54.0]) {
    for (final z in const [-41.0, 41.0]) {
      k['bolts']
        ..rod(steel, p(-104, y, z), p(100, y, z), 3, sides: 12)
        ..nut(steel, -100, -93, 7, at: p(0, y, z), axis: s)
        ..nut(steel, 93, 99, 7, at: p(0, y, z), axis: s);
    }
  }
  k('hydrogen', 'دخول الهيدروجين', 'من خزان 700 بار بعد منظّم.', 'أي تسريب: حساس الهيدروجين يفصل كل شي.', Role.move)
    ..rod(red, p(-92, 36, -18), p(-122, 36, -18), 7, sides: 24)
    ..nut(steel, -122, -112, 10, hole: 7, at: p(0, 36, -18), axis: s);
  k('air', 'دخول الهواء', 'ضاغط يدفعه بعد فلتر خاص.', 'فلتر مسدود: القوة تنزل.', Role.friction).rod(blue, p(-92, 36, 18), p(-126, 36, 18), 9, sides: 26);
  k('water', 'خروج الماي', 'الشي الوحيد اللي يطلع منها.', 'يتجمد بالشتا.', Role.sense)
    ..rod(alloy, p(-92, -38, 0), p(-120, -38, 0), 8, sides: 26)
    ..ball(blue, p(-128, -46, 0), 3.4, sides: 14)
    ..ball(blue, p(-131, -58, 2), 2.6, sides: 12)
    ..ball(blue, p(-129, -70, -2), 3, sides: 12);
  final sheet = k('board', 'لوحة قياس الخلايا', 'تقيس فولتية كل خلية: أقل من فولت واحد.', 'خلية وحدة تنزل فتفصل الكل.', Role.chip);
  k.circuit(sheet, p(0, 66), s, d * -1, 130, 40, chips: const [(-30, 0, 12), (26, 4, 9)], seed: 241);
  k('cables', 'الأسلاك البرتقالية', 'مئات الفولتات للموتور والبطارية.', 'العزل ينزل من ماي.', Role.wire)
    ..pipe(orange, [p(-78, 70, 20), p(-80, 90, 20), p(-104, 100, 20), p(-130, 96, 20)], 5.4, sides: 12, steps: 16)
    ..pipe(orange, [p(78, 70, 20), p(80, 90, 20), p(104, 100, 20), p(130, 96, 20)], 5.4, sides: 12, steps: 16);
  k.plug(p(20, 67, 20), V.up, on: 'board', wiring: 'شبكة السيارة وتغذية 12 فولت.', pins: 6, up: d, fall: s);
  for (final (id, x, y) in const [('ends', 0.0, -90.0), ('collectors', 0.0, -40.0), ('plates', 0.0, 0.0), ('gaskets', 0.0, 130.0), ('membranes', 0.0, 250.0), ('open', 60.0, 0.0), ('bolts', 0.0, -210.0), ('hydrogen', -60.0, 20.0), ('air', -60.0, 50.0), ('water', -60.0, -30.0), ('board', 0.0, 40.0 + 250), ('cables', 0.0, 290.0), ('plug', 0.0, 310.0), ('wires', 0.0, 310.0)]) {
    k[id].piece.away = p(x, y);
  }
  k
    ..way('gas', [p(-150, 36, -18), p(-92, 36, -18), p(0, 30, -18), p(60, 0, -18)])
    ..way('air', [p(-150, 36, 18), p(-92, 36, 18), p(0, 20, 18), p(0, -30, 10), p(-92, -38, 0), p(-128, -44, 0)]);
}
