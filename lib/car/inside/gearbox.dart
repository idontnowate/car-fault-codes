import 'dart:math' as math;

import 'stock.dart';
import 'work.dart';

/// What brings the power from the engine to the wheels.
final gearboxParts = [
  const Inside(
    'converter', 'محوّل العزم (الكونفيرتر)', _converter,
    works: 'المضخة تلف وية المحرك وترمي الزيت على التوربين فيلف وياها، مثل مروحة تدوّر مروحة. الموزّع بالوسط يزيد العزم أول الحركة. بالسرعة الثابتة الكلتش يقفل الاثنين سوية حتى ما يضيع بنزين.',
    checks: [
      'رجفة على 60 إلى 80 كم بسرعة ثابتة مثل المطبات الصغيرة: كلتش الكونفيرتر.',
      'راقب انزلاق الكلتش بجهاز الفحص: وهو مقفول لازم يقرب من صفر.',
      'ابدي بزيت الگير: لونه وريحته ونوعه.',
      'السيارة تطفي من توقف؟ الكلتش باقي مقفول.',
    ],
  ),
  const Inside(
    'gears', 'التروس والكلتشات', _gears,
    works: 'ترس بالوسط وتروس حواليه وترس جبير يلمهم. الكلتشات توقف واحد وتشغّل الثاني فتتغيّر النمرة بدون ما يوقف الدوران. الزيت المضغوط يكبس البستم والبستم يكبس الأقراص.',
    checks: [
      'المحرك يصعد دورانه والسيارة ما تمشي: الكلتشات تزحلق.',
      'الزيت لازم أحمر وصافي. أسود وريحة حرق يعني الأقراص خلصت.',
      'شوف المغناطيس بالكارتير: برادة ناعمة عادي، قطع يعني تروس.',
      'قارن نسبة النمرة المحسوبة بالحقيقية بجهاز الفحص.',
    ],
  ),
  const Inside(
    'dct', 'الكلتش المزدوج (DCT/DSG)', _dualClutch,
    works: 'كلتش للنمر الفردية وكلتش للزوجية، كل واحد على محور. وأنت بالثانية تكون الثالثة جاهزة، فالتبديل بس يفتح كلتش ويسد كلتش بأقل من عُشر الثانية.',
    checks: [
      'رجفة بالحركة أول شي: الكلتشات أو تعلّمها.',
      'النوع الجاف يحمى بالزحام، لا تمشي شوية شوية بيه.',
      'بعد أي تبديل ينراد تعلّم للكلتشات بجهاز الفحص.',
      'النوع المبلل زيته وفلتره كل 60 ألف كم تقريباً.',
    ],
  ),
  Inside(
    'shift_sol', 'صمام تبديل النمر', (k) => _gearValve(k, false),
    works: 'صمام مفتوح أو مسدود. الملف يرفع كرة فالزيت يعبر ويدفع صمام أجبر منه داخل الگير، فتتغيّر النمرة.',
    checks: const [
      'المقاومة غالباً 20 إلى 40 أوم والزيت دافي.',
      'شغّله من جهاز الفحص واسمع الطگة.',
      'زيت وسخ يعلّگه، بدّل الزيت والفلتر قبل ما تبدّل الگير.',
      'شيّك فيشة الگير الجبيرة، الزيت يصعد بيها.',
    ],
  ),
  Inside(
    'press_sol', 'صمام ضغط الگير', (k) => _gearValve(k, true),
    works: 'التيار يزيد فالمكوك يتحرك شوية شوية ويحدد الضغط اللي يكبس الكلتشات. ضغط زيادة يعني تبديل قوي، وناقص يعني زحلقة.',
    checks: const [
      'المقاومة واطية، غالباً 3 إلى 7 أوم.',
      'قارن التيار المطلوب بالحقيقي بجهاز الفحص.',
      'تبديل قوي أو طگة: افحص الزيت وهذا الصمام.',
      'بعد التبديل سوّي تعلّم للگير.',
    ],
  ),
  const Inside(
    'valve_body', 'جسم الصمامات (المخ الهيدروليكي)', _valveBody,
    works: 'متاهة من الممرات بيها صمامات تنزلق. الزيت يدخل منها ويطلع من الممر اللي يفتحه الصمام، فيشتغل الكلتش المطلوب. لوحة الأسلاك فوقه تشغّل الصمامات الكهربائية.',
    checks: [
      'مستوى الزيت والگير دافي حسب الدليل، نص لتر ناقص يفرق.',
      'اشتغل بمكان نظيف كلش، شعرة قماش تعلّگ صمام.',
      'الكرات الصغيرة لا تضيعها، كل وحدة إلها مكان.',
      'افحص الضغط بگيج قبل ما تحكم على الگير.',
    ],
  ),
  const Inside(
    'range_switch', 'مفتاح وضع الگير (P-R-N-D)', _rangeSwitch,
    works: 'ذراع الگير يلف محور، والمحور يحرّك ملامس على خطوط نحاس. كل وضع يوصّل خطوط مختلفة، فالكمبيوتر يعرف إنت بـP لو بـD، ومن هنا يسمح للسلف يشتغل.',
    checks: [
      'السيارة تشتغل بـN وما تشتغل بـP؟ هذا المفتاح أو عياره.',
      'لمبة الرجوع ما تشتغل؟ نفس القطعة بأغلب السيارات.',
      'شيّك فيشته من الزيت والماي، مكانه برّا الگير.',
      'بيه علامة عيار: خلي الگير على N وطابقها.',
    ],
  ),
  const Inside(
    'transfer', 'الترانسفير (الدبل)', _transfer,
    works: 'العزم يدخل من الگير ويروح للعجلات الخلفية دايماً. موتور صغير يكبس كلتش فيوصل العزم بالجنزير للعجلات الأمامية، بالنسبة اللي يريدها الكمبيوتر.',
    checks: [
      'التايرات الأربعة لازم نفس النوع ونفس التآكل، هذا أهم شي.',
      'بدّل زيته، أغلب الناس ينسوه.',
      'طگة وأنت تلف بمكان ضيق: الكلتش أو الزيت.',
      'اسمع الموتور يشتغل من تبدّل الوضع.',
    ],
  ),
  const Inside(
    'cvt', 'گير CVT', _cvt,
    works: 'بكرتين وحزام فولاذ. الزيت يقرّب نصين البكرة أو يبعزيت، فالحزام يصعد أو ينزل وتتغيّر النسبة بنعومة وبدون نمر.',
    checks: [
      'استعمل زيت الـCVT الأصلي بس، غيره يزحلق الحزام.',
      'صوت ونين يصعد وية السرعة: الحزام أو البيرنگات.',
      'لا تدعس قوي وهو بارد، ولا تسحب بيه حمل ثقيل.',
      'الزيت كل 40 إلى 60 ألف كم.',
    ],
  ),
  const Inside(
    'shift_lock', 'قفل عتلة الگير', _shiftLock,
    works: 'مسمار يقفل العتلة على P. من تدوس بريك الملف يسحب المسمار، فتگدر تحرّك العتلة. أمان حتى السيارة ما تمشي وحدها.',
    checks: [
      'العتلة ما تتحرك من P؟ شوف لمبة البريك الخلفية تشتغل لو لا.',
      'أكو فتحة صغيرة يم العتلة تفتح القفل بمفك وقت الطوارئ.',
      'مشروب انكب على العتلة أكثر سبب للتعليق.',
    ],
  ),
];

