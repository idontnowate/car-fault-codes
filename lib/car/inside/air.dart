import 'dart:math' as math;

import 'stock.dart';
import 'work.dart';

/// Everything on the way of the air into the engine.
final airParts = [
  const Inside(
    'maf', 'حساس الهواء (MAF)', _maf,
    works: 'شريط رفيع يحمى بالكهرباء. الهواء يبرّده، وكلما زاد الهواء يحتاج تيار أكثر حتى يبقى حار. من هذا التيار الكمبيوتر يعرف وزن الهواء ويحسب البنزين.',
    checks: [
      'على السلانسيه غالباً 2 إلى 7 غرام بالثانية لمحرك 1.6 إلى 2.5 لتر، وتصعد وية الدعس.',
      'نظّفه بسبري MAF بس، ولا تلمس الشريط بإيدك.',
      'افصل فيشته: إذا السيارة تحسنت فالحساس يقرا غلط.',
      'شيّك الهوز اللي بعده: أي شق يدخّل هواء ما محسوب.',
    ],
  ),
  Inside(
    'map', 'حساس ضغط السحب (MAP)', (k) => _pressureBox(k, false),
    works: 'رقاقة سيليكون بيها غرفة مفرّغة من الهواء. ضغط السحب يحني غشاها، فتتغيّر مقاوماتها، والشريحة تطلعها جهد من صفر إلى 5 فولت.',
    checks: const [
      'والسويچ مفتوح بدون تشغيل: لازم يقرا الضغط الجوي، حوالي 100 كيلو باسكال.',
      'على السلانسيه ينزل غالباً إلى 30 أو 45 كيلو باسكال.',
      'شيّك هوزه وفتحته: زيت أو كربون يسدها.',
    ],
  ),
  Inside(
    'boost', 'حساس ضغط التيربو (البوست)', (k) => _pressureBox(k, false),
    works: 'نفس حساس ضغط السحب بس مداه أعلى. يقيس شگد التيربو كبس الهواء، ومنه الكمبيوتر يفتح الويستگيت أو يسدها.',
    checks: const [
      'والمحرك طافي: يقرا الضغط الجوي، حوالي 100 كيلو باسكال.',
      'بالدعسة القوية يصعد غالباً إلى 150 أو 250 كيلو باسكال.',
      'افحص هوزات الهواء بين التيربو والمحرك قبله: هوز طالع من مكانه يطلّع نفس الكود.',
      'زيت بفتحته يبطّي قراءته، نظّفه بسبري.',
    ],
  ),
  Inside(
    'baro', 'حساس الضغط الجوي', (k) => _pressureBox(k, false),
    works: 'يقيس ضغط الجو حتى الكمبيوتر يعرف ارتفاع المكان. فوق الجبل الهواء أخف فيحتاج بنزين أقل. غالباً يكون داخل كمبيوتر المحرك نفسه.',
    checks: const [
      'على مستوى البحر: حوالي 101 كيلو باسكال، وكل ألف متر ينقص 11 تقريباً.',
      'قارنه وية حساس ضغط السحب والمحرك طافي: لازم يتقاربون.',
      'إذا هو داخل الكمبيوتر ما ينبدل وحده. شوف الفيوز والأرضي أول.',
    ],
  ),
  Inside(
    'dp', 'حساس فرق الضغط', (k) => _pressureBox(k, true),
    works: 'هوزين يوصلون لجهتين من نفس الغشاء. إذا الضغط تساوى الغشاء عدل، وإذا وحدة زادت ينحني. فرق الضغط يبيّن الانسداد.',
    checks: const [
      'والمحرك طافي لازم يقرا صفر تقريباً.',
      'فلتر ديزل نظيف: فرق قليل على السلانسيه. يصعد كلش؟ الفلتر مسدود.',
      'فك الهوزين وانفخ بيهن: الماي والسخام يسدونهن.',
      'انتبه لا تعكس الهوزين.',
    ],
  ),
  Inside(
    'iat', 'حساس حرارة الهواء', (k) => temperature(k, air: true),
    works: 'حبة صغيرة مقاومتها تنزل كلما حمت. الكمبيوتر يقيس الجهد عليها ويعرف حرارة الهواء، لأن الهواء البارد بيه أوكسجين أكثر ويريد بنزين أكثر.',
    checks: const [
      'المقاومة غالباً 2 إلى 3 كيلو أوم على 20 درجة، وتنزل من تحمى.',
      'والسيارة باردة من الليل: قراءته لازم تساوي حرارة الجو.',
      'سالب 40 يعني الدائرة مقطوعة، و140 يعني تماس.',
    ],
  ),
  const Inside(
    'throttle', 'الثروتل الكهربائي', _throttle,
    works: 'ماكو سلك من الدواسة. الكمبيوتر يشغّل الموتور، والتروس تفتح البوابة بالقدر المطلوب، وحساسين يأكدون مكانها. إذا انقطعت الكهرباء السبرنگ يرجعها على فتحة صغيرة.',
    checks: [
      'نظّف الكربون عن حافة البوابة بسبري ثروتل، وبعدها سوّي تعلّم للسلانسيه.',
      'لا تدفع البوابة بإيدك والسويچ مفتوح، تروسها بلاستك.',
      'الحساسين عكس بعض: واحد يصعد والثاني ينزل، ومجموعهم ثابت تقريباً 5 فولت.',
      'صوت تكتكة من الثروتل يعني سن مكسور.',
    ],
  ),
  const Inside(
    'idle_valve', 'صمام السلانسيه', _idleValve,
    works: 'موتور خطوات يدوّر المغناطيس، والسن يحوّل الدوران لحركة داخل وخارج. راس المخروط يكبّر أو يصغّر فتحة الهواء، فيثبت السلانسيه.',
    checks: [
      'السلانسيه يلعب أو السيارة تطفي بالإشارة: ابدي بتنظيفه من الكربون.',
      'مقاومة كل ملف غالباً 40 إلى 80 أوم، والملفين متساويين.',
      'لا تدفع راسه بإيدك، السن مالته ينكسر.',
    ],
  ),
  const Inside(
    'pedal', 'دواسة البنزين الكهربائية', _pedal,
    works: 'ذراع الدواسة يدوّر مغناطيس قدام شريحتين. كل شريحة تطلع جهد يصعد وية الدعس، والكمبيوتر يقارن الاثنين حتى يتأكد إنك فعلاً دعست.',
    checks: [
      'إشارة وحدة غالباً ضعف الثانية بكل المشوار.',
      'ادعس على مهلك وراقب بجهاز الفحص: لازم تصعد بنعومة وبدون طفرات.',
      'شيل الدوشمة من تحتها، هواي مرات هي السبب.',
    ],
  ),
  const Inside(
    'intake_flaps', 'بوابات مجمّع السحب', _intakeFlaps,
    works: 'بوابة صغيرة بكل مجرى. بالسرعة الواطية تسد نص المجرى حتى الهواء يدخل يفتر ويختلط زين، وبالسرعة العالية تفتح كلها.',
    checks: [
      'حرّك العمود بإيدك: لازم يمشي بنعومة ويرجع وحده.',
      'صوت طگطگة من مجمّع السحب يعني بوابة ارتخت. لا تأجلها، ممكن تدخل للسلندر.',
      'الكربون أكثر سبب للتعليق، خصوصاً بالديزل.',
    ],
  ),
  const Inside(
    'air_filter', 'فلتر الهواء ومجراه', _airFilter,
    works: 'الهواء يدخل من الخرطوم، يعبر الورق المطوي ويخلي التراب، وبعدها يمر على حساس الهواء ويروح للثروتل. كل وصلة بعد الحساس لازم تكون محكمة.',
    checks: [
      'طلّع الفلتر وشوفه گبال الضوء: ما يعبر ضوء يعني خلص.',
      'بجونا المغبر بدّله كل 10 آلاف كم تقريباً.',
      'رش ماي خفيف على الهوز والمحرك شغّال: إذا تغيّر الصوت فأكو شق.',
    ],
  ),
  const Inside(
    'turbo', 'التيربو', _turbo,
    works: 'غاز العادم يدوّر الدولاب الحار أكثر من 100 ألف دورة بالدقيقة. الدولاب الثاني على نفس المحور يعصر الهواء للمحرك. المحور يعوم على فلم زيت.',
    checks: [
      'حرّك المحور: شوية يمين يسار عادي، داخل وخارج لازم صفر تقريباً.',
      'صفير قوي أو دخان أزرق: بيرنگ أو جلد التيربو.',
      'ضعف بالعزم بدون دخان: شيّك الهوزات أول شي، ينشقن أكثر من التيربو نفسه.',
      'لا تطفي السيارة مباشرة بعد سياقة قوية، خليها دقيقة.',
    ],
  ),
  const Inside(
    'wastegate', 'الويستگيت وصمامه', _wastegate,
    works: 'الصمام الكهربائي يوزّن الفاكيوم أو الضغط على الحجاب. الحجاب يسحب العمود ويفتح بوابة يهرب منها العادم، فضغط التيربو ما يزيد.',
    checks: [
      'اسحب فاكيوم بمضخة يد: العمود لازم يتحرك ويبقى بمكانه.',
      'شيّك الهوزات الرفيعة، ينشقن من الحرارة.',
      'مقاومة الصمام غالباً 15 إلى 30 أوم.',
    ],
  ),
];