void _converter(Work k) {
  const s = V.front;
  k.axis = s;
  final fast = const Spin(V.zero, s, 1.5), slow = const Spin(V.zero, s, 1.25);
  double bow(double t) => math.sin(math.pi * t);
  k('cover', 'الغلاف الأمامي', 'مربوط بالمحرك ويلف وياه دايماً.', 'ينشق لحامه نادراً، فيطلع زيت.', Role.body, cut: 128, motion: fast)
    .turn(steel, const [(-52, 0), (-52, 62), (-44, 88), (-34, 95), (6, 96), (6, 93), (-33, 92), (-41, 86), (-48.6, 61), (-48.6, 0)], sides: 60, soft: 1);
  for (var i = 0; i < 6; i++) {
    final v = V.up.turned(s, i * math.pi / 3 + .4);
    k['cover'].rod(steel, v * 70 - s * 60, v * 70 - s * 49, 4);
  }
  k('lockup', 'كلتش القفل', 'ينكبس على الغلاف ويقفل المحرك وية الگير بدون زحلقة.', 'مادته تخلص فترجف السيارة على السرعة الثابتة.', Role.friction, cut: 128, motion: slow)
    ..turn(steel, const [(-44, 24), (-44, 80), (-41.6, 80), (-41.6, 60), (-38, 58), (-38, 24)], sides: 56, soft: .4)
    ..ring(paper, -46.2, -44, 58, 79, sides: 56, soft: .2);
  final damper = k('damper', 'سبرنگات التخميد', 'تبلع نبضات المحرك من يقفل الكلتش.', 'وحدة تنكسر فتسمع خشخشة وترجف.', Role.spring, motion: slow);
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4;
    damper.pipe(steel, [for (var j = 0; j <= 40; j++) () {
          final t = a + .08 + .62 * j / 40, v = V.up.turned(s, t), q = j / 40 * 2 * math.pi * 6;
          return v * (46 + 4.6 * math.cos(q)) + s * (-34 + 4.6 * math.sin(q));
        }()], 1, sides: 5, steps: 46);
  }
  k('turbine', 'التوربين', 'الزيت يضرب ريشه فيلف ويدوّر محور الگير.', 'ريشه يرتخي فيصير صوت ويضعف العزم.', Role.move, cut: 120, motion: slow)
    ..turn(alloy, const [(-26, 20), (-29, 50), (-24, 76), (-9, 90), (-8, 88), (-22, 74), (-26.6, 50), (-24, 20)], sides: 56, soft: .4)
    ..blades(alloy, V.zero, s, 34, 87, -20, -3, 23, sweep: -14, thick: .9, foot: (t) => -25 - 2.4 * bow(t) + 17 * t * t * t, top: (t) => -2.6 - 1.5 * bow(t), steps: 5)
    ..ring(alloy, -30, -12, 10, 20, soft: .6);
  k('impeller', 'المضخة', 'تلف وية المحرك وترمي الزيت لبرّا بقوة.', 'جلدتها أو جلبتها تتآكل فيسرّب الگير من قدام.', Role.passage, cut: 120, motion: fast)
    ..turn(gold, const [(6, 96), (14, 93), (29, 76), (34, 50), (31, 24), (58, 24), (58, 20), (28, 20), (31, 50), (26, 74), (12, 90), (6, 93)], sides: 56, soft: .5)
    ..blades(gold, V.zero, s, 34, 87, 3, 20, 25, sweep: 14, thick: .9, foot: (t) => 2.6 + 1.5 * bow(t), top: (t) => 30 + 2.4 * bow(t) - 17 * t * t * t, steps: 5);
  k('stator', 'الموزّع (الستيتر)', 'يعدل اتجاه الزيت الراجع فيزيد العزم أول الحركة.', 'يعلگ أو يفلت، فالسيارة تصير ثقيلة بالبداية أو بالسرعة.', Role.gear)
    ..ring(white, -7, 9, 24, 31, sides: 44, soft: .6)
    ..ring(white, -6, 8, 47, 50, sides: 48, soft: .4)
    ..blades(white, V.zero, s, 31, 47, -5, 7, 15, twist: 30, thick: 2.2, steps: 2);
  k('oneway', 'الكلتش الأحادي', 'يخلي الموزّع يلف لجهة وحدة بس.', 'بكراته تتكسر فيختفي عزم البداية.', Role.bearing)
    ..ring(steel, -7, 9, 20, 24, sides: 40, soft: .3)
    ..ring(steel, -7, 9, 12, 15, sides: 32, soft: .3);
  for (var i = 0; i < 10; i++) {
    final v = V.up.turned(s, i * math.pi / 5);
    k['oneway'].rod(lamp, v * 17.5 - s * 6.4, v * 17.5 + s * 8.4, 2.2, sides: 9);
  }
  k('shaft', 'محور الگير', 'ياخذ الدوران من التوربين للتروس.', 'سنه ينبري.', Role.contact, motion: slow)
    ..rod(steel, s * -36, s * 100, 9.4, sides: 22)
    ..gear(steel, s * 88, s, 11, 22, 20, deep: .14);
  k('needles', 'البيرنگات الإبرية', 'بين القطع حتى ما تحك ببعض.', 'تنكسر فتنزل برادة على كل الگير.', Role.pins, cut: 118)
    ..ring(gold, -11.4, -8, 12, 23, soft: .2)
    ..ring(gold, 10, 13.4, 12, 23, soft: .2);
  k.oring('seal', 50, 25.4, 2.4, name: 'جلدة الگير الأمامية', job: 'تمنع الزيت يطلع من يم المحرك.', trouble: 'تيبس فتشوف زيت أحمر بين المحرك والگير.', cut: 120);
  k.line(['cover', 'lockup', 'damper', 'turbine', 'needles', 'stator', 'impeller', 'seal'], gap: 16, stays: 'stator');
  k['oneway'].piece.away = V.up * 74;
  k['needles'].piece.away = V.up * 74 + s * 26;
  k['shaft'].piece.away = V.up * -120;
  final (_, u, w) = around(s);
  for (final a in [1.6, 2.4, 3.2]) {
    final v = u * math.cos(a) + w * math.sin(a);
    k.way('oil', [v * 40 + s * 8, v * 58 + s * 22, v * 78 + s * 16, v * 84, v * 76 - s * 14, v * 56 - s * 20, v * 40 - s * 8, v * 38, v * 40 + s * 8]);
  }
}

void _gears(Work k) {
  const s = V.front;
  k
    ..axis = s
    ..grain = .21;
  const sun = 19.0, small = 14.0;
  final fast = const Spin(V.zero, s, 1.2);
  k('shaft', 'محور الدخول', 'يجيب الدوران من الكونفيرتر.', 'سنه ينبري فالسيارة ما تمشي.', Role.bearing, motion: fast).rod(steel, s * -122, s * 22, 8, sides: 22);
  k['shaft'].gear(steel, s * -112, s, 10, 18, 18, deep: .14);
  k('drum', 'حوض الكلتش', 'يلف وية المحور ويشيل الأقراص الفولاذ.', 'مجاريه تنحفر فالكلتش يعلگ.', Role.body, cut: 132, motion: fast)
    ..turn(iron, const [(-94, 8.4), (-94, 60), (-28, 60), (-28, 56), (-89, 56), (-89, 16), (-70, 16), (-70, 8.4)], sides: 56, soft: .8)
    ..cog(iron, -86, -30, 62.4, 30, hole: 60, deep: 2.4);
  k('piston', 'البستم', 'ضغط الزيت يدفعه فيكبس الأقراص.', 'جلدته تيبس فالكلتش يزحلق وية البرودة.', Role.move, cut: 126, motion: const Slide(s, 3, speed: .7))
    ..turn(alloy, const [(-86, 17), (-86, 54), (-80, 54), (-74, 50), (-74, 42), (-80, 40), (-80, 17)], sides: 52, soft: .8)
    ..seal(-83, 54.6, 1.5, stuff: rubber, sides: 52)
    ..seal(-83, 17, 1.4, stuff: rubber);
  final springs = k('springs', 'سبرنگات الرجوع', 'ترجّع البستم فيفتح الكلتش.', 'تنكسر فالكلتش يحك ويحمى.', Role.spring);
  for (var i = 0; i < 12; i++) {
    final v = V.up.turned(s, i * math.pi / 6 + .2);
    springs.spring(steel, v * 28 - s * 79, v * 28 - s * 66, 3.4, .7, turns: 4);
  }
  springs.ring(steel, -66, -64, 18, 33, sides: 40, soft: .3);
  final plates = k('steels', 'الأقراص الفولاذ', 'مربوطة بالحوض من برّا.', 'يزرق لونها من الحرارة وتنعوج.', Role.contact, cut: 126);
  final discs = k('frictions', 'أقراص الاحتكاك', 'ورق خاص مبلل بالزيت يمسك وينقل العزم.', 'تخلص أو تحترق: زحلقة وريحة حرق وزيت أسود.', Role.friction, cut: 126);
  for (var i = 0; i < 5; i++) {
    plates.cog(steel, -73.0 + i * 8, -70.8 + i * 8, 56, 30, hole: 38, deep: 2);
    if (i < 4) discs.ring(paper, -69.6 + i * 8, -66.4 + i * 8, 33, 53.4, sides: 52, soft: .2);
  }
  k('snap', 'حلقة القفل', 'تمسك الأقراص داخل الحوض.', 'تطفر من مكانها فالنمرة تختفي.', Role.pins, cut: 140).ring(steel, -37, -34.6, 51, 57.4, sides: 52, soft: .3);
  k('hub', 'السرة', 'أقراص الاحتكاك مربوطة عليها وتدوّر الترس الشمسي.', 'سنونها تنحفر.', Role.magnet, cut: 126, motion: fast)
    .turn(gold, const [(-62, 28), (-62, 33), (-30, 33), (-26, 12), (-2, 12), (-2, 8.6), (-32, 8.6), (-35, 28)], sides: 44, soft: .6);
  k('sun', 'الترس الشمسي', 'بالوسط ويدوّر الصغار حواليه.', 'سن ينكسر فتسمع صوت بنمرة وحدة.', Role.gear, motion: fast).cog(gold, 6, 34, sun + 2, 24, hole: 8.4);
  final planets = k('planets', 'التروس الصغيرة', 'أربعة تلف حوالين الشمسي وداخل الجبير.', 'بيرنگاتها الإبرية تخلص فيطلع ونين.', Role.gear, motion: Spin(V.up.turned(s, .4) * (sun + small), s, -1.2 * sun / small));
  for (var i = 0; i < 4; i++) {
    final at = V.up.turned(s, .4 + i * math.pi / 2) * (sun + small);
    (i == 0 ? planets : k.more('planets', Spin(at, s, -1.2 * sun / small)))
      ..cog(steel, 7, 33, small + 1.6, 18, hole: 5.4, at: at, turn: .1)
      ..ring(dark, 6, 34, 4.2, 5.2, at: at, sides: 14, soft: 0);
  }
  k('carrier', 'حامل التروس', 'يشيل الصغار، ومنه يطلع الدوران للعجلات.', 'محاوره تنبري فتتفكك التروس.', Role.sense)
    ..ring(alloy, 0, 5, 14, 45, sides: 50, soft: .6)
    ..turn(alloy, const [(36, 0), (36, 43), (39, 43), (39, 12), (92, 12), (92, 0)], sides: 44, soft: .6)
    ..gear(steel, s * 82, s, 13.6, 20, 22, deep: .14);
  for (var i = 0; i < 4; i++) {
    final at = V.up.turned(s, .4 + i * math.pi / 2) * (sun + small);
    k['carrier'].rod(steel, at + s * 1, at + s * 41, 4);
  }
  k('ring', 'الترس الجبير', 'يلمهم من برّا وأسنانه لجوّا.', 'ينشق أو تنبري أسنانه.', Role.gear, cut: 134, motion: const Spin(V.zero, s, -1.2 * 19 / 47)).cog(iron, 7, 33, sun + small * 2, 60, hole: 58, inside: true, deep: 2.6);
  k('band', 'حزام البريك', 'يلف على الحوض ويوقفه لبعض النمر.', 'يخلص أو ينقطع فنمرة تختفي.', Role.seal)
    ..arc(steel, -66, -46, 64.6, 66.6, 40, 330, soft: .2)
    ..arc(paper, -66, -46, 63, 64.6, 42, 328, soft: .1);
  for (final (id, x, y, z) in const [
    ('shaft', -70.0, -84.0, 0.0), ('drum', -74.0, 0.0, 0.0), ('band', -74.0, 96.0, 0.0), ('piston', -34.0, 0.0, 0.0), ('springs', -14.0, 0.0, 0.0), ('steels', 10.0, 0.0, 0.0), ('frictions', 10.0, 100.0, 0.0), ('snap', 20.0, 0.0, 0.0), ('hub', 40.0, 0.0, 0.0), //
    ('ring', 60.0, 0.0, 0.0), ('sun', 60.0, 90.0, 0.0), ('planets', 96.0, 0.0, 0.0), ('carrier', 126.0, 0.0, 0.0),
  ]) {
    k[id].piece.away = V(x, y, z);
  }
  k.way('oil', const [V(-130, 12, 0), V(-100, 12, 0), V(-92, 14, 4), V(-88, 30, 6), V(-87, 44, 10), V(-87, 50, 14)]);
}