void _maf(Work k) {
  const r = Work.side;
  k.axis = r;
  k('tube', 'مجرى الهواء', 'قياسه محسوب، لأن الكمبيوتر يضرب السرعة بمساحته.', 'ينشق أو ينعوج فتطلع القراءة غلط.', Role.passage, cut: 142).ring(dark, -52, 52, 34, 37.4, soft: 1, sides: 52);
  final mesh = k('mesh', 'شبكة التعديل', 'ترتب الهواء حتى يمر عدل على الحساس.', 'تتجمع عليها أوراق وتراب فتقلل الهواء.', Role.filter)..ring(steel, -50, -44, 31.6, 34, soft: .3, sides: 48);
  for (var i = -5; i <= 5; i++) {
    final w = math.sqrt(32.0 * 32 - i * i * 33);
    mesh
      ..box(steel, r * -47 + V.up * (i * 5.75), V(1.2, .8, w * 2), axes: (r, V.up, Work.near), cut: 0)
      ..box(steel, r * -47 + Work.near * (i * 5.75), V(1.2, w * 2, .8), axes: (r, V.up, Work.near), cut: 0);
  }
  k('probe', 'لسان القياس', 'ياخذ عيّنة من الهواء بمجرى جانبي ويخلي التراب يروح عدل.', 'تتجمع بيه بقع زيت من فلتر مزيّت.', Role.passage, cut: 1)
    ..box(dark, V.up * 12 - Work.near * 4, const V(24, 44, 2), axes: (r, V.up, Work.near), cut: .6)
    ..box(dark, V.up * -9.4 + Work.near * 1, const V(24, 2, 10), axes: (r, V.up, Work.near), cut: .5)
    ..box(dark, V.up * 33 + Work.near * 1, const V(24, 2, 10), axes: (r, V.up, Work.near), cut: .5)
    ..box(dark, r * 11 + V.up * 16 + Work.near * 1, const V(2, 34, 10), axes: (r, V.up, Work.near), cut: .5)
    ..box(dark, r * -11 + V.up * 22 + Work.near * 1, const V(2, 22, 10), axes: (r, V.up, Work.near), cut: .5)
    ..box(dark, V.up * 12 + Work.near * 6, const V(24, 44, 1.6), axes: (r, V.up, Work.near), cut: .5, gone: true);
  k('film', 'الشريط الحار', 'أرفع من الشعرة. يحمى والهواء يبرّده، وهذا هو القياس.', 'يغطيه تراب أو زيت فيقرا هواء أقل، والمحرك يضعف.', Role.sense)
    ..box(board, V.up * 8 - Work.near * 2.4, const V(12, 20, 1), axes: (r, V.up, Work.near), cut: .2)
    ..box(white, V.up * 3 - Work.near * 1.6, const V(8, 6, .7), axes: (r, V.up, Work.near), cut: .1, lift: .3);
  for (var i = 0; i < 5; i++) {
    k['film'].box(i == 2 ? orange : gold, r * (-2.4 + i * 1.2) + V.up * 3 - Work.near * 1.1, const V(.5, 4.6, .3), axes: (r, V.up, Work.near), cut: 0, lift: .6);
  }
  k('temp', 'حساس حرارة الهواء', 'حبة صغيرة تقيس حرارة الهواء الداخل.', 'تنكسر رجلها، فتقرا سالب 40.', Role.sense)
    ..ball(red, r * -17 + V.up * 12, 2.2)
    ..rod(steel, r * -17 + V.up * 13 - Work.near * .8, r * -14 + V.up * 32 - Work.near * .8, .5)
    ..rod(steel, r * -17 + V.up * 13 + Work.near * .8, r * -14 + V.up * 32 + Work.near * .8, .5);
  k.circuit(k('board', 'اللوحة', 'تتحكم بتسخين الشريط وتطلع إشارة للكمبيوتر.', 'رطوبة أو اهتزاز يكسر لحامها، فالإشارة تقطع.', Role.chip), V.up * 47, r, Work.near * -1, 34, 20, chips: const [(-6, 0, 8), (9, 2, 5)], seed: 11);
  k('box', 'علبة اللوحة', 'تحمي اللوحة وتثبت الحساس بالمجرى.', 'غطاها ينفك فتدخل رطوبة.', Role.body, cut: 1).crate(dark, V.up * 48, const V(44, 18, 28), 2, gone: const [V.up, V.right], axes: (r, V.up, Work.near));
  k.oring('seal', 37, 11, 1.7, name: 'جلدة الحساس', job: 'تمنع هواء ما محسوب يدخل من يمه.', cut: 0, axis: V.up, at: V.zero);
  k.plug(r * 22 + V.up * 48, r + V.up * .1, on: 'box', wiring: '12 فولت، أرضي، إشارة الهواء، 5 فولت، وإشارة الحرارة.', pins: 5, size: .9);
  for (final (id, x, y, z) in const [('tube', 0.0, -52.0, 0.0), ('mesh', -46.0, -52.0, 0.0), ('probe', 0.0, 0.0, 0.0), ('film', 34.0, 0.0, 26.0), ('temp', -36.0, 0.0, 10.0), ('seal', 0.0, 12.0, 0.0), ('box', 0.0, 22.0, 0.0), ('board', 0.0, 54.0, 0.0), ('plug', 24.0, 22.0, 0.0), ('wires', 24.0, 22.0, 0.0)]) {
    k[id].piece.away = r * x + V.up * y + Work.near * z;
  }
  k
    ..way('air', [r * -90 + V.up * -8, r * -50 + V.up * -8, r * 0 + V.up * -18, r * 50 + V.up * -8, r * 90 + V.up * -8])
    ..way('air', [r * -90 + V.up * 8, r * -40 + V.up * 8, r * -14 + V.up * 4 + Work.near * 2, r * 4 + V.up * 4 + Work.near * 2, r * 9 + V.up * -4 + Work.near * 8, r * 40 + V.up * 4 + Work.near * 10, r * 90 + V.up * 8]);
}