void _dualClutch(Work k) {
  const s = V.front;
  k
    ..axis = s
    ..grain = .21;
  final engine = const Spin(V.zero, s, 1.2), odd = const Spin(V.zero, s, 1.2), even = const Spin(V.zero, s, .9);
  k('drum', 'الحوض الخارجي', 'يلف وية المحرك دايماً.', 'مجاريه تنحفر فتسمع خشخشة.', Role.body, cut: 132, motion: engine)
    ..turn(iron, const [(-84, 10), (-84, 74), (-30, 74), (-30, 70.6), (-80, 70.6), (-80, 10)], sides: 60, soft: .8)
    ..ring(iron, -78, -34, 40.6, 43, sides: 52, soft: .4);
  final one = k('k1', 'الكلتش الأول (1-3-5-7)', 'أقراصه برّا، ويشتغل للنمر الفردية.', 'يحترق من الزحام والصعود البطيء.', Role.friction, cut: 128), two = k('k2', 'الكلتش الثاني (2-4-6-R)', 'أقراصه جوّا، ويشتغل للزوجية والرجوع.', 'يخلص فترجف السيارة بالثانية والرجوع.', Role.friction, cut: 128);
  for (var i = 0; i < 5; i++) {
    one.ring(steel, -72.0 + i * 8, -70.0 + i * 8, 48, 70, sides: 56, soft: .2);
    two.ring(steel, -72.0 + i * 8, -70.0 + i * 8, 22, 40, sides: 46, soft: .2);
    if (i == 4) continue;
    one.ring(paper, -69.0 + i * 8, -65.6 + i * 8, 45, 67, sides: 56, soft: .2);
    two.ring(copper, -69.0 + i * 8, -65.6 + i * 8, 19.4, 37.6, sides: 46, soft: .2);
  }
  k('piston1', 'بستم الكلتش الأول', 'الزيت يدفعه فيكبس الأقراص الخارجية.', 'جلدته تسرّب فالكلتش يزحلق.', Role.move, cut: 122, motion: const Slide(s, 2.4, speed: .6)).turn(alloy, const [(-79, 44), (-79, 69), (-75, 69), (-75, 48), (-76.6, 44)], sides: 56, soft: .4);
  k('piston2', 'بستم الكلتش الثاني', 'يكبس الأقراص الداخلية.', 'يعلگ من زيت وسخ.', Role.move, cut: 122, motion: const Slide(s, 2.4, speed: .6, late: .5)).turn(alloy, const [(-79, 13), (-79, 39), (-75, 39), (-75, 17), (-76.6, 13)], sides: 46, soft: .4);
  final springs = k('springs', 'سبرنگات الفتح', 'تبعد البستم حتى الكلتش يفتح.', 'تضعف فالكلتش يحك ويحمى.', Role.spring);
  for (var i = 0; i < 10; i++) {
    final v = V.up.turned(s, i * math.pi / 5);
    springs.spring(steel, v * 15.4 - s * 74, v * 15.4 - s * 60, 2.4, .5, turns: 5);
  }
  k('outer', 'المحور المجوّف', 'للنمر الزوجية، والمحور الثاني يمر بداخله.', 'جلبته تخلص فيطلع صوت.', Role.bearing, cut: 110, motion: even)
    ..ring(gold, -62, 34, 10, 13, sides: 28, soft: .3)
    ..turn(gold, const [(-40, 13), (-40, 19), (-34, 19), (-32, 13)], sides: 36, soft: .4);
  k['outer'].cog(gold, 2, 16, 27, 34, hole: 13, whole: true);
  k['outer'].cog(gold, 20, 32, 20, 26, hole: 13, whole: true);
  k('inner', 'المحور الداخلي', 'للنمر الفردية.', 'ينبري سنه.', Role.gear, motion: odd)
    ..rod(steel, s * -88, s * 104, 8.4, sides: 22)
    ..cog(steel, 40, 52, 15, 20, hole: 8.4)
    ..cog(steel, 62, 76, 31, 40, hole: 8.4)
    ..cog(steel, 84, 96, 24, 31, hole: 8.4);
  const low = V(0, -56, 0);
  final counter = const Spin(low, s, -.7);
  k('counter', 'محور الخروج', 'ياخذ الدوران من النمرة المختارة للعجلات.', 'بيرنگه يخلص فتسمع ونين يصعد وية السرعة.', Role.gear, motion: counter)
    ..rod(steel, low - s * 8, low + s * 108, 9, sides: 20)
    ..cog(alloy, 2, 16, 31, 40, hole: 9, at: low)
    ..cog(alloy, 20, 32, 38, 48, hole: 9, at: low)
    ..cog(alloy, 40, 52, 43, 54, hole: 9, at: low)
    ..cog(alloy, 62, 76, 27, 34, hole: 9, at: low)
    ..cog(alloy, 84, 96, 34, 43, hole: 9, at: low);
  k('sync', 'حلقات التوافق (السنكرون)', 'تساوي السرعة قبل ما تعشّق النمرة.', 'تخلص فتسمع حك بالتبديل.', Role.pins, motion: counter)
    ..ring(gold, 54, 57, 18, 26, at: low, soft: .3)
    ..ring(gold, 77, 80, 18, 24, at: low, soft: .3)
    ..ring(steel, 57.4, 61, 12, 25, at: low, soft: .4);
  k('fork', 'شوكة التبديل', 'تدفع الحلقة يمين أو يسار وتعشّق النمرة.', 'تنعوج أو تنبري فالنمرة تطفر.', Role.contact, motion: const Slide(s, 3, speed: .6))
    ..arc(iron, 57.6, 60.8, 25.4, 33, -150, 30, at: low, soft: .4)
    ..rod(steel, const V(4, -56, 52), const V(92, -56, 52), 4)
    ..box(iron, const V(59, -56, 42), const V(6, 8, 20), cut: 1);
  k('actuator', 'مشغّل الشوكات', 'زيت أو موتور يدفع الشوكة بأمر الكمبيوتر.', 'يعلگ فالگير يبقى بنمرة وحدة.', Role.coil)
    ..rod(dark, const V(94, -56, 52), const V(124, -56, 52), 12, sides: 24)
    ..rod(dark, const V(-22, -56, 52), const V(0, -56, 52), 10, sides: 24);
  k('sensor', 'حساسات السرعة والمكان', 'تقرا سرعة كل محور ومكان كل شوكة.', 'تلم برادة فتقرا غلط.', Role.sense)
    ..box(dark, const V(68, -40, 60), const V(16, 12, 8), cut: 1.4)
    ..box(dark, const V(26, 36, 0), const V(12, 18, 12), cut: 1.4);
  k.plug(const V(124, -56, 52), s, on: 'actuator', wiring: 'أسلاك الصمامات والحساسات كلها تروح لكمبيوتر الگير.', pins: 6);
  for (final (id, x, y, z) in const [('drum', -80.0, 0.0, 0.0), ('k1', -30.0, 0.0, 0.0), ('k2', -30.0, 100.0, 0.0), ('piston1', -56.0, 0.0, 0.0), ('piston2', -56.0, 100.0, 0.0), ('springs', -84.0, 100.0, 0.0), ('outer', 20.0, 66.0, 0.0), ('inner', 20.0, 0.0, 0.0), ('counter', 20.0, -60.0, 0.0), ('sync', 20.0, -60.0, 60.0), ('fork', 30.0, -70.0, 80.0), ('actuator', 40.0, -70.0, 80.0), ('sensor', 60.0, 10.0, 60.0), ('plug', 60.0, -70.0, 80.0), ('wires', 60.0, -70.0, 80.0)]) {
    k[id].piece.away = V(x, y, z);
  }
}

/// A small electric valve in the gearbox. With [pressure] it sets a pressure, else it opens or closes a way.
void _gearValve(Work k, bool pressure) {
  const s = Work.side;
  V p(double x, double y) => s * x + V.up * y;
  k('body', 'جسم الصمام', 'بيه مدخل الزيت ومخرج للكلتش ومخرج راجع.', 'ينخدش من برادة فيهرب الضغط.', Role.passage, cut: 122)
    ..turn(alloy, const [(-44, 0), (-44, 10), (-36, 10), (-36, 12), (-26, 12), (-26, 10), (-12, 10), (-12, 12), (-2, 12), (-2, 16), (6, 16), (6, 6.6), (-40, 6.6), (-40, 0)], soft: .5)
    ..holes(const [-31, -7], 12.1, 2.6, 6)
    ..holes(const [-19], 10.1, 2.6, 6);
  if (pressure) {
    k('spool', 'المكوك', 'يتحرك أجزاء من المليمتر ويوزن الضغط.', 'يعلگ من برادة الگير: تبديل قوي أو زحلقة.', Role.move, motion: const Slide(V.up, -4, speed: 1.1))
      ..disc(steel, -36, 8, 3, soft: .3)
      ..disc(steel, -35, -26, 6.3, soft: .4)
      ..disc(steel, -14, -5, 6.3, soft: .4);
    k('feedback', 'فتحة الموازنة', 'ثقب بگد راس الدبوس يرجّع شوية ضغط فيثبت الصمام.', 'ينسد فالضغط يطفر وتحس بضربة.', Role.sense, cut: 122).ring(gold, -24.6, -22, 6.6, 9.6, soft: .2);
  } else {
    k('ball', 'الكرة', 'تسد أو تفتح طريق الزيت.', 'تدخل بيناتها وبين المقعد برادة فما تسد.', Role.move, motion: const Slide(V.up, 3, speed: 1.1, hard: true))
      ..ball(lamp, V.up * -14, 4.6, sides: 18)
      ..disc(steel, -10, 8, 1.8);
    k('seat', 'المقعد', 'حافة مصقولة تنزل عليها الكرة.', 'تنخدش فالزيت يهرب.', Role.contact, cut: 122).turn(gold, const [(-22, 2.6), (-22, 6.6), (-14, 6.6), (-16.6, 2.6)], soft: .1);
  }
  k('screens', 'المصافي', 'شبكة رفيعة على فتحات الزيت.', 'تنسد من زيت قديم فالنمرة تتأخر.', Role.filter, cut: 122)
    ..ring(gold, -35, -27, 12.2, 12.9, soft: .1)
    ..ring(gold, -11, -3, 12.2, 12.9, soft: .1);
  k.oring('seal', -23, 10, 1.7, name: 'جلدة الوسط', job: 'تفصل ممر الدخول عن ممر الكلتش.', trouble: 'تتلف فالضغط يهرب ويزحلق الكلتش.', cut: 122);
  k.oring('seal2', -40, 10, 1.7, name: 'جلدة الراس', job: 'تسد آخر الصمام.', trouble: 'تيبس من الحرارة.', cut: 122);
  k.solenoid(8, 44, 17, moves: pressure ? 'يدفع المكوك حسب قوة التيار.' : 'يسحب الكرة فيفتح الطريق.', stroke: pressure ? -4 : 3, speed: 1.1, hard: !pressure);
  final cap = k('cap', 'الغلاف وأذن التثبيت', 'يحمي الملف ويثبت الصمام بجسم الصمامات.', 'يتشقق من حرارة الزيت.', Role.bearing, cut: 130)
    ..turn(dark, const [(7, 17.2), (7, 19), (46, 19), (48, 16), (48, 0), (45, 0), (45, 17.2)], soft: .7, sides: 40)
    ..box(steel, p(-25, 4), const V(26, 2.6, 14), axes: (s, V.up, Work.near), cut: .8);
  k.bolt(cap, p(-32, 5.4), V.up, 2.8, 16);
  k.plug(p(18, 36), s + V.up * .1, on: 'cap', wiring: 'سلكين داخل الگير مغمورين بالزيت، يوصلون للفيشة الجبيرة برّا.');
  final inner = pressure ? ['spool', 'feedback'] : ['ball', 'seat'];
  k.line(['body', inner.first, 'plunger', 'spring', 'core'], gap: 9, stays: inner.first);
  for (final (id, a, b) in [('coil', 46.0, 20.0), ('frame', -46.0, 20.0), ('cap', 0.0, 84.0), ('plug', 14.0, 84.0), ('wires', 14.0, 84.0), ('screens', 40.0, -20.0), ('seal', -40.0, -20.0), ('seal2', -40.0, -30.0), (inner.last, 40.0, -50.0)]) {
    k[id].piece.away = p(a, b);
  }
  k
    .way('oil', [p(-60, -31), p(-20, -31), p(-9, -31) + Work.near * 6, p(0, -21) + Work.near * 7, p(8, -9) + Work.near * 6, p(20, -7), p(60, -7)]);
}

void _valveBody(Work k) {
  const x = V.front, z = V.right;
  k('low', 'الجسم السفلي', 'ألمنيوم محفور بيه متاهة ممرات.', 'ينعوج أو تنخدش مجاريه فيهرب الزيت.', Role.body).box(alloy, const V(0, -12, 0), const V(170, 20, 104), cut: 2);
  final lanes = k('lanes', 'ممرات الزيت', 'كل ممر يروح لكلتش أو بستم.', 'تنسد بوسخ أو قطعة ورق من الگازگيت.', Role.passage), dice = math.Random(21);
  // a maze: straight pieces on a grid
  for (var i = 0; i < 9; i++) {
    for (var j = 0; j < 5; j++) {
      final a = V(-72 + i * 18.0, -1.7, -40 + j * 15.0);
      if (dice.nextDouble() < .72) lanes.box(amber, a + x * 7, const V(20, .7, 6), cut: 0, lift: .3);
      if (j < 4 && dice.nextDouble() < .6) lanes.box(amber, a + z * 7.5, const V(6, .7, 18), cut: 0, lift: .3);
    }
  }
  final balls = k('balls', 'الكرات', 'صمامات بسيطة تخلي الزيت يمشي باتجاه واحد.', 'تضيع أو تنحط بمكان غلط بالتصليح.', Role.contact);
  for (final (a, c) in const [(-54.0, -25.0), (-18.0, 5.0), (36.0, -10.0), (54.0, 20.0), (0.0, -40.0)]) {
    balls.ball(lamp, V(a, 1.4, c), 3.6, sides: 14);
  }
  k('gasket', 'الگازگيت', 'يسد بين الطبقات وكل فتحة بيه مقصودة.', 'يتمزق فتختلط الممرات.', Role.seal).box(paper, const V(0, 26, 0), const V(170, 1.2, 104), cut: 0);
  final plate = k('plate', 'الصفيحة الفاصلة', 'ثقوبها تحدد سرعة الزيت ونعومة التبديل.', 'ثقب يكبر من ضرب الكرة فالتبديل يصير قوي.', Role.filter)..box(steel, const V(0, 29, 0), const V(170, 1.8, 104), cut: .2);
  for (var i = 0; i < 34; i++) {
    final at = V(-76 + dice.nextDouble() * 152, 29.8, -44 + dice.nextDouble() * 88);
    plate.rod(dark, at, at + V.up * .4, 1.2 + dice.nextDouble() * 2, sides: 10, cut: 0);
  }
  k('high', 'الجسم العلوي', 'بيه مجاري الصمامات المنزلقة.', 'المجرى يتوسع من الاحتكاك فالضغط ينقص.', Role.bearing, cut: 1)
    ..box(alloy, const V(0, 58, -8), const V(170, 22, 88), cut: 2)
    ..box(alloy, const V(0, 49, 44), const V(170, 4, 18), cut: .8);
  final spools = k('spools', 'الصمامات المنزلقة', 'أعمدة بيها حزوز تفتح ممر وتسد ممر.', 'وحدة تعلگ فنمرة تتأخر أو تختفي. أشهر عطل بالگير.', Role.move, motion: const Slide(x, 7, speed: .8)), springs = k('springs', 'سبرنگات الصمامات', 'كل صمام إله سبرنگ بقوة محسوبة.', 'يضعف أو ينكسر فتوقيت التبديل يتغيّر.', Role.spring);
  for (final (i, a) in const [-62.0, -8.0, 46.0].indexed) {
    final at = V(a, 57, 44), m = i == 0 ? spools : k.more('spools', Slide(x, 7, speed: .8, late: i * .33));
    m.rod(steel, at - x * 18, at + x * 20, 2.2, sides: 12);
    for (final (from, to) in const [(-18.0, -10.0), (-4.0, 4.0), (12.0, 20.0)]) {
      m.rod(steel, at + x * from, at + x * to, 5.6, sides: 20);
    }
    springs
      ..spring(steel, at + x * 27, at + x * 40, 4, .8, turns: 5)
      ..rod(gold, at + x * 40, at + x * 45, 5.6, sides: 18);
  }
  final sols = k('sols', 'الصمامات الكهربائية', 'الكمبيوتر يفتحها ويسدها فتتحرك المنزلقة.', 'ملفها ينقطع أو تعلگ، ويطلع كودها برقمها.', Role.coil);
  for (var i = 0; i < 5; i++) {
    final at = V(-64 + i * 32.0, 69, -22);
    sols
      ..rod(steel, at, at + V.up * 22, 10, sides: 24)
      ..rod(dark, at + V.up * 22, at + V.up * 27, 8.6, sides: 24)
      ..box(gold, at + V.up * 28.6 + x * 3, const V(1.6, 4, .8), cut: 0)
      ..box(gold, at + V.up * 28.6 - x * 3, const V(1.6, 4, .8), cut: 0);
  }
  final sheet = k('board', 'لوحة الأسلاك', 'تجمع أسلاك الصمامات والحساسات بدل الواير العادي.', 'الزيت الحار ينقّع عزلها أو تنكسر تلامساتها.', Role.pins)..box(orange, const V(0, 102, -22), const V(158, 1.4, 34), cut: .3);
  for (var i = 0; i < 6; i++) {
    sheet.box(gold, V(0, 103, -34 + i * 4.8), const V(150, .3, 1.4), cut: 0, lift: .4);
  }
  k('press', 'حساس ضغط الزيت', 'يأكد إن الضغط وصل للكلتش.', 'يعلگ فالكمبيوتر يحسب الكلتش ما اشتغل.', Role.sense)
    ..rod(gold, const V(-70, 69, 22), const V(-70, 82, 22), 7, sides: 20)
    ..rod(dark, const V(-70, 82, 22), const V(-70, 90, 22), 5, sides: 18);
  k('temp', 'حساس حرارة الزيت', 'الحرارة تغيّر الضغط والتبديل.', 'يقرا غلط فالگير يبدّل قوي وهو بارد.', Role.heater)
    ..rod(gold, const V(-44, 69, 22), const V(-44, 78, 22), 4, sides: 16)
    ..ball(red, const V(-44, 80, 22), 4.4);
  k('filter', 'فلتر الگير', 'يصفي الزيت قبل المضخة.', 'ينسد من برادة الكلتشات فالضغط ينزل.', Role.friction)
    ..box(dark, const V(24, -34, 0), const V(100, 12, 70), cut: 4)
    ..rod(dark, const V(-10, -28, 20), const V(-10, -14, 20), 10, sides: 22);
  k.plug(const V(79, 104, -22), x, on: 'board', wiring: 'فيشة الگير الجبيرة: صمامات، حساسات، وتغذية.', pins: 8);
  for (final (id, y, c) in const [('filter', -44.0, 0.0), ('low', -24.0, 0.0), ('lanes', -24.0, 0.0), ('balls', -10.0, 0.0), ('gasket', 0.0, 0.0), ('plate', 12.0, 0.0), ('high', 22.0, 0.0), ('spools', 22.0, 56.0), ('springs', 22.0, 76.0), ('sols', 42.0, 0.0), ('press', 40.0, 0.0), ('temp', 40.0, 0.0), ('board', 66.0, 0.0), ('plug', 66.0, 0.0), ('wires', 66.0, 0.0)]) {
    k[id].piece.away = V(0, y, c);
  }
  k.way('oil', const [V(-80, -40, 0), V(-10, -34, 20), V(-10, -12, 20), V(-10, 0, 20), V(-54, 0, 5), V(-54, 26, 5), V(-62, 48, 40), V(-62, 57, 52), V(-40, 57, 52), V(-8, 57, 52), V(-8, 40, 50), V(40, 30, 54), V(100, 24, 54)]);
}