/// A sensor for the pressure of air, on one side of its chip or on [two].
void _pressureBox(Work k, bool two) {
  const x = V.front, z = V.right;
  final box = k('box', 'علبة الحساس', 'تحمي الشريحة، وبيها أذن التثبيت.', 'تتشقق فيدخل هواء والقراءة تنحرف.', Role.body, cut: 1)
    ..crate(dark, const V(0, 12, 0), const V(56, 22, 34), 2.4, gone: const [V.up, V.right])
    ..box(dark, const V(-38, 3, 0), const V(24, 5, 18), cut: 2)
    ..rod(gold, const V(-40, 0, 0), const V(-40, 6.4, 0), 5);
  k.bolt(box, const V(-40, 6.4, 0), V.up, 3.2, 18);
  if (two) {
    for (final (id, at, name, stuff) in const [('port_a', -12.0, 'فتحة الضغط العالي', red), ('port_b', 12.0, 'فتحة الضغط الواطي', blue)]) {
      k(id, name, 'هوز يجيب الضغط من قبل أو بعد الفلتر.', 'تنسد بسخام أو ماي مجمّد، فالحساس يقرا غلط.', Role.passage, cut: 112)
        ..turn(dark, const [(-26, 1.8), (-26, 4), (-22, 5.2), (-20, 4), (0, 4), (0, 1.8)], at: V(at, 1, 0), axis: V.up, soft: .3)
        ..ring(rubber, -44, -10, 5.2, 7.6, at: V(at, 1, 0), axis: V.up, soft: .5)
        ..ring(stuff, -16, -12, 7.6, 8.2, at: V(at, 1, 0), axis: V.up, soft: .1);
    }
  } else {
    k('port_a', 'فتحة الضغط', 'توصل ضغط مجمّع السحب للشريحة.', 'تنسد بالزيت والكربون فالقراءة تتأخر.', Role.passage, cut: 116).turn(dark, const [(-26, 3), (-26, 8), (0, 8), (0, 3)], at: const V(0, 1, 0), axis: V.up, soft: .8);
    k.oring('seal', -14, 8.4, 1.8, name: 'جلدة الفتحة', job: 'تسد الحساس بمجمّع السحب.', trouble: 'تتشقق فيدخل هواء زايد والسلانسيه يلعب.', cut: 116, at: V.zero, axis: V.up);
    k('temp', 'حبة الحرارة', 'بعض الأنواع تقيس حرارة الهواء هم من نفس القطعة.', 'توسخ بالزيت فتقرا متأخر.', Role.sense)
      ..ball(red, const V(0, -32, 0), 2.4)
      ..rod(steel, const V(-1, -30, 0), const V(-1, 2, 0), .5)
      ..rod(steel, const V(1, -30, 0), const V(1, 2, 0), .5);
  }
  k('base', 'قاعدة الشريحة', 'سيراميك تنلصق عليه الشريحة، وبيه فتحة الضغط.', 'لصقها ينفك من الاهتزاز.', Role.body)
    ..box(white, const V(0, 4.4, 0), const V(40, 1.8, 24), cut: .3)
    ..box(gold, const V(-15, 5.5, 8), const V(6, .3, 3), cut: 0, lift: .3)
    ..box(gold, const V(-15, 5.5, -8), const V(6, .3, 3), cut: 0, lift: .3);
  final die = k('die', 'رقاقة السيليكون', two ? 'غشا رفيع بيناتهن: ينحني للجهة الأضعف.' : 'غشا أرفع من الشعرة فوق غرفة مفرّغة. الضغط يحنيه.', 'يتلف من ضغط زايد أو بنزين واصل إله.', Role.sense)
    ..box(blue, const V(0, 7.2, 0), const V(11, 3.4, 11), cut: .4)
    ..box(steel, const V(0, 9.2, 0), const V(7, .5, 7), cut: .1, lift: .4);
  for (final (a, b) in const [(-2.4, 0.0), (2.4, 0.0), (0.0, -2.4), (0.0, 2.4)]) {
    die.box(amber, V(a, 9.6, b), const V(1.4, .3, .8), cut: 0, lift: .7);
  }
  final threads = k('threads', 'أسلاك الذهب', 'أرفع من الشعرة، توصّل الشريحة باللوحة.', 'وحدة تنفك فالحساس يموت.', Role.contact);
  for (var i = 0; i < 4; i++) {
    final c = -4.0 + i * 2.6;
    threads.pipe(gold, [V(5, 9.2, c), V(8, 11.6, c), V(12, 6, c * 1.4)], .28, sides: 5, steps: 7);
  }
  k.chip(k('asic', 'شريحة الحساب', 'تكبّر الإشارة وتصحّحها وية الحرارة.', 'تتلف من كهرباء زايدة أو رطوبة.', Role.chip), const V(15, 5.4, 0), x, z * -1, 6);
  k('gel', 'جل الحماية', 'مادة شفافة تغطي الشريحة وتحميها من الرطوبة والبنزين.', 'يتلوث بزيت فتبطأ القراءة.', Role.seal).box(amber, const V(-15, 6.4, 0), const V(6, 1.6, 14), cut: .5);
  k.plug(const V(28, 12, 0), V.front, on: 'box', wiring: '5 فولت، أرضي، وإشارة الضغط${two ? '' : '، ومرات سلك رابع للحرارة'}.', pins: two ? 3 : 4, size: .9);
  k.line(['base', 'die', 'threads', 'asic', 'gel'], along: V.up, gap: 9, stays: 'die');
  k['box'].piece.away = const V(0, -8, 0) + z * -10;
  for (final id in ['port_a', 'port_b', 'seal', 'temp']) {
    if (k.has(id)) k[id].piece.away = V(id == 'temp' ? 26 : 0, id == 'seal' ? -34 : -26, 0);
  }
  k['base'].piece.away = const V(0, 18, 0);
  for (final (id, y) in const [('die', 28.0), ('threads', 38.0), ('asic', 28.0), ('gel', 28.0)]) {
    k[id].piece.away = V(id == 'asic' ? 12 : (id == 'gel' ? -12 : 0), y, 0);
  }
  k['plug'].piece.away = const V(16, 0, 0);
  k['wires'].piece.away = const V(16, 0, 0);
  k.way(two ? 'exhaust' : 'air', two ? const [V(-12, -56, 0), V(-12, -20, 0), V(-12, 3, 0), V(-3, 4, 0), V(0, 7, 0)] : const [V(0, -60, 0), V(0, -26, 0), V(0, 0, 0), V(0, 7, 0)]);
}

/// A small resistor that knows how warm it is: in a cage for [air], or in a closed tip for liquids.
void temperature(Work k, {required bool air, String what = 'السائل', String flow = 'water'}) {
  if (air) {
    final cage = k('cage', 'القفص', 'يحمي الحبة ويخلي الهواء يمر عليها.', 'يتكسر أو يوسخ فتبطأ القراءة.', Role.filter)
      ..ring(dark, 18, 22, 5.4, 9, soft: .5)
      ..disc(dark, -9, -6, 8, soft: .8);
    for (var i = 0; i < 5; i++) {
      final a = i * 2 * math.pi / 5 + 1.6;
      cage.rod(dark, V(7.2 * math.cos(a), -7, 7.2 * math.sin(a)), V(7.2 * math.cos(a), 19, 7.2 * math.sin(a)), 1.1, sides: 8);
    }
    k('body', 'جسم الحساس', 'يركب بمجرى الهواء بربع لفة أو سن.', 'يتشقق فيدخل هواء ما محسوب.', Role.body, cut: 118)
      ..turn(dark, const [(22, 5), (22, 10), (34, 10), (34, 14), (40, 14), (40, 10), (56, 10), (56, 0), (52, 0), (52, 6), (26, 6), (26, 5)], soft: .6)
      ..nut(dark, 40, 47, 14.4, hole: 6);
    k.oring('seal', 30, 10.6, 1.8, name: 'جلدة السد', job: 'تمنع الهواء يدخل من يم الحساس.', cut: 118);
  } else {
    k('tip', 'الراس النحاس', 'ينقل حرارة $what للحبة بسرعة.', 'تتجمع عليه ترسبات فالقراءة تتأخر.', Role.passage, cut: 116).turn(gold, const [(-12, 0), (-11, 4.6), (-9, 6), (16, 6), (16, 4.4), (-6, 4.4), (-8, 0)], soft: .4);
    k.screwed(16, 30, 9, 4.6, name: 'الجسم المسنّن', job: 'ينفتل بمكانه ويوصّل راسه إلى $what.', trouble: 'يسرّب من سنه، أو ينكسر من الشد.', stuff: gold, hex: 1.55, tall: 7);
    k('paste', 'معجون الحرارة', 'يعبّي الفراغ حتى الحرارة توصل أسرع.', 'ينشف فالحساس يصير بطيء.', Role.passage, cut: 126).turn(white, const [(-7.4, 0), (-6, 4.2), (6, 4.2), (6, 0)], soft: .3);
    k.oring('seal', 31, 12.4, 1.6, name: 'واشر السد', job: 'يمنع $what يطلع من يم الحساس.', trouble: 'واشر قديم يهرّب، بدّله وية الحساس.', cut: 116, stuff: copper);
    k('body', 'جسم الفيشة', 'بلاستك يلم الأسلاك من فوق.', 'يتشقق من الحرارة فيدخل ماي للفيشة.', Role.body, cut: 122).turn(dark, const [(41, 5), (41, 12), (54, 12), (57, 10), (57, 0), (53, 0), (53, 7), (43, 7), (43, 5)], soft: .6);
  }
  k('bead', 'حبة القياس (NTC)', 'مقاومتها تنزل كلما حمت.', 'تنشق أو تتغيّر قيمتها، فتقرا حرارة غلط.', Role.sense)
    ..ball(red, V(0, air ? 0 : -1, 0), air ? 3.2 : 2.8, sides: 18)
    ..disc(glass, air ? 2 : 1, air ? 6 : 5, 1.6, sides: 12);
  final legs = k('legs', 'أرجل الحبة', 'سلكين يشيلون الإشارة لفوق.', 'لحامهم ينكسر فتقرا سالب 40.', Role.contact);
  for (final s in [-1.0, 1.0]) {
    legs
      ..pipe(steel, [V(s * .9, air ? 2 : 1, 0), V(s * 1.6, 12, 0), V(s * 2.2, 30, 0), V(s * 2.4, 50, 0)], .55, sides: 7, steps: 14)
      ..ring(green, 14, 40, .7, 1.3, at: V(s * 2.0, 0, 0), sides: 12, soft: 0);
  }
  k.plug(V(0, air ? 56 : 57, 0), V.up, on: 'body', wiring: 'سلكين: 5 فولت عن طريق مقاومة بالكمبيوتر، وأرضي.', fall: V.front, up: V.right);
  k.line(air ? ['cage', 'bead', 'legs', 'seal', 'body'] : ['tip', 'paste', 'bead', 'legs', 'body'], gap: 8, stays: 'bead');
  if (!air) {
    k['shell'].piece.away = const V(-34, 0, 0);
    k['seal'].piece.away = const V(-34, 18, 0);
  }
  k['plug'].piece.away = k['body'].piece.away! + const V(0, 14, 0);
  k['wires'].piece.away = k['body'].piece.away! + const V(0, 14, 0);
  k.way(air ? 'air' : flow, air ? const [V(-50, 4, 0), V(-14, 2, 0), V(0, 0, 5), V(14, 2, 0), V(50, 4, 0)] : const [V(-44, -14, 6), V(-14, -12, 6), V(0, -15, 4), V(16, -8, 6), V(44, -6, 6)]);
}