void _rangeSwitch(Work k) {
  const d = Work.near, s = Work.side;
  k.axis = d;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  final turn = const Sway(V.zero, d, -1.15, speed: .35);
  k('house', 'العلبة', 'مسدودة على محور الگير من برّا.', 'يدخلها ماي أو زيت فتصدي التلامسات.', Role.body, cut: 1)
    ..shape(dark, -14, -11, (t) => 52 + 4 * math.cos(2 * t), (_) => 9, sides: 70, whole: true)
    ..shape(dark, -11, 8, (t) => 52 + 4 * math.cos(2 * t), (t) => 48.6 + 4 * math.cos(2 * t), sides: 70, whole: true);
  for (final (x, y) in const [(-50.0, 40.0), (50.0, -40.0)]) {
    k['house'].box(dark, p(x, y, -10), const V(26, 16, 8), axes: (s, V.up, d), cut: 2);
    k.bolt(k['house'], p(x * 1.08, y * 1.06, -6), d, 3.2, 18);
  }
  final tracks = k('tracks', 'خطوط النحاس', 'كل وضع إله مجموعة خطوط توصّل سوية.', 'تنبري أو تتأكسد فيضيع الوضع والسلف ما يشتغل.', Role.pins)..ring(board, -10.8, -9, 10, 47, sides: 60, soft: .1);
  for (final (r, from, to) in const [(20.0, 30.0, 200.0), (27.0, 30.0, 70.0), (27.0, 110.0, 150.0), (34.0, 60.0, 120.0), (34.0, 160.0, 200.0), (41.0, 30.0, 100.0), (41.0, 140.0, 170.0)]) {
    tracks.arc(gold, -9, -8.4, r - 2.2, r + 2.2, from, to, soft: 0);
  }
  k('rotor', 'الدوّار', 'يلف وية عتلة الگير ويشيل الملامس.', 'يرتخي على المحور فالوضع يطلع غلط.', Role.move, motion: turn)
    ..ring(white, -7.4, 4, 7, 14, soft: .6)
    ..box(white, V.up.turned(d, .5) * 28 - d * 3, const V(13, 34, 4), axes: (d.cross(V.up.turned(d, .5)), V.up.turned(d, .5), d), cut: 1);
  final v = V.up.turned(d, .5);
  k('wipers', 'الملامس', 'نوابض نحاس تنزلق على الخطوط.', 'تضعف أو تحترق فتقطع على وضع واحد.', Role.contact, motion: turn);
  for (final r in const [20.0, 27.0, 34.0, 41.0]) {
    k['wipers'].pipe(copper, [v * r + d.cross(v) * -5 - d * 4.6, v * r + d.cross(v) * 2 - d * 5.4, v * r + d.cross(v) * 7 - d * 8], 1, sides: 6, steps: 8);
  }
  k('shaft', 'محور الگير', 'مربوط بالعتلة بسلك أو ذراع.', 'السلك يرتخي فالعيار يتغيّر.', Role.gear, motion: turn)
    ..rod(steel, d * -46, d * 16, 6.6, sides: 18)
    ..box(steel, v * -22 + d * 14, const V(12, 50, 4), axes: (d.cross(v), v, d), cut: 1.4)
    ..rod(steel, v * -42 + d * 14, v * -42 + d * 24, 3.4);
  k('comb', 'صفيحة الأوضاع', 'حزوزها تثبت كل وضع وتحس بيها بالعتلة.', 'حزوزها تنبري فالعتلة ترجع وحدها.', Role.friction, motion: turn)
    .shape(iron, -34, -30, (t) => 34 + 2.6 * math.cos(t * 26).abs(), (_) => 6.6, from: 60, to: 190, sides: 90);
  k('roller', 'البكرة والنابض', 'تنزل بالحزوز وتمسك الوضع.', 'ينكسر النابض فالگير ما يثبت.', Role.spring)
    ..rod(steel, p(-28, 34, -36), p(-28, 34, -28), 5, sides: 18)
    ..box(steel, p(-48, 48, -32), const V(44, 2, 8), axes: ((p(-20, -14)).unit, d.cross((p(-20, -14)).unit), d), cut: .4);
  k('cover', 'الغطاء', 'يسد العلبة وعليه علامة العيار.', 'لصقه ينفك فتدخل رطوبة.', Role.filter, cut: 1).shape(dark, 8, 11, (t) => 52 + 4 * math.cos(2 * t), (_) => 9, sides: 70, whole: true);
  final front = k['cover'];
  front.lid!.skins.addAll(front.piece.skins);
  front.piece.skins.clear();
  front.piece.of(orange).box(p(0, 54, 6), const V(5, 8, 3), axes: (s, V.up, d), cut: .5);
  k.oring('seal', -16, 11, 2, name: 'جلدة المحور', job: 'تمنع زيت الگير يدخل للعلبة.', cut: 60);
  k.plug(p(54, 12, -2), s, on: 'house', wiring: 'إشارات الأوضاع، سماح السلف، ولمبة الرجوع.', pins: 8);
  for (final (id, a, b, c) in const [('comb', -80.0, 20.0, -30.0), ('roller', -96.0, 40.0, -30.0), ('seal', -44.0, 0.0, -20.0), ('house', 0.0, 0.0, 0.0), ('tracks', 0.0, 0.0, 34.0), ('wipers', 56.0, -20.0, 60.0), ('rotor', 74.0, -10.0, 80.0), ('shaft', -70.0, -60.0, 0.0), ('cover', 0.0, 40.0, 60.0), ('plug', 40.0, 20.0, 0.0), ('wires', 40.0, 20.0, 0.0)]) {
    k[id].piece.away = p(a, b, c);
  }
}