void _throttle(Work k) {
  const x = V.front, z = V.right;
  final open = const Sway(V.zero, x, 1.15, speed: .6);
  final body = k('body', 'جسم الثروتل', 'ألمنيوم مصقول يمر منه كل هواء المحرك.', 'جداره يتآكل يم البوابة فالسلانسيه يعلى.', Role.body, cut: 100)
    ..ring(alloy, -24, 24, 30.4, 35, axis: z, soft: .8, sides: 56);
  for (final (a, b) in const [(-1.0, -1.0), (-1.0, 1.0), (1.0, -1.0), (1.0, 1.0)]) {
    body.box(alloy, V(a * 31, b * 31, -20), const V(16, 16, 8), cut: 2.4);
    k.bolt(body, V(a * 33, b * 33, -16), z, 3, 14);
  }
  k('plate', 'البوابة', 'قرص يفتح ويسد مجرى الهواء.', 'حافتها يلمها كربون فتعلگ، والسلانسيه يخرب.', Role.move, motion: open)
    ..disc(gold, -.8, .8, 30, axis: z, soft: .2, sides: 52)
    ..rod(steel, const V(-10, 0, 1), const V(-10, 0, 5), 2, sides: 10)
    ..rod(steel, const V(10, 0, 1), const V(10, 0, 5), 2, sides: 10);
  k('carbon', 'طبقة الكربون', 'مو قطعة: وسخ يتجمع يم حافة البوابة من بخار الزيت.', 'هي أشهر سبب لمشاكل السلانسيه. تروح بالتنظيف.', Role.passage, cut: 100).ring(rubber, -4, 5, 29.6, 30.8, axis: z, soft: .3, sides: 48);
  k('shaft', 'محور البوابة', 'يوصل التروس بالبوابة.', 'ينبري مكانه فيدخل هواء من يمه.', Role.bearing, motion: open)
    ..rod(steel, const V(-41, 0, 0), const V(57, 0, 0), 4, sides: 18)
    ..ring(gold, 35, 41, 4.2, 7, at: V.zero, axis: x)
    ..ring(gold, -41, -36, 4.2, 7, at: V.zero, axis: x);
  k('return', 'سبرنگ الرجوع', 'يرجّع البوابة على فتحة أمان من تنقطع الكهرباء.', 'ينكسر فالكمبيوتر يدخل بوضع الطوارئ.', Role.spring).spring(steel, const V(38, 0, 0), const V(48, 0, 0), 11, 1.3, turns: 4);
  k('sector', 'الترس الجبير', 'مربوط بالبوابة ويلف وياها ربع دورة.', 'سن بلاستك ينكسر فالبوابة تعلگ بمكان واحد.', Role.gear, motion: open)
    ..shape(white, 50, 56, (t) => 27 + 1.6 * (math.cos(t * 40) * 2.2).clamp(-1.0, 1.0), (_) => 5, axis: x, from: 60, to: 210, sides: 100)
    ..ring(white, 49, 58, 4.2, 10, axis: x);
  const mid = V(0, -35, 0);
  k('middle', 'الترس الوسطي', 'يقلل السرعة ويزيد القوة.', 'أسنانه تنبري وية السنين.', Role.gear, motion: const Sway(mid, x, -4.4, speed: .6))
    ..cog(white, 59, 65, 18, 30, hole: 2.4, at: mid, axis: x)
    ..cog(white, 50, 59, 8, 13, hole: 2.4, at: mid, axis: x)
    ..rod(steel, mid + x * 44, mid + x * 68, 2.2, sides: 12);
  const low = V(-16, -61, 0);
  k.motor(low, x, 15, 56, shaft: 24, turns: 'التروس والبوابة', speed: 2);
  k('pinion', 'ترس الموتور', 'أصغر ترس، على راس الموتور.', 'يفلت من المحور فيدور الموتور والبوابة واقفة.', Role.gear, motion: const Spin(low, x, 2)).cog(gold, 74, 82, 7.6, 12, hole: 1.4, at: low, axis: x);
  k('house', 'علبة التروس', 'تحمي التروس من التراب والماي.', 'جلدتها تيبس فيدخل ماي على الحساس.', Role.body, cut: 1)
    ..box(alloy, const V(39, -26, -31), const V(2.4, 124, 3), cut: .8)
    ..box(alloy, const V(56, -26, -32), const V(36, 124, 3), cut: .8)
    ..box(alloy, const V(56, 35, 0), const V(36, 3, 62), cut: .8)
    ..box(alloy, const V(56, -87, 0), const V(36, 3, 62), cut: .8)
    ..box(alloy, const V(56, -26, 32), const V(36, 124, 3), cut: .8, gone: true)
    ..box(dark, const V(76, -26, 0), const V(3, 126, 66), cut: 1, gone: true);
  k('magnet', 'مغناطيس المكان', 'على راس المحور، يلف قدام الحساس.', 'ينفك من مكانه فالقراءة تثبت.', Role.magnet, motion: open).ring(red, 58, 62, 3, 9, axis: x);
  k.circuit(k('board', 'لوحة الحساسين', 'حساسين يقرون زاوية البوابة ويأكدون بعض.', 'يختلفون عن بعض فالسيارة تدخل بوضع الطوارئ.', Role.sense), const V(70, 14, 0), z, V.up, 36, 34, chips: const [(0, -8, 9), (-10, 8, 5)], seed: 5);
  k.plug(const V(58, 37, 0), V.up, on: 'house', wiring: 'سلكين للموتور، 5 فولت، أرضي، وإشارتين للمكان.', pins: 6, fall: V.front, up: V.right);
  for (final (id, a, b, c) in const [
    ('body', -40.0, 10.0, -20.0), ('carbon', -40.0, 10.0, 30.0), ('plate', -40.0, 10.0, 60.0), ('shaft', 0.0, 20.0, 40.0), ('return', 20.0, 30.0, 20.0), ('sector', 40.0, 30.0, 10.0), ('magnet', 66.0, 34.0, 10.0), ('board', 96.0, 40.0, 10.0), //
    ('middle', 46.0, 6.0, 10.0), ('pinion', 40.0, -20.0, 10.0), ('can', -20.0, -36.0, 0.0), ('house', 0.0, 0.0, -60.0),
  ]) {
    k[id].piece.away = V(a, b, c);
  }
  k['armature'].piece.away = const V(10, -36, 46);
  k
    ..way('air', const [V(6, 8, 90), V(4, 6, 40), V(0, 14, 8), V(0, 20, -6), V(0, 8, -40), V(0, 0, -90)])
    ..way('air', const [V(-6, -8, 90), V(-4, -8, 40), V(0, -16, 6), V(0, -20, -8), V(0, -8, -40), V(0, 0, -90)]);
}

void _idleValve(Work k) {
  const go = Slide(V.up, 6, speed: .7);
  k('house', 'مجرى الهواء الجانبي', 'هواء يلف من يم البوابة المسدودة.', 'يمتلي كربون فالهواء ما يكفي والسيارة تطفي.', Role.passage, cut: 116)
    ..turn(alloy, const [(-34, 0), (-34, 25), (2, 25), (2, 12), (-6, 12), (-8, 7), (-14, 7), (-17, 15), (-28, 15), (-28, 0)], soft: .8, sides: 44)
    ..rod(alloy, const V(-22, -22, 0), const V(-44, -22, 0), 8);
  k('seat', 'مقعد الهواء', 'حافة يقرب منها المخروط فيقل الهواء.', 'يوسخ بالكربون فيبقى هواء يعبر.', Role.seal, cut: 116).turn(gold, const [(-14.4, 6), (-14.4, 9), (-7, 12), (-7, 10)], soft: .2);
  k('pintle', 'راس المخروط', 'يدخل ويطلع حتى يحدد كمية الهواء.', 'يعلگ من الكربون، فالسلانسيه يلعب أو يعلى.', Role.move, motion: go)
    ..turn(dark, const [(-13, 0), (-12, 4), (-3, 9), (1, 9), (1, 0)], soft: .5)
    ..rod(steel, const V(0, 0, 0), const V(0, 52, 0), 2.6)
    ..thread(steel, const V(0, 14, 0), const V(0, 50, 0), 3.6, 1.6);
  k.coiled(const V(0, 2, 0), const V(0, 14, 0), 7, .8, job: 'يشيل اللعب من السن.', trouble: 'يضعف فالمخروط يهتز والسلانسيه يتغيّر.', turns: 4);
  k('rotor', 'المغناطيس الدوّار', 'يندار خطوة خطوة، والسن بداخله يحرّك المخروط.', 'السن بداخله ينبري فيدور بدون ما يحرّك شي.', Role.gear, cut: 100, motion: const Sway(V.zero, V.up, 6, speed: .7))
    ..ring(iron, 20, 46, 4, 9.6)
    ..ring(blue, 21, 45, 9.6, 10.6, soft: .1);
  final ring = k('bearing', 'الرولمان', 'يمسك الدوّار من طرفيه.', 'يصدي فالموتور يثقل ويضيع خطوات.', Role.bearing, cut: 104);
  k
    ..bearing(ring, const V(0, 17.4, 0), V.up, 4, 10, 4.4)
    ..bearing(ring, const V(0, 49, 0), V.up, 4, 10, 4.4);
  k.coil(20, 32.4, 12, 19.6, id: 'coil', name: 'الملف الأول', job: 'الكمبيوتر يشغّل الملفين بالدور، فالمغناطيس يخطي خطوة.', turns: 9, layers: 4, cut: 112);
  k.coil(33.6, 46, 12, 19.6, id: 'coil_b', name: 'الملف الثاني', job: 'يشتغل عكس الأول حتى يندار يمين أو يسار.', turns: 9, layers: 4, cut: 112);
  k('case', 'الغلاف', 'يلم الموتور ويثبته على الثروتل.', 'يدخله ماي فالملفات تصدي.', Role.body, cut: 124)
    ..turn(steel, const [(14, 11), (14, 21.6), (52, 21.6), (52, 20.2), (15.4, 20.2), (15.4, 11)], soft: .4)
    ..turn(dark, const [(52.4, 0), (52.4, 21), (58, 21), (60, 18), (60, 0)], soft: .8)
    ..ring(alloy, 8, 13.6, 11, 24);
  k.oring('seal', 5, 14, 2, name: 'جلدة السد', job: 'تمنع هواء زايد يدخل من القاعدة.', cut: 116);
  k.plug(const V(0, 60, 0), V.up, on: 'case', wiring: 'أربع أسلاك، سلكين لكل ملف.', pins: 4, fall: V.front, up: V.right);
  k.line(['house', 'seat', 'pintle', 'spring', 'seal'], gap: 6, stays: 'pintle');
  k['rotor'].piece.away = const V(38, 0, 0);
  k['bearing'].piece.away = const V(60, 0, 0);
  k['coil'].piece.away = const V(-42, -4, 0);
  k['coil_b'].piece.away = const V(-42, 6, 0);
  k['case'].piece.away = const V(0, 52, 0);
  k['plug'].piece.away = const V(0, 64, 0);
  k['wires'].piece.away = const V(0, 64, 0);
  k.way('air', const [V(-70, -22, 0), V(-40, -22, 0), V(-14, -22, 4), V(-6, -14, 8), V(-7, -7, 9), V(-12, -1, 14), V(-22, 6, 26)]);
}

void _pedal(Work k) {
  const d = Work.near, r = Work.side;
  V p(double x, double y, [double z = 0]) => r * x + V.up * y + d * z;
  final turn = Sway(V.zero, d, -.28, speed: .7);
  k('arm', 'ذراع الدواسة', 'ياخذ دعسة رجلك ويلف حوالين المحور.', 'نادراً ينكسر، بس الدوشمة تعلگه.', Role.move, motion: turn)
    ..plate(dark, [p(-14, 6), p(8, 14), p(16, 2), p(8, -20), p(-10, -66), p(-34, -108), p(-46, -104), p(-26, -64), p(-12, -18)], d * 12)
    ..rod(steel, d * -26, d * 26, 5, sides: 20);
  k('pad', 'وجه الدواسة', 'مكان الرجل، مطاط يمنع التزحلق.', 'ينبري وجهه.', Role.body, motion: turn).box(rubber, p(-46, -112, 0), const V(7, 34, 28), axes: ((r + V.up * .5).unit, d.cross((r + V.up * .5).unit), d), cut: 2);
  for (var i = -2; i <= 2; i++) {
    k['pad'].box(grey, p(-49.4 + i * 2.5, -110 - i * 5.0, 0), const V(1.4, 1.6, 24), axes: ((r + V.up * .5).unit, d.cross((r + V.up * .5).unit), d), cut: .2, lift: 1);
  }
  k('house', 'علبة الدواسة', 'تتثبت على أرضية السيارة وتشيل المحور.', 'مسمارها يرتخي فالدواسة تلعب.', Role.body, cut: 1)
    ..box(dark, p(34, 6, 0), const V(5, 66, 56), axes: (r, V.up, d), cut: 1.6)
    ..box(dark, p(8, 14, -23), const V(56, 50, 3), axes: (r, V.up, d), cut: 1)
    ..box(dark, p(8, 40, 0), const V(56, 3, 48), axes: (r, V.up, d), cut: 1)
    ..box(dark, p(8, 14, 23), const V(56, 50, 3), axes: (r, V.up, d), cut: 1, gone: true);
  for (final y in [-20.0, 34.0]) {
    k.bolt(k['house'], p(31, y, 20), r * -1, 3, 18);
  }
  k.coiled(p(10, 14, -8), p(30, 28, -8), 6.4, 1.1, id: 'spring', name: 'السبرنگ الأول', job: 'يرجّع الدواسة من ترفع رجلك.', trouble: 'ينكسر، بس الثاني يبقى يرجعها. أمان.', turns: 6);
  k.coiled(p(10, 14, -8), p(30, 28, -8), 3.6, .8, id: 'spring_b', name: 'السبرنگ الثاني', job: 'احتياط داخل الأول حتى الدواسة ما تبقى معلّقة.', trouble: 'ينكسر فالدواسة تصير أخف.', turns: 8);
  k('shoe', 'قطعة الاحتكاك', 'تنطي إحساس مثل السلك القديم وتخلي رجلك ثابتة.', 'تنبري فالدواسة تصير تهتز.', Role.friction)
    .shape(green, -16, -8, (_) => 19, (_) => 14.4, axis: d, from: 20, to: 120, sides: 14);
  k('magnet', 'المغناطيس الحلقي', 'يلف وية المحور قدام الشريحتين.', 'ينشق فالإشارة تطفر.', Role.magnet, motion: turn)
    ..shape(red, 13, 18, (_) => 12, (_) => 6, axis: d, from: 0, to: 180, sides: 20)
    ..shape(blue, 13, 18, (_) => 12, (_) => 6, axis: d, from: 180, to: 360, sides: 20);
  final sheet = k('board', 'لوحة الحساسين', 'شريحتين هول كل وحدة إلها تغذية وأرضي وحدها.', 'وحدة تختلف عن الثانية، فالسيارة تحدد سرعتها حتى ما تفلت.', Role.sense);
  k.circuit(sheet, d * 28 + r * 8 + V.up * 8, r, V.up, 44, 40, chips: const [(-8, -8, 7), (6, -8, 7), (4, 10, 6)], seed: 3);
  k('lid', 'غطاء الحساس', 'يحمي اللوحة من الرطوبة والتراب.', 'ينكسر فتدخل رطوبة على اللوحة.', Role.body, cut: 1)
    ..box(dark, d * 34 + r * 8 + V.up * 8, const V(52, 48, 2.4), axes: (r, V.up, d), cut: 1, gone: true)
    ..box(dark, d * 29 + r * 8 + V.up * -17, const V(52, 2.4, 10), axes: (r, V.up, d), cut: .6)
    ..box(dark, d * 29 + r * 8 + V.up * 33, const V(52, 2.4, 10), axes: (r, V.up, d), cut: .6);
  k('kick', 'زر الدعسة الكاملة', 'تحس بيه بآخر الدعسة، فالگير ينزل نمرة.', 'يعلگ فالگير يتصرف غلط.', Role.contact)
    ..rod(orange, p(-34, -30, 0), p(-24, -26, 0), 6)
    ..rod(dark, p(-24, -26, 0), p(2, -34, 0), 8);
  k.plug(p(8, 42, 12), V.up, on: 'house', wiring: 'ست أسلاك: تغذيتين، أرضيين، وإشارتين.', pins: 6, fall: r, up: d);
  for (final (id, a, b, c) in const [('house', 70.0, 10.0, -20.0), ('arm', -30.0, 0.0, 0.0), ('pad', -52.0, -10.0, 0.0), ('spring', 20.0, 30.0, 10.0), ('spring_b', 20.0, 58.0, 10.0), ('shoe', -20.0, 40.0, 0.0), ('magnet', -20.0, 0.0, 40.0), ('board', 30.0, -10.0, 74.0), ('lid', 80.0, -20.0, 110.0), ('kick', 10.0, -30.0, 0.0), ('plug', 70.0, 26.0, -20.0), ('wires', 70.0, 26.0, -20.0)]) {
    k[id].piece.away = p(a, b, c);
  }
}