void _transfer(Work k) {
  const s = V.front;
  k
    ..axis = s
    ..grain = .16;
  const low = V(0, -86, 0);
  final turn = const Spin(V.zero, s, 1), lower = const Spin(low, s, 1);
  k('shaft', 'المحور الرئيسي', 'من الگير للعجلات الخلفية مباشرة.', 'بيرنگه يخلص فتسمع ونين.', Role.gear, motion: turn)
    ..rod(steel, s * -96, s * 104, 11, sides: 24)
    ..gear(steel, s * -86, s, 13.4, 20, 22, deep: .14)
    ..turn(iron, const [(92, 11), (92, 30), (98, 30), (98, 0)], soft: .8);
  k('hub', 'سرة الكلتش', 'تلف وية المحور وتشيل نص الأقراص.', 'سنونها تنحفر.', Role.pins, cut: 124, motion: turn).turn(gold, const [(-22, 11), (-22, 28), (12, 28), (12, 24), (-16, 24), (-16, 11)], soft: .6, sides: 40);
  k('pack', 'أقراص الكلتش', 'من تنكبس ينتقل العزم للجنزير.', 'تحترق إذا التايرات مو نفس القياس.', Role.friction, cut: 124);
  for (var i = 0; i < 6; i++) {
    k['pack']
      ..ring(steel, -20.0 + i * 5, -18.4 + i * 5, 33, 48, sides: 46, soft: .2)
      ..ring(paper, -17.8 + i * 5, -15.8 + i * 5, 28.4, 45, sides: 46, soft: .2);
  }
  k('basket', 'حوض الكلتش', 'مربوط بالترس العلوي للجنزير.', 'ينشق من الحمل القوي.', Role.body, cut: 130, motion: turn).turn(iron, const [(-24, 48.4), (-24, 52), (18, 52), (18, 14), (14, 14), (14, 48.4)], soft: .6, sides: 52);
  for (final (id, at, name, motion) in [('sprocket', V.zero, 'الترس العلوي', turn), ('sprocket2', low, 'الترس السفلي', lower)]) {
    k(id, name, 'يعض على الجنزير.', 'أسنانه تصير حادة مثل الكوسج والجنزير يطفر.', Role.gear, motion: motion).cog(alloy, 22, 40, 31, 26, hole: 11.6, at: at);
  }
  final chain = k('chain', 'الجنزير', 'ينقل العزم للمحور الأمامي.', 'يتمدد فتسمع طگطگة أو طفرة من تدعس.', Role.contact);
  final way = <V>[];
  for (var i = 0; i <= 16; i++) {
    way.add(V.up.turned(s, -math.pi / 2 + math.pi * i / 16) * 29);
  }
  for (var i = 0; i <= 16; i++) {
    way.add(low + V.up.turned(s, math.pi / 2 + math.pi * i / 16) * 29);
  }
  way.add(way.first);
  final line = evenly(way, 56);
  for (var i = 0; i < line.length - 1; i++) {
    final a = line[i], b = line[i + 1], f = (b - a).unit, u = s.cross(f);
    for (final h in i.isEven ? const [25.0, 31.0, 37.0] : const [28.0, 34.0]) {
      chain.box(i.isEven ? steel : iron, V.mix(a, b, .5) + s * h, V((b - a).length * 1.4, 5.4, 2.4), axes: (f, u, s), cut: 0);
    }
    chain.rod(gold, a + s * 23.4, a + s * 38.6, 1.5, sides: 6, cut: 0);
  }
  k('front', 'المحور الأمامي', 'يوصّل العزم للعجلات الأمامية.', 'جلدته تسرّب زيت.', Role.bearing, motion: lower)
    ..rod(steel, low + s * -70, low + s * 52, 10.4, sides: 22)
    ..turn(iron, const [(-76, 0), (-76, 28), (-70, 28), (-70, 0)], at: low, soft: .8);
  k('ramp', 'قرص الكرات', 'الكرات تصعد على مجرى مايل فيكبس الكلتش بقوة هواي.', 'مجراه ينحفر فالكلتش ما يكبس زين.', Role.move, motion: const Sway(V.zero, s, .5, speed: .5))
    ..ring(steel, -40, -36, 12, 40, sides: 46, soft: .4)
    ..cog(steel, -46, -40, 44, 58, hole: 12);
  for (var i = 0; i < 5; i++) {
    k['ramp'].ball(lamp, V.up.turned(s, i * 2 * math.pi / 5) * 26 - s * 33.4, 3.4, sides: 12);
  }
  k('press', 'قرص الكبس', 'ينزلق ويضغط الأقراص.', 'يعلگ على سنونه.', Role.seal, cut: 124, motion: const Slide(s, 2, speed: .5)).ring(alloy, -30.6, -24.4, 13, 44, sides: 48, soft: .6);
  final at = const V(-43, 44, 40);
  k.motor(at + V.up * 34, V.up * -1, 13, 34, shaft: 30, turns: 'قرص الكرات', speed: 2, name: 'الموتور');
  k.worm(k['armature'], at - V.up * 2, at - V.up * 28, 5);
  k('sensor', 'حساس الوضع', 'يخبر الكمبيوتر شگد الكلتش مكبوس.', 'يقرا غلط فالدبل يشتغل وحده.', Role.sense)
    ..box(dark, const V(-43, 52, -14), const V(12, 14, 18), cut: 1.4)
    ..box(blue, const V(-43, 45.6, -14), const V(5, 3, 6), cut: .4);
  k('pump', 'مضخة الزيت', 'تزيّت الجنزير والبيرنگات.', 'تنسد مصفاتها فالجنزير يحمى.', Role.passage, motion: turn)
    ..ring(alloy, 52, 60, 24, 34, sides: 40, soft: .5)
    ..cog(gold, 53, 59, 23, 9, hole: 11.6);
  k.plug(at + V.up * 34 + s * 13 - V.up * 8, s, on: 'can', wiring: 'سلكين سميكين للموتور وثلاثة للحساس.', pins: 5, size: 1.2);
  for (final (id, x, y, z) in const [('shaft', 0.0, 84.0, 0.0), ('hub', -34.0, 0.0, 0.0), ('pack', -4.0, 0.0, 0.0), ('basket', 30.0, 0.0, 0.0), ('sprocket', 58.0, 0.0, 0.0), ('chain', 88.0, 0.0, 0.0), ('sprocket2', 58.0, 0.0, 0.0), ('front', -10.0, -44.0, 0.0), ('press', -52.0, 0.0, 0.0), ('ramp', -74.0, 0.0, 0.0), ('can', -84.0, 44.0, 0.0), ('sensor', -74.0, 34.0, -20.0), ('pump', 104.0, 0.0, 0.0), ('plug', -84.0, 44.0, 0.0), ('wires', -84.0, 44.0, 0.0)]) {
    k[id].piece.away = V(x, y, z);
  }
  k['armature'].piece.away = const V(-130, 44, 0);
}

void _cvt(Work k) {
  const s = V.front;
  const high = V(0, 44, 0), low = V(0, -44, 0);
  k.axis = s;
  final a = const Spin(high, s, 1.4), b = const Spin(low, s, .9);
  void half(String id, String name, String job, String trouble, V at, Motion motion, double side, double gap, {Role role = Role.friction}) {
    k(id, name, job, trouble, role, cut: 0, motion: motion).turn(steel, [(gap / 2 + 1, 9), (gap / 2 + 12, 41), (gap / 2 + 17, 41), (gap / 2 + 20, 20), (gap / 2 + 36, 18), (gap / 2 + 36, 9)], at: at, axis: s * side, sides: 56, soft: .6);
  }

  half('fixed1', 'نص البكرة الأولى الثابت', 'مربوط بمحور المحرك.', 'وجهه ينخدش من زحلقة الحزام.', high, a, -1, 9);
  half('moving1', 'النص المتحرك الأول', 'الزيت يقرّبه فالحزام يصعد وتزيد السرعة.', 'يعلگ فالسيارة تبقى على نسبة وحدة.', high, a, 1, 9, role: Role.move);
  half('fixed2', 'نص البكرة الثانية الثابت', 'مربوط بالعجلات.', 'ينخدش وجهه.', low, b, 1, 14);
  half('moving2', 'النص المتحرك الثاني', 'يبعد أو يقرب عكس الأول حتى الحزام يبقى مشدود.', 'ضغطه ينقص فالحزام يزحلق.', low, b, -1, 14, role: Role.move);
  k('shaft1', 'محور الدخول', 'يجي من المحرك.', 'بيرنگه يخلص فيطلع ونين.', Role.gear, motion: a)
    ..rod(steel, high - s * 78, high + s * 76, 8.6, sides: 22)
    ..gear(steel, high - s * 70, s, 10.4, 16, 18, deep: .14);
  k('shaft2', 'محور الخروج', 'يروح للعجلات.', 'نفس الشي، البيرنگ أول شي يخلص.', Role.gear, motion: b)
    ..rod(steel, low - s * 76, low + s * 78, 8.6, sides: 22)
    ..cog(steel, 56, 72, 20, 26, hole: 8.6, at: low);
  final belt = k('belt', 'قطع الحزام', 'مئات القطع الفولاذ تدفع وحدة الثانية وتنقل العزم.', 'تنبري أطرافها أو تنكسر، فالحزام يزحلق ويرجف.', Role.contact), bands = k('bands', 'الأشرطة الفولاذ', 'طبقات رفيعة مثل ورق تلم القطع سوية.', 'تنقطع طبقة منها فالحزام كله يروح.', Role.wire);
  const r1 = 31.0, r2 = 25.0;
  final way = <V>[];
  for (var i = 0; i <= 18; i++) {
    way.add(high + V.up.turned(s, -math.pi / 2 + math.pi * i / 18) * r1);
  }
  for (var i = 0; i <= 18; i++) {
    way.add(low + V.up.turned(s, math.pi / 2 + math.pi * i / 18) * r2);
  }
  way.add(way.first);
  final line = evenly(way, 116);
  for (var i = 0; i < line.length - 1; i++) {
    final p = line[i], f = (line[i + 1] - p).unit, u = s.cross(f);
    belt
      ..box(i.isEven ? gold : steel, p - u * 1.6, const V(2.3, 4, 13), axes: (f, u, s), cut: 0)
      ..box(i.isEven ? gold : steel, p + u * 3.4, const V(2.3, 3, 9), axes: (f, u, s), cut: 0);
  }
  for (final h in const [-4.2, 4.2]) {
    bands.pipe(blue, [for (var i = 0; i < line.length; i += 2) () {
          final p = line[i], f = (line[(i + 1) % (line.length - 1)] - p).unit;
          return p + s.cross(f) * 1.2 + s * h;
        }()], 1.1, sides: 5, steps: 84);
  }
  k('cylinder1', 'أسطوانة الزيت الأولى', 'ضغط يوصل 60 بار تقريباً يكبس البكرة.', 'جلدتها تتلف فالحزام يزحلق.', Role.passage, cut: 118, motion: a).turn(alloy, const [(42, 9), (42, 14), (24, 34), (24, 37), (52, 37), (52, 9)], at: high, sides: 46, soft: .6);
  k('cylinder2', 'أسطوانة الزيت الثانية', 'تبقي الحزام مشدود.', 'تسرّب من حلقتها.', Role.seal, cut: 118, motion: b).turn(alloy, const [(46, 9), (46, 14), (28, 34), (28, 37), (54, 37), (54, 9)], at: low, axis: s * -1, sides: 46, soft: .6);
  k.coiled(low - s * 30, low - s * 46, 24, 1.8, job: 'يبقي شد أول ما تشتغل السيارة قبل ضغط الزيت.', turns: 3);
  k('oil', 'رشاش الزيت', 'يبرّد الحزام ويزيّته.', 'ينسد فالحزام يحمى.', Role.filter)
    ..rod(copper, const V(-30, 2, -30), const V(30, 2, -30), 2.4)
    ..rod(copper, const V(0, 2, -30), const V(0, 2, -22), 1.6);
  k('sensor', 'حساسات السرعة', 'واحد لكل محور، وفرقهم هو النسبة.', 'واحد يخرب فالگير يدخل بوضع الطوارئ.', Role.sense)
    ..box(dark, high + const V(-62, 26, 0), const V(12, 20, 12), cut: 1.4)
    ..box(dark, low + const V(64, 34, 0), const V(12, 20, 12), cut: 1.4);
  for (final (id, x, y) in const [('fixed1', -50.0, 20.0), ('moving1', 50.0, 20.0), ('cylinder1', 76.0, 20.0), ('shaft1', 0.0, 84.0), ('fixed2', 50.0, -20.0), ('moving2', -50.0, -20.0), ('cylinder2', -84.0, -20.0), ('spring', -66.0, -20.0), ('shaft2', 0.0, -84.0), ('oil', 0.0, 0.0), ('sensor', 0.0, 40.0)]) {
    k[id].piece.away = V(x, y, 0);
  }
  k['belt'].piece.away = V.zero;
  k['bands'].piece.away = const V(0, 0, 0) + s * 24;
  k['oil'].piece.away = const V(0, 0, -30);
}