void _intakeFlaps(Work k) {
  const d = Work.near, r = Work.side;
  V p(double x, double y, [double z = 0]) => r * x + V.up * y + d * z;
  final turn = Sway(V.zero, r, 1.25, speed: .7);
  k('plenum', 'خزان الهواء', 'يجمع الهواء ويوزعه على المجاري.', 'ينشق البلاستك فتسمع صفير.', Role.passage)
    ..rod(dark, p(-92, 58, -62), p(92, 58, -62), 27, sides: 26)
    ..rod(dark, p(92, 58, -62), p(120, 58, -62), 20, sides: 22);
  final pipes = k('runners', 'المجاري', 'مجرى لكل سلندر، طوله محسوب.', 'يضيق من الكربون فالعزم يقل.', Role.passage), flange = k('flange', 'وجه التثبيت', 'يركب على راس المحرك.', 'گازگيته تتلف فيدخل هواء زايد.', Role.seal), flaps = k('flaps', 'البوابات', 'وحدة بكل مجرى، تلف كلها سوية.', 'وحدة ترتخي أو تنكسر، وممكن تدخل للسلندر.', Role.move, motion: turn), soot = k('carbon', 'الكربون', 'مو قطعة: وسخ من غاز الـEGR وبخار الزيت.', 'يضيّق المجرى ويعلّگ البوابات.', Role.filter);
  for (var i = 0; i < 4; i++) {
    final x = -66.0 + i * 44;
    pipes.pipe(dark, [p(x, 0, -8), p(x, 4, -34), p(x, 26, -56), p(x, 46, -60)], 17, sides: 18, steps: 14);
    flange.ring(alloy, -8, 10, 15.4, 20, at: p(x, 0), axis: d, sides: 32);
    soot.shape(rubber, -7, 8, (_) => 15.4, (t) => 13.8 + math.sin(t * 5 + i) * .9, at: p(x, 0), axis: d, sides: 40);
    flaps
      ..disc(gold, -.7, .7, 13, at: p(x, 0), axis: (d + V.up * .25).unit, sides: 26, soft: .2)
      ..box(steel, p(x, 0, 1.6), const V(16, 4, 2), axes: (r, V.up, d), cut: .4);
  }
  flange
    ..box(alloy, p(0, 20.6, 1), const V(188, 4, 16), axes: (r, V.up, d), cut: 1)
    ..box(alloy, p(0, -20.6, 1), const V(188, 4, 16), axes: (r, V.up, d), cut: 1);
  k('rod', 'العمود', 'يربط البوابات سوية.', 'مكانه ينبري فتصير البوابات رخوة.', Role.bearing, motion: turn)
    ..rod(steel, p(-96, 0), p(112, 0), 2.6, sides: 12)
    ..plate(steel, [p(108, 4), p(108, -4), p(108, -22, 6), p(108, -26, 0), p(108, -22, -5)], r * 3);
  k('actuator', 'المشغّل', 'موتور صغير أو حجاب فاكيوم يحرّك العمود.', 'تروسه تنكسر أو حجابه ينشق.', Role.coil, cut: 130)
    ..turn(steel, const [(-16, 5), (-16, 24), (0, 27), (16, 24), (16, 5), (13, 5), (13, 22), (-13, 22), (-13, 5)], at: p(140, -56), axis: V.up, soft: 1, sides: 40)
    ..turn(rubber, const [(-1, 0), (-1, 25), (1, 25), (3, 16), (3, 0)], at: p(140, -56), axis: V.up, soft: .5, sides: 40);
  k.coiled(p(140, -52), p(140, -42), 9, 1.2, job: 'يرجّع البوابات على وضع الأمان.', turns: 3);
  k('link', 'الوصلة', 'تنقل حركة المشغّل للعمود.', 'راسها البلاستك ينكسر ويطلع من مكانه. رخيصة وشائعة.', Role.gear)
    ..pipe(steel, [p(140, -36), p(138, -28), p(120, -24, 4), p(110, -23, 2)], 2, steps: 12)
    ..ball(steel, p(110, -23, 2), 4);
  k('sensor', 'حساس الموضع', 'يخبر الكمبيوتر وين وصلت البوابات.', 'يبين مكان غلط فيطلع كود التعليق.', Role.sense)
    ..rod(dark, p(-112, 0), p(-96, 0), 13)
    ..box(dark, p(-112, 14), const V(12, 18, 16), axes: (r, V.up, d), cut: 2);
  k.plug(p(140, -73), V.up * -1, on: 'actuator', wiring: 'سلكين للمشغّل وثلاثة لحساس الموضع.', pins: 5, size: .9, fall: r, up: d);
  for (final (id, a, b, c) in const [('plenum', 0.0, 40.0, -50.0), ('runners', 0.0, 26.0, -20.0), ('flange', 0.0, 0.0, 0.0), ('carbon', 0.0, -18.0, 34.0), ('flaps', 0.0, -36.0, 66.0), ('rod', 0.0, -62.0, 66.0), ('link', 14.0, -30.0, 0.0), ('spring', 34.0, 34.0, 0.0), ('actuator', 34.0, -10.0, 0.0), ('sensor', -34.0, 0.0, 0.0), ('plug', 34.0, -28.0, 0.0), ('wires', 34.0, -28.0, 0.0)]) {
    k[id].piece.away = p(a, b, c);
  }
  for (var i = 0; i < 4; i++) {
    final x = -66.0 + i * 44;
    k.way('air', [p(120, 58, -62), p(x, 56, -62), p(x, 26, -56), p(x, 5, -34), p(x + 3, 6, 0), p(x, 2, 40)]);
  }
}

void _airFilter(Work k) {
  k('box', 'علبة الفلتر', 'تلم الفلتر وتهدّي صوت السحب.', 'كلبساتها تنكسر فيدخل تراب بدون تصفية.', Role.body, cut: 1).crate(dark, const V(0, -22, 0), const V(120, 40, 90), 3, gone: const [V.up, V.right, V.front]);
  final filter = k('element', 'ورق الفلتر', 'طيّات ورق تمسك التراب الناعم.', 'يمتلي تراب فالمحرك يختنق ويصرف أكثر.', Role.filter)
    ..folds(paper, const V(-54, 6, 0), const V(54, 6, 0), const V(0, 18, 0), const V(0, 0, 80), 46);
  filter
    ..box(orange, const V(0, 13, 42), const V(116, 6, 5), cut: 1.4)
    ..box(orange, const V(0, 13, -42), const V(116, 6, 5), cut: 1.4)
    ..box(orange, const V(56.5, 13, 0), const V(5, 6, 80), cut: 1.4)
    ..box(orange, const V(-56.5, 13, 0), const V(5, 6, 80), cut: 1.4);
  k('lid', 'الغطاء', 'يكبس حافة الفلتر حتى كل الهواء يعبر من الورق.', 'مو مسدود زين فيدخل تراب ويخرب حساس الهواء.', Role.body)
    ..crate(dark, const V(0, 36, -14), const V(118, 34, 62), 3, gone: const [])
    ..rod(dark, const V(20, 40, -44), const V(20, 40, -62), 19, sides: 24);
  final clips = k('clips', 'الكلبسات', 'تشد الغطاء على العلبة.', 'وحدة ناقصة تكفي تدخّل تراب.', Role.spring);
  for (final x in [-38.0, 0.0, 38.0]) {
    clips
      ..box(steel, V(x, 14, 47.6), const V(10, 16, 1.6), cut: .4)
      ..box(steel, V(x, 22, 45), const V(10, 1.6, 6), cut: .4);
  }
  k('snorkel', 'مدخل الهواء البارد', 'يسحب هواء من قدام السيارة.', 'ينسد بورق شجر أو كيس نايلون.', Role.passage)
    .pipe(dark, const [V(-58, -24, 0), V(-84, -22, 0), V(-104, -4, 0), V(-112, 22, 4)], 15, sides: 18, steps: 18);
  k('maf', 'حساس الهواء', 'يقيس الهواء النظيف بعد الفلتر.', 'يوسخ إذا الفلتر مو أصلي أو مزيّت.', Role.sense)
    ..ring(dark, -96, -62, 16, 20, at: const V(20, 40, 0), axis: V.right, sides: 32)
    ..box(dark, const V(20, 66, -80), const V(20, 14, 18), cut: 2)
    ..box(gold, const V(20, 40, -80), const V(6, 18, 2), cut: .4);
  final hose = k('hose', 'هوز الهواء', 'مرن حتى ما ينكسر من هزة المحرك.', 'ينشق بين طيّاته، فالهواء يدخل بدون ما ينقاس والخليط يصير فقير.', Role.seal);
  for (var i = 0; i < 7; i++) {
    hose.ring(rubber, -104 - i * 9.0, -98 - i * 9.0, 15, 21.5, at: const V(20, 40, 0), axis: V.right, sides: 30, soft: 1.4);
    hose.ring(rubber, -107 - i * 9.0, -104 - i * 9.0, 15, 18.4, at: const V(20, 40, 0), axis: V.right, sides: 30, soft: .4);
  }
  k('clamp', 'كلبس الهوز', 'يشد الهوز على الحساس.', 'رخو فيسحب هواء من يمه.', Role.spring)
    ..ring(steel, -103, -97, 21.6, 22.8, at: const V(20, 40, 0), axis: V.right, sides: 32, soft: .2)
    ..box(steel, const V(20, 65, -100), const V(12, 6, 6), cut: 1);
  final dust = k('dust', 'التراب المحبوس', 'مو قطعة: هذا اللي الفلتر حماك منه.', 'من يزيد بدّل الفلتر، لا تنفخه بضغط عالي.', Role.passage);
  final dice = math.Random(4);
  for (var i = 0; i < 46; i++) {
    dust.ball(paper, V(-50 + dice.nextDouble() * 100, -38.5 + dice.nextDouble() * 2, -38 + dice.nextDouble() * 76), .9 + dice.nextDouble() * 1.4, sides: 6, flat: .6);
  }
  k('drain', 'فتحة الماي', 'تنزّل ماي المطر من العلبة.', 'تنسد فيتبلل الفلتر.', Role.passage).rod(rubber, const V(30, -46, 10), const V(30, -40, 10), 5);
  for (final (id, x, y, z) in const [('box', 0.0, -26.0, 0.0), ('dust', 0.0, -20.0, 0.0), ('drain', 0.0, -44.0, 0.0), ('element', 0.0, 26.0, 0.0), ('lid', 0.0, 66.0, 0.0), ('clips', 0.0, 26.0, 40.0), ('snorkel', -34.0, -26.0, 0.0), ('maf', 0.0, 66.0, -30.0), ('clamp', 0.0, 66.0, -50.0), ('hose', 0.0, 66.0, -70.0)]) {
    k[id].piece.away = V(x, y, z);
  }
  k
    ..way('air', const [V(-116, 40, 4), V(-104, -4, 0), V(-84, -22, 0), V(-40, -26, 10), V(-10, -16, 14), V(0, 6, 10), V(10, 26, 0), V(20, 40, -40), V(20, 40, -100), V(20, 40, -176)])
    ..way('air', const [V(-116, 40, 4), V(-104, -4, 0), V(-60, -26, 0), V(30, -26, 20), V(36, 6, 20), V(30, 30, 0), V(20, 40, -40), V(20, 40, -176)]);
}

void _turbo(Work k) {
  const r = Work.side, d = Work.near;
  k.axis = r;
  final spin = Spin(V.zero, r, 2.6);
  k('shaft', 'المحور', 'يربط الدولابين ويعوم على فلم زيت.', 'يلعب بمكانه فالريش تضرب الغلاف.', Role.bearing, motion: spin)
    ..rod(steel, r * -52, r * 66, 4.2, sides: 18)
    ..nut(steel, 60, 66, 7.4);
  final hot = k('turbine', 'دولاب العادم', 'العادم يضرب ريشه بحرارة 900 درجة ويدوّره.', 'ينكسر ريشه من قطعة طالعة من المحرك.', Role.move, motion: spin)
    ..turn(iron, const [(-70, 0), (-70, 6), (-58, 7.6), (-46, 14), (-40, 32), (-37, 32), (-37, 0)], soft: .5, sides: 30)
    ..blades(iron, V.zero, r, 7, 31, -68, -41, 11, sweep: 26, twist: 34, thick: 1.4, foot: (t) => -66 + 24 * t * t, top: (t) => -42 + 2 * t);
  hot.piece.away = null;
  k('compressor', 'دولاب الهواء', 'يعصر هواء السحب ويدفعه للمحرك.', 'ينبري من تراب إذا الفلتر مو زين.', Role.move, motion: spin)
    ..turn(alloy, const [(28, 0), (28, 34), (30, 34), (38, 16), (52, 8), (60, 6), (60, 0)], soft: .5, sides: 30)
    ..blades(alloy, V.zero, r, 7, 33, 31, 59, 12, sweep: -30, twist: -36, thick: 1.1, foot: (t) => 32 - 1.2 * t, top: (t) => 58 - 22 * t * t);
  k('hot_house', 'حلزون العادم', 'يجمع العادم ويسلّطه على الدولاب.', 'ينشق من الحرارة فيهرب الضغط ويطلع صوت.', Role.passage, cut: 150)
    .turn(iron, const [(-34, 36), (-34, 46), (-42, 62), (-58, 66), (-72, 56), (-76, 38), (-92, 34), (-92, 28), (-66, 29), (-54, 33), (-54, 38), (-66, 42), (-66, 52), (-56, 58), (-46, 54), (-42, 44), (-42, 36)], soft: 1, sides: 56);
  k('cold_house', 'حلزون الهواء', 'يجمع الهواء المضغوط ويوديه للإنتركولر.', 'هوزه ينفك أو ينشق فالعزم يضعف.', Role.passage, cut: 150)
    .turn(alloy, const [(24, 38), (24, 50), (32, 66), (48, 70), (62, 58), (62, 40), (84, 36), (84, 30), (56, 11), (46, 15), (36, 34), (36, 42), (50, 44), (54, 52), (48, 62), (36, 58), (32, 46), (32, 38)], soft: 1, sides: 56);
  k('middle', 'بيت البيرنگات', 'بيه ممرات الزيت، ومرات ممر ماي.', 'ممر الزيت ينسد بالكربون فالمحور يحترق.', Role.body, cut: 134)
    .turn(grey, const [(-32, 12), (-32, 38), (-26, 38), (-22, 24), (12, 24), (16, 40), (22, 40), (22, 12), (14, 12), (10, 8.6), (-22, 8.6), (-26, 12)], soft: 1, sides: 44);
  k('bearings', 'البيرنگات العايمة', 'جلبتين نحاس تدور بين المحور والزيت.', 'تتآكل من زيت وسخ أو ناقص، فيطلع صفير.', Role.bearing, cut: 116, motion: Spin(V.zero, r, 1.2))
    ..ring(gold, -20, -10, 4.6, 8.2)
    ..ring(gold, 0, 9, 4.6, 8.2);
  k('thrust', 'قرص الدفع', 'يمنع المحور يمشي داخل وخارج.', 'ينبري فالدولاب يحك بالغلاف.', Role.friction, cut: 116).ring(copper, 15, 18, 4.8, 13);
  k('seals', 'رنگات السد', 'تمنع الزيت يطلع للهواء أو للعادم.', 'تتلف فيطلع دخان أزرق ويوصل زيت للإنتركولر.', Role.seal, cut: 116)
    ..ring(dark, -34, -31.8, 4.6, 12)
    ..ring(dark, 22.4, 24.6, 4.6, 12);
  k('shield', 'صاج الحرارة', 'يحمي البيرنگات من حرارة العادم.', 'يتاكل فالزيت يحترق ويصير فحم.', Role.body, cut: 116).turn(steel, const [(-36, 10), (-35, 33), (-33.6, 33), (-34.6, 10)], soft: .1);
  k('vanes', 'الريش المتحركة', 'تضيّق الطريق بالسرعة الواطية حتى التيربو يشتغل بدري.', 'تعلگ من السخام: ضغط زايد أو ضعيف. مشهورة بالديزل.', Role.gear);
  for (var i = 0; i < 12; i++) {
    final v = V.up.turned(r, i * math.pi / 6 + .2), t = r.cross(v);
    k['vanes'].box(steel, v * 37 + r * -48 + t * 1, const V(11, 2, 9), axes: ((t + v * .55).unit, r.cross((t + v * .55).unit), r), cut: .5);
  }
  k('oil', 'خط الزيت', 'زيت المحرك يدخل من فوق ويطلع من تحت، يبرّد ويزيّت.', 'ينسد أو ينعصر فالتيربو يحترق بدقايق.', Role.filter)
    ..pipe(steel, [V.up * 23, V.up * 44, r * -4 + V.up * 62 - d * 4, r * -20 + V.up * 74 - d * 14], 3, steps: 14)
    ..nut(gold, 24, 31, 8, axis: V.up)
    ..rod(steel, V.up * -22, V.up * -50, 8);
  k.line(['hot_house', 'vanes', 'turbine', 'shield', 'seals', 'middle', 'thrust', 'compressor', 'cold_house'], gap: 14, stays: 'middle');
  k['shaft'].piece.away = V.up * -76;
  k['bearings'].piece.away = V.up * -76 + r * 6;
  k['oil'].piece.away = V.up * 34;
  k
    ..way('exhaust', [V.up * -90 + r * -50, V.up * -58 + r * -56 + d * 10, d * 56 + r * -56, d * 40 + V.up * 12 + r * -50, d * 18 + r * -52, d * 8 + r * -70, r * -124])
    ..way('air', [r * 120 + d * 4, r * 78 + d * 8, r * 54 + d * 14, r * 34 + d * 30, r * 40 + d * 52, r * 46 + V.up * 54 + d * 20, r * 48 + V.up * 96])
    ..way('oil', [r * -20 + V.up * 74 - d * 14, V.up * 56, V.up * 24, V.up * 9 + d * 4, V.up * -10 + d * 4, V.up * -26, V.up * -66]);
}