void _shiftLock(Work k) {
  const d = Work.near, s = Work.side;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  k('lever', 'العتلة', 'تختار بيها الوضع.', 'محورها يرتخي فتلعب.', Role.gear)
    ..rod(steel, p(0, -10), p(-14, 96), 4.4, sides: 16)
    ..ball(dark, p(-15.4, 106), 13, flat: 1.2, sides: 22)
    ..rod(steel, d * -26, d * 26, 5, sides: 18);
  k('button', 'زر العتلة', 'يرفع المسمار من الحز.', 'نابضه ينكسر فالزر يرتخي.', Role.contact, motion: Slide(s, 3, speed: .6)).rod(red, p(-31, 104), p(-26, 104), 4.4, sides: 16);
  k('gate', 'صفيحة الحزوز', 'بيها حز لكل وضع: P R N D.', 'حز الـP ينبري فالعتلة تفلت.', Role.friction)
    .plate(steel, [p(-56, 24, -8), p(56, 24, -8), p(56, 62, -8), p(40, 62, -8), p(38, 50, -8), p(18, 50, -8), p(16, 56, -8), p(4, 56, -8), p(2, 48, -8), p(-8, 48, -8), p(-10, 40, -8), p(-20, 40, -8), p(-22, 62, -8), p(-56, 62, -8)], d * 4);
  k('detent', 'مسمار الحز', 'يدخل بالحز ويثبت الوضع.', 'ينعوج فالعتلة تعلگ.', Role.bearing).rod(gold, p(-7, 44, -16), p(-7, 44, 12), 4, sides: 16);
  k('house', 'قاعدة العتلة', 'مربوطة بأرضية السيارة.', 'تنكسر أذنها فالعتلة تتحرك كلها.', Role.body)
    ..box(dark, p(0, -26), const V(124, 6, 70), axes: (s, V.up, d), cut: 1.6)
    ..box(dark, p(0, -6, -30), const V(124, 40, 5), axes: (s, V.up, d), cut: 1.2)
    ..box(dark, p(-59, -6), const V(5, 40, 60), axes: (s, V.up, d), cut: 1.2);
  k
    ..at = p(-54, 14, 14)
    ..axis = V.up;
  k('latch', 'لسان القفل', 'يمسك العتلة على P.', 'ينكسر فالقفل ما يشتغل، أو يعلگ من مشروب مكبوب.', Role.seal, motion: const Slide(V.up, 8, speed: .6, hard: true))
    ..box(orange, p(-46, 8, 10), const V(28, 7, 9), axes: (s, V.up, d), cut: 1.2)
    ..box(orange, p(-34, 14, 6), const V(6, 18, 9), axes: (s, V.up, d), cut: 1);
  k.solenoid(4, 34, 13, moves: 'ينسحب من تدوس بريك فيفك اللسان.', stroke: 3, speed: .6, foot: 6);
  k
    ..at = V.zero
    ..axis = V.up;
  k('sensor', 'مفتاح الـP', 'يخبر السيارة إن العتلة على P حتى المفتاح يطلع.', 'يخرب فالمفتاح ما يطلع من السويچ.', Role.sense)
    ..box(dark, p(50, 6, 12), const V(20, 14, 12), axes: (s, V.up, d), cut: 1.4)
    ..box(gold, p(42, 16, 12), const V(16, 1.2, 6), axes: (s, V.up, d), cut: .2);
  k('cable', 'سلك الگير', 'يوصّل حركة العتلة للگير.', 'يرتخي أو ينقطع راسه البلاستك.', Role.wire)
    ..pipe(dark, [p(4, -8, 14), p(40, -14, 16), p(90, -20, 8), p(130, -40, 0)], 4, sides: 12, steps: 18)
    ..ball(steel, p(2, -8, 14), 5);
  k('override', 'فتحة الطوارئ', 'تفتح القفل بمفك إذا الكهرباء مقطوعة.', 'محد يعرف مكانها، شوفها يم العتلة.', Role.filter).box(green, p(-46, 60, 22), const V(12, 4, 8), axes: (s, V.up, d), cut: .8);
  k.plug(p(-54, 34, 28), d, on: 'frame', wiring: 'سلك من مفتاح البريك وأرضي.', up: V.up, fall: V.up * -1);
  for (final (id, x, y, z) in const [
    ('lever', 0.0, 36.0, 0.0), ('button', -30.0, 36.0, 0.0), ('gate', 40.0, 0.0, -20.0), ('detent', 24.0, 24.0, 40.0), ('house', 0.0, -40.0, 0.0), ('latch', -50.0, -10.0, 20.0), ('frame', -70.0, 24.0, 0.0), ('coil', -100.0, 24.0, 0.0), ('plunger', -70.0, 2.0, 0.0), ('spring', -70.0, 10.0, 0.0), ('core', -70.0, 50.0, 0.0), //
    ('sensor', 34.0, 0.0, 20.0), ('cable', 40.0, -20.0, 20.0), ('override', -30.0, 44.0, 20.0), ('plug', -70.0, 24.0, 20.0), ('wires', -70.0, 24.0, 20.0),
  ]) {
    k[id].piece.away = p(x, y, z);
  }
}