void _wastegate(Work k) {
  const r = Work.side, d = Work.near;
  V p(double x, double y, [double z = 0]) => r * x + V.up * y + d * z;
  const pull = Slide(Work.side, -7, speed: .7);
  k.axis = r;
  k('can', 'علبة الحجاب', 'بيها غرفة فاكيوم وغرفة هواء.', 'تصدي وتنثقب.', Role.body, cut: 136)
    ..turn(steel, const [(-70, 0), (-70, 20), (-62, 32), (-48, 34), (-34, 32), (-26, 20), (-26, 6), (-28, 6), (-28, 19), (-35.4, 30.4), (-60, 30.4), (-68, 19), (-68, 0)], soft: .6, sides: 48)
    ..rod(steel, p(-70, 8), p(-84, 8), 3.4);
  k('diaphragm', 'الحجاب', 'جلدة مرنة يجرها الفاكيوم.', 'ينشق، فالعمود ما يتحرك والعزم يضعف.', Role.seal, cut: 128, motion: pull)
    ..turn(rubber, const [(-45, 0), (-45, 20), (-48.4, 26), (-48.4, 33), (-47, 33), (-46.4, 26), (-43, 20), (-43, 0)], soft: .4, sides: 48)
    ..disc(steel, -42.6, -41, 18);
  k.coiled(p(-66, 0), p(-46, 0), 12, 1.5, id: 'can_spring', name: 'سبرنگ الحجاب', job: 'يدفع الحجاب ويبقي البوابة على وضعها.', trouble: 'يضعف فالضغط يختلف عن المطلوب.', turns: 4);
  k('rod', 'العمود', 'يوصّل حركة الحجاب لذراع البوابة.', 'ينعوج أو يصدي براسه فيعلگ.', Role.move, motion: pull)
    ..rod(steel, p(-42, 0), p(34, 0), 2.8)
    ..thread(steel, p(12, 0), p(32, 0), 3.8, 1.6)
    ..nut(steel, 8, 12, 7)
    ..ring(steel, -4, 4, 3, 7, at: p(38, 0), axis: d);
  final hinge = p(44, 30), turn = Sway(hinge, d, .22, speed: .7);
  k('lever', 'الذراع', 'يحوّل حركة العمود لدوران.', 'محوره يصدي من الحرارة فيعلگ.', Role.gear, motion: turn)
    ..plate(steel, [p(34, -5, 5), p(43, -5, 5), p(50, 30, 5), p(44, 38, 5), p(38, 30, 5)], d * 4)
    ..rod(steel, hinge - d * 30, hinge + d * 8, 4.6);
  k('gate', 'البوابة', 'قرص يسد فتحة هروب العادم.', 'ما تسد زين فالضغط يضعف، أو تعلگ فالضغط يزيد.', Role.passage, motion: turn)
    ..disc(iron, 0, 5, 16, at: p(78, 26, -14), axis: r * -1, sides: 32)
    ..pipe(iron, [hinge - d * 14, p(60, 32, -14), p(74, 27, -14)], 4, steps: 10);
  k('port', 'فتحة العادم', 'من هنا يهرب العادم بدون ما يمر على التيربو.', 'حافتها تتشقق من الحرارة.', Role.seal, cut: 130).turn(iron, const [(0, 11), (0, 24), (8, 27), (34, 27), (34, 11)], at: p(79, 26, -14), axis: r, soft: 1, sides: 40);
  // the valve that measures out the vacuum
  k
    ..at = p(-30, 62)
    ..axis = V.up;
  k('valve', 'جسم الصمام', 'بيه ثلاث فتحات: فاكيوم، حجاب، وهواء.', 'فتحة الهواء تنسد بالتراب.', Role.passage, cut: 116)
    ..turn(dark, const [(-6, 0), (-6, 14), (8, 14), (8, 6), (0, 6), (0, 0)], soft: .8)
    ..rod(dark, p(-42, 60), p(-60, 60), 3.6)
    ..rod(dark, p(-18, 60), p(0, 60), 3.6);
  k.solenoid(10, 36, 13, moves: 'يوزّن بين الفاكيوم والهواء بنبضات سريعة.', stroke: 2.2, speed: 6, foot: 5);
  k('filter', 'فلتر الهواء الصغير', 'ينظف الهواء اللي يدخل للصمام.', 'ينسد فالصمام يستجيب متأخر.', Role.filter, cut: 116).turn(paper, const [(39, 0), (39, 10), (46, 10), (48, 8), (48, 0)], soft: .8);
  final hoses = k('hoses', 'هوزات الفاكيوم', 'مطاط رفيع يوصّل المضخة والصمام والحجاب.', 'تتشقق من الحرارة. أرخص سبب وأكثر سبب.', Role.wire)
    ..pipe(blue, [p(-58, 60), p(-80, 58), p(-96, 38), p(-98, 14), p(-82, 8)], 4.4, sides: 12, steps: 24)
    ..pipe(rubber, [p(-2, 60), p(16, 62), p(34, 76), p(60, 84)], 4.4, sides: 12, steps: 18);
  hoses.piece.away = null;
  k.plug(p(-17, 88), r + V.up * .3, on: 'frame', wiring: 'سلك 12 فولت وسلك يقطّعه الكمبيوتر بسرعة.');
  k
    ..at = V.zero
    ..axis = r;
  for (final (id, x, y, z) in const [
    ('can', -40.0, -20.0, 0.0), ('can_spring', -20.0, -56.0, 10.0), ('diaphragm', 14.0, -56.0, 10.0), ('rod', 20.0, -20.0, 0.0), ('lever', 34.0, 0.0, 0.0), ('gate', 40.0, 24.0, 0.0), ('port', 62.0, 0.0, 0.0), ('hoses', -20.0, 16.0, 0.0), ('valve', 0.0, 10.0, 0.0), //
    ('frame', -34.0, 44.0, 0.0), ('coil', 34.0, 44.0, 0.0), ('plunger', 0.0, 34.0, 0.0), ('spring', 0.0, 50.0, 0.0), ('core', 0.0, 66.0, 0.0), ('filter', 0.0, 84.0, 0.0), ('plug', 20.0, 58.0, 0.0), ('wires', 20.0, 58.0, 0.0),
  ]) {
    k[id].piece.away = p(x, y, z);
  }
  k
    ..way('air', [p(-64, 6, 8), p(-84, 8), p(-98, 20), p(-90, 50), p(-60, 60), p(-30, 62, 4), p(0, 60), p(34, 76), p(70, 86)])
    ..way('exhaust', [p(140, 26, -14), p(100, 26, -10), p(82, 40, 4), p(66, 62, 10), p(70, 96, 10)]);
}
