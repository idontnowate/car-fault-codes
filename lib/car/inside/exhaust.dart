import 'dart:math' as math;

import 'stock.dart';
import 'work.dart';

/// Everything on the way of the exhaust gas, and what keeps the vapour of the fuel in the car.
final exhaustParts = [
  Inside(
    'o2', 'حساس الأوكسجين', (k) => _probe(k, 'o2'),
    works: 'جهة من عنصر الزيركونيا تلامس العادم والثانية تلامس هواء نظيف. فرق الأوكسجين يولّد جهد صغير: عالي يعني خليط غني، وواطي يعني فقير. السخّان يوصله لحرارة الشغل بسرعة.',
    checks: const [
      'الأول قبل الدبة: جهده لازم يلعب بسرعة بين 0.1 و0.9 فولت.',
      'الثاني بعد الدبة: لازم يبقى تقريباً ثابت. إذا يلعب مثل الأول فالدبة ضعيفة.',
      'مقاومة السخّان وهو بارد غالباً 3 إلى 15 أوم.',
      'فكه والعادم دافي وبزيت فك، ولا تلمس راسه بزيت أو سليكون.',
    ],
  ),
  Inside(
    'nox', 'حساس النوكس', (k) => _probe(k, 'nox'),
    works: 'بداخله غرفتين: الأولى تسحب الأوكسجين من العادم، والثانية تكسر غاز النوكس وتقيس الأوكسجين اللي طلع منه. علبة الحساس تحسبها وتدز الرقم على شبكة CAN.',
    checks: const [
      'لا تفصل العلبة عن الحساس، الاثنين قطعة وحدة ومعايرة سوية.',
      'افحص 12 فولت والأرضي وسلكين الشبكة بالفيشة.',
      'خلي الحساس يحمى، غالباً ما يقرا أول دقايق من التشغيل.',
      'تأكد ماكو تنفيس بالعادم قبله، لأنه يخرب القراءة.',
    ],
  ),
  Inside(
    'pm', 'حساس السخام', (k) => _probe(k, 'pm'),
    works: 'على راسه خطين ذهب مثل المشطين وما يتلامسون. السخام يتجمع بيناتهم ويوصّل الكهرباء. إذا وصّل بسرعة يعني فلتر الديزل مكسور ويعبر منه سخام. بعدها السخّان يحرق السخام ويبدي من جديد.',
    checks: const [
      'شوف نهاية العادم: سخام أسود يعني الفلتر مشقوق.',
      'الكود يحتاج مشوار كامل حتى ينفحص، لا تمسحه وتستعجل.',
      'شيّك الفتحات بغطاه، الزيت والسخام يسدونها.',
    ],
  ),
  const Inside(
    'egt', 'حساس حرارة العادم', _egt,
    works: 'حبة تتحمل ألف درجة داخل أنبوب مسدود بغاز العادم. مقاومتها تتغيّر وية الحرارة، والكمبيوتر يحمي التيربو والدبة والفلتر منها.',
    checks: [
      'وهو بارد لازم يقرا نفس حرارة الجو وحرارة أخوته.',
      'القراءة تصعد بالتدريج وية الدعس. طفرة مفاجئة تعني سلك مقطوع.',
      'لا تلوي الأنبوب: الحبة بداخله تنكسر.',
    ],
  ),
  Inside(
    'cat', 'دبة البيئة (الكتلايزر)', (k) => _brick(k, false),
    works: 'العادم يمر بآلاف القنوات المطلية بالبلاتين والبالاديوم والروديوم. هاي المعادن تحوّل الغازات السامة إلى ثاني أوكسيد الكربون ونيتروجين وماي، بس من تحمى فوق 300 درجة تقريباً.',
    checks: const [
      'قارن الحساس الثاني بالأول: لازم يكون هادي.',
      'الحرارة بعد الدبة لازم تكون أعلى من قبلها شوية.',
      'هزّ الدبة: خشخشة تعني الخزف مكسور.',
      'التقطيع يذوّب الدبة. صلّح التقطيع أول شي وبعدين بدّلها.',
    ],
  ),
  Inside(
    'dpf', 'فلتر الديزل (DPF)', (k) => _brick(k, true),
    works: 'القنوات مسدودة بالتناوب، فالعادم ينجبر يعبر من جدار الخزف والسخام يبقى. من يمتلي، الكمبيوتر يرفع الحرارة فوق 600 درجة ويحرق السخام. الرماد يبقى وما ينحرق.',
    checks: const [
      'شوف كمية السخام وفرق الضغط بجهاز الفحص.',
      'خذها طريق سريع 20 دقيقة: الحرق الذاتي يحتاج سرعة ثابتة.',
      'الحرق ما يكمل؟ شيّك حساسات الحرارة والـEGR والنوازل أول شي.',
      'استعمل زيت قليل الرماد (Low SAPS)، الرماد ما ينحرق.',
    ],
  ),
  const Inside(
    'scr', 'نظام اليوريا (SCR)', _scr,
    works: 'رشاش صغير يبخّ AdBlue بالعادم الحار، فيصير أمونيا. الخلّاط يوزعها، والأمونيا داخل الدبة تحوّل غاز النوكس إلى نيتروجين وماي.',
    checks: [
      'كرستال أبيض حوالين الرشاش يعني تسريب أو انسداد. ينغسل بماي حار.',
      'استعمل AdBlue أصلي. ماي أو ديزل بالخزان يخرب النظام كله.',
      'قارن قراءة حساس النوكس قبل وبعد: لازم تقل هواي.',
    ],
  ),
  const Inside(
    'def_tank', 'خزان اليوريا ومضختها', _defTank,
    works: 'المضخة تسحب السائل من مصفي وتدفعه بضغط 5 بار تقريباً للرشاش. السائل يتجمّد على سالب 11، فأكو سخّان. حساس يقيس المستوى والجودة.',
    checks: [
      'السائل شفاف مثل الماي. لون أو ريحة ديزل يعني ملوّث.',
      'بعد التعبئة انتظر كم دقيقة سياقة حتى يتعرف المستوى.',
      'افحص السخّان بالشتا، والهوزات من التجمّد.',
    ],
  ),
  const Inside(
    'egr', 'صمام الـEGR', _egr,
    works: 'موتور يفتح صمام فيرجع شوية عادم للسحب. هذا الغاز ما بيه أوكسجين، فيبرّد الاحتراق ويقلل النوكس. حساس المكان يأكد شگد انفتح.',
    checks: [
      'فكّه ونظّف الكربون. هذا السبب الأكثر.',
      'الصمام لازم يسد كامل: مفتوح شوية يخلي السلانسيه يرجف.',
      'شغّله من جهاز الفحص وشوف مكانه يتغيّر.',
    ],
  ),
  const Inside(
    'egr_cooler', 'مبرد الـEGR', _egrCooler,
    works: 'العادم يمر بأنابيب رفيعة والماي يلف حواليها، فينزل من 500 إلى 150 درجة تقريباً قبل ما يدخل للسحب. باب جانبي يخلي الغاز يعبر بدون تبريد والمحرك بارد.',
    checks: [
      'الماي ينقص وماكو تسريب ظاهر: المبرد مشكوك بيه.',
      'فك جهة الهواء: ماي أو طبقة بيضا بداخلها تعني انثقب.',
      'مسدود بالسخام يطلع كود كفاءة المبرد.',
    ],
  ),
  const Inside(
    'exh_flap', 'بوابة العادم', _exhaustFlap,
    works: 'موتور صغير يسد أو يفتح أنبوب العادم. بالديزل يساعد ترجيع العادم وتسخين الفلتر، وبالسيارات الرياضية يغيّر الصوت.',
    checks: [
      'حرّك المحور بإيدك والمحرك بارد: لازم يلف بنعومة.',
      'الصدأ أكثر سبب للتعليق. زيت حراري خفيف يفكّه.',
      'شيّك فيشته، مكانها قريب من الحرارة والماي.',
    ],
  ),
  const Inside(
    'sec_air', 'مضخة الهواء الثانوي', _secondAir,
    works: 'أول دقيقة من التشغيل تدفع هواء للعادم، فيحترق البنزين الباقي وتحمى الدبة بسرعة. صمام يفتح الطريق ويسده حتى ما يرجع عادم للمضخة.',
    checks: [
      'شغّل والمحرك بارد من الليل: لازم تسمعها دقيقة تقريباً وتطفي.',
      'ماي بداخلها يعني الصمام يرجّع عادم. بدّلهم سوية.',
      'شيّك الفيوز والريليه، تسحب تيار 20 إلى 40 أمبير.',
    ],
  ),
  const Inside(
    'canister', 'علبة الفحم (EVAP)', _canister,
    works: 'بخار البنزين من الخزان ينحبس بحبات الفحم. من يشتغل المحرك ينسحب هواء نظيف من الفحم وياخذ البخار وينحرق. صمام التهوية يسد النظام وقت فحص التسريب.',
    checks: [
      'غطاء البنزين أول شي: شدّه أو بدّل جلدته.',
      'لا تعبّي بعد الطگة، البنزين السائل يخرب الفحم.',
      'فحص الدخان يبيّن مكان أصغر ثقب، حتى نص مليمتر.',
      'شيّك الهوزات فوق الخزان، تيبس وتتشقق.',
    ],
  ),
  Inside(
    'purge', 'صمام تبخير البنزين (البيرج)', (k) => switching(k, 'vapour', 'بخار البنزين'),
    works: 'صمام كهربائي بين علبة الفحم والسحب. الكمبيوتر يفتحه بنبضات سريعة، فينسحب البخار شوية شوية وينحرق بالمحرك.',
    checks: const [
      'بدون كهرباء لازم يكون مسدود: انفخ بيه وما يعبر هواء.',
      'المقاومة غالباً 14 إلى 30 أوم.',
      'السيارة تتعب بالتشغيل بعد التعبئة؟ هذا الصمام باقي مفتوح.',
    ],
  ),
  Inside(
    'valve', 'الصمام الكهربائي', (k) => switching(k, 'water', 'السائل'),
    works: 'ملف كهرباء يسحب قلب حديد فينفتح الطريق، وسبرنگ يسده من تنقطع الكهرباء. الكمبيوتر يفتحه ويسده بنبضات سريعة ويضبط الكمية.',
    checks: const [
      'قيس مقاومة الملف: غالباً 10 إلى 40 أوم. ما لا نهاية يعني مقطوع.',
      'انطيه 12 فولت لحظة: لازم تسمع طگة.',
      'طگة بدون ما يفتح: قلبه عالگ من وسخ.',
    ],
  ),
  Inside(
    'vacuum', 'صمام الفاكيوم وهوزاته', (k) => switching(k, 'air', 'الفاكيوم'),
    works: 'الفاكيوم هواء مسحوب من المحرك أو من مضخة. هذا الصمام يوصله للقطع اللي تتحرك بيه: الويستگيت وبوابات السحب والـEGR.',
    checks: const [
      'أشهر سبب هوز مشقوق: ابدي بالهوزات بإيدك وعينك.',
      'صوت صفير يم المحرك يعني فاكيوم يهرب.',
      'فاكيوم المحرك على السلانسيه غالباً بين 430 و550 ملم زئبق.',
      'انطيه 12 فولت لحظة: لازم تسمع طگة.',
    ],
  ),
  Inside(
    'fuel_cut', 'صمام قطع الوقود', (k) => switching(k, 'fuel', 'الوقود'),
    works: 'ما دام بيه كهرباء يبقى مفتوح والوقود يعبر. من تطفي السويچ تنقطع الكهرباء، فالسبرنگ يسده والمحرك يطفي.',
    checks: const [
      'المحرك يلف وما يشتغل؟ شوف إذا توصله 12 فولت والسويچ مفتوح.',
      'المحرك ما يطفي من السويچ: الصمام عالگ مفتوح.',
      'افتح السويچ وسدّه: لازم تسمع طگته.',
    ],
  ),
];

/// A sensor that sits in the exhaust pipe with a flat ceramic strip in its tip.
void _probe(Work k, String kind) {
  const r = Work.side, d = Work.near;
  final box = kind != 'o2';
  V p(double x, double y, [double z = 0]) => r * x + V.up * y + d * z;
  const axes = (Work.side, V.up, Work.near);
  k('shield', 'الغطاء المثقب', 'طبقتين حديد: العادم يدخل من فتحاتها، والماي والسخام الجبير يبقى برّا.', 'تنسد الفتحات بالكربون أو الزيت، فالقراءة تبطأ.', Role.filter, cut: 126)
    ..turn(steel, const [(-38, 0), (-38, 8), (0, 8), (0, 7.4), (-37.3, 7.4), (-37.3, 0)], soft: .3)
    ..turn(steel, const [(-34.6, 0), (-34.6, 6.2), (0, 6.2), (0, 5.8), (-34, 5.8), (-34, 0)], soft: .2)
    ..holes(const [-32, -24, -10], 8, 1.5, 7);
  switch (kind) {
    case 'o2':
      k('heater', 'السخّان', 'خط بلاتين يحمّي العنصر إلى 700 درجة تقريباً بثواني.', 'ينقطع، وهذا أشهر كود لحساس الأوكسجين.', Role.heater)
        ..box(paper, p(0, 3, -.5), const V(8, 74, .9), axes: axes, cut: .1)
        ..pipe(orange, [for (var i = 0; i <= 9; i++) p(i.isEven ? .7 : 3.3, -33 + i * 1.8, .1)], .32, sides: 5, smooth: false)
        ..pipe(orange, [p(3.3, -17, .1), p(3.3, 39, .1)], .3, sides: 5, smooth: false)
        ..pipe(orange, [p(.7, -33, .1), p(.7, -34, .1)], .3, sides: 5, smooth: false);
      k('element', 'عنصر الزيركونيا', 'خزف يولّد جهد من فرق الأوكسجين بين العادم والهواء.', 'يتسمم من زيت أو سليكون أو ماي الراديتر، فيصير بطيء.', Role.sense).box(white, p(-2.0, 3, .8), const V(4, 74, 1.4), axes: axes, cut: .1);
      k('air', 'قناة هواء المقارنة', 'توصل هواء نظيف من برّا لظهر العنصر حتى يقارن بيه.', 'تنسد من زيت أو ماي بالسلك، فالجهد ينزل.', Role.passage).box(blue, p(-2.0, 8, 1.55), const V(1.1, 62, .2), axes: axes, cut: 0, lift: .4);
      k('electrode', 'طبقة البلاتين', 'رفيعة ومسامية، تلم الكهرباء من وجه العنصر.', 'يغطيها كربون فالإشارة تضعف.', Role.contact)
        ..box(gold, p(-2.0, -28, 1.6), const V(3.2, 10, .25), axes: axes, cut: 0, lift: .6)
        ..box(gold, p(-3.4, 8, 1.6), const V(.5, 62, .25), axes: axes, cut: 0, lift: .6);
    case 'nox':
      k('heater', 'السخّان', 'يوصل العنصر إلى 800 درجة تقريباً حتى يشتغل.', 'ينقطع فالحساس ما يقرا أبداً.', Role.heater)
        ..box(paper, p(0, 3, -1.4), const V(9, 74, .9), axes: axes, cut: .1)
        ..pipe(orange, [for (var i = 0; i <= 11; i++) p(i.isEven ? -2.6 : 2.6, -33 + i * 1.9, -.9)], .32, sides: 5, smooth: false);
      k('element', 'العنصر الخزفي', 'طبقات زيركونيا مكبوسة، بداخلها الغرف.', 'ينشق إذا ضربه ماي وهو حار.', Role.body)
        ..box(white, p(-4.1, 3, .1), const V(1.0, 74, 2.2), axes: axes, cut: .1)
        ..box(white, p(4.1, 3, .1), const V(1.0, 74, 2.2), axes: axes, cut: .1)
        ..box(white, p(0, 22, .1), const V(7.4, 36, 2.2), axes: axes, cut: .1)
        ..box(white, p(-1.4, -33.4, .1), const V(4.6, 1.2, 2.2), axes: axes, cut: .1)
        ..box(white, p(1.4, -17, .1), const V(4.6, 1.2, 2.2), axes: axes, cut: .1);
      k('first', 'الغرفة الأولى', 'تضخ الأوكسجين لبرّا حتى يبقى النوكس بس.', 'مدخلها ينسد فالقراءة تصير واطية.', Role.passage).box(blue, p(0, -25.2, -.8), const V(7, 14.6, .3), axes: axes, cut: 0, lift: .3);
      k('second', 'الغرفة الثانية', 'تكسر النوكس وتقيس الأوكسجين اللي طلع منه.', 'تتلف طبقتها من الكبريت فالحساس يكذب.', Role.sense).box(amber, p(0, -6.4, -.8), const V(7, 19, .3), axes: axes, cut: 0, lift: .3);
      k('electrode', 'مضخات الأوكسجين', 'صفايح بلاتين يمر بيها تيار ويسحب الأوكسجين.', 'تضعف وية العمر.', Role.contact)
        ..box(gold, p(0, -25.4, -.45), const V(4.6, 7, .3), axes: axes, cut: 0, lift: .6)
        ..box(gold, p(-1.6, -8, -.45), const V(2, 8, .3), axes: axes, cut: 0, lift: .6)
        ..box(steel, p(1.6, -8, -.45), const V(2, 8, .3), axes: axes, cut: 0, lift: .6);
    default:
      k('heater', 'السخّان', 'يحرق السخام المتجمع حتى يبدي قياس جديد.', 'ينقطع فالحساس يبقى متسّخ ويسجّل كود.', Role.heater)
        ..box(paper, p(0, 3, -.9), const V(9, 74, .9), axes: axes, cut: .1)
        ..pipe(orange, [for (var i = 0; i <= 9; i++) p(i.isEven ? 1.0 : 3.9, -10 + i * 2.2, -.3)], .32, sides: 5, smooth: false);
      k('element', 'اللوحة الخزفية', 'تشيل الخطوط وتعزلها عن بعض.', 'تنشق من ماي بارد عليها وهي حارة.', Role.body)
        ..box(white, p(0, -24, .3), const V(9, 21, 1.2), axes: axes, cut: .1)
        ..box(white, p(-2.4, 13, .3), const V(4.2, 53, 1.2), axes: axes, cut: .1);
      final comb = k('electrode', 'مشط الذهب', 'خطين متداخلين وما يتلامسون. السخام هو اللي يوصّلهم.', 'ينقطع خط منه فما يحس بالسخام.', Role.sense);
      for (final s in [-1.0, 1.0]) {
        comb.box(gold, p(s * 3.9, -23, 1.0), const V(.5, 18, .25), axes: axes, cut: 0, lift: .6);
      }
      for (var i = 0; i < 9; i++) {
        comb.box(gold, p(i.isEven ? -.5 : .5, -31.4 + i * 2.05, 1.0), const V(6.6, .5, .25), axes: axes, cut: 0, lift: .6);
      }
      comb.box(gold, p(-3.7, 13, 1.0), const V(.4, 54, .25), axes: axes, cut: 0, lift: .6);
      final soot = k('soot', 'حبات السخام', 'مو قطعة: من تتجمع بين الخطين يمر تيار، وهذا هو القياس.', 'تتجمع بسرعة إذا فلتر الديزل مشقوق.', Role.filter);
      final dice = math.Random(9);
      for (var i = 0; i < 34; i++) {
        soot.ball(dark, p(-3.6 + dice.nextDouble() * 7.2, -32 + dice.nextDouble() * 15, 1.3), .35 + dice.nextDouble() * .35, sides: 6);
      }
  }
  k.screwed(1, 14, 10, 7.8, name: 'الجسم المسنّن', job: 'ينفتل بأنبوب العادم ويصير هو الأرضي.', trouble: 'يلزگ من الحرارة. زيت فك وصبر حتى ما ينكسر.', tall: 8, cut: 118);
  k.oring('gasket', 15, 11.6, 1.2, name: 'الواشر', job: 'يسد مكان الحساس بالعادم.', trouble: 'ينفّس فيدخل هواء والقراءة تطلع فقيرة.', cut: 118, stuff: copper);
  k('ceramic', 'العوازل الخزفية', 'تمسك العنصر وتعزل خطوطه عن الحديد.', 'تنكسر إذا طاح الحساس أو انضرب.', Role.seal, cut: 118)
    ..ring(white, 3, 15, 5.0, 7.5, soft: .4)
    ..ring(white, 20, 40, 5.0, 8.2, soft: .4);
  k('powder', 'بودرة السد', 'مكبوسة حوالين العنصر وتمنع غاز العادم يصعد.', 'تتفكك فيوصل العادم لقناة الهواء والقراءة تخرب.', Role.seal, cut: 118).ring(paper, 15.4, 19.6, 5.0, 7.6, soft: .1);
  final clamps = k('contacts', 'نوابض التلامس', 'تكبس على خطوط العنصر وتوصلها بالأسلاك.', 'ترتخي من الحرارة فالإشارة تقطع.', Role.pins);
  for (final x in [-3.4, -1.1, 1.1, 3.4]) {
    clamps
      ..pipe(gold, [p(x, 36, 2.4), p(x, 40, 1.4), p(x, 46, 2.6), p(x, 56, 1.4)], .5, sides: 6, steps: 10)
      ..rod(steel, p(x, 54, 1.4), p(x, 60, 1.4), .9, sides: 8, cut: 0);
  }
  k('tube', 'الغلاف العلوي', 'يحمي التوصيلات من الماي والتراب.', 'ينعوج إذا استعملت مفتاح غلط.', Role.body, cut: 126).turn(steel, const [(24, 9), (24, 9.8), (56, 9.8), (60, 8.4), (72, 8.4), (72, 7.8), (60, 7.8), (55.6, 9)], soft: .4);
  k('grommet', 'جلدة الأسلاك', 'تسد من فوق وتعبر منها الأسلاك، والهواء يدخل من يمها.', 'تيبس فيدخل ماي ويخرب الحساس.', Role.seal, cut: 126).disc(rubber, 61, 74, 7.7, soft: .5);
  if (box) {
    final at = p(62, 44);
    k('cable', 'الكيبل', 'يوصّل الحساس بعلبته. لا ينقص ولا ينفصل.', 'يلامس العادم ويذوب.', Role.wire).pipe(rubber, [p(0, 74), p(0, 88), p(10, 100), p(40, 100), p(60, 90), p(62, 72)], 3.4, sides: 10, steps: 26);
    k('box', 'علبة الحساب', 'كمبيوتر صغير يشغّل السخّان ويحسب ويدز الرقم على الشبكة.', 'يدخلها ماي أو تحمى، فالحساس يختفي من الشبكة.', Role.body, cut: 1).crate(dark, at, const V(40, 50, 18), 2, gone: const [V.right], axes: axes);
    k.circuit(k('board', 'لوحة العلبة', 'بيها المعالج ورقم المعايرة الخاص بهذا الحساس.', 'لحام ينكسر من الاهتزاز.', Role.chip), at - d * 4, r, V.up, 34, 44, chips: const [(-4, 6, 11), (8, -12, 6), (-9, -13, 5)], seed: 8);
    k.plug(at - V.up * 25, V.up * -1, on: 'box', wiring: 'أربع أسلاك: 12 فولت، أرضي، وسلكين شبكة CAN.', pins: 4, up: d, fall: r, size: .9);
  } else {
    k.cable(p(0, 74), V.up, p(42, 74), V.up * -1, wiring: 'أربع أسلاك: اثنين للسخّان (غالباً نفس اللون)، وإشارة وأرضيها.', pins: 4, up: d, fall: r);
  }
  const inner = ['heater', 'element', 'first', 'second', 'air', 'electrode', 'soot'];
  var step = 0.0;
  for (final id in inner) {
    if (!k.has(id)) continue;
    k[id].piece.away = p(-34 - step, -18);
    step += id == 'soot' ? 0 : 13;
    if (id == 'electrode' && k.has('soot')) step -= 13;
  }
  for (final (id, x, y) in const [('shield', 0.0, -34.0), ('shell', 0.0, -10.0), ('gasket', 0.0, -26.0), ('ceramic', 0.0, 34.0), ('powder', 0.0, 26.0), ('contacts', 0.0, 46.0), ('tube', 0.0, 70.0), ('grommet', 0.0, 84.0), ('cable', 34.0, 34.0), ('plug', 34.0, 16.0), ('wires', 34.0, 16.0), ('box', 34.0, 0.0), ('board', 34.0, -60.0)]) {
    if (k.has(id)) k[id].piece.away = p(x, y);
  }
  k
    ..way('exhaust', [p(-60, -26, 4), p(-20, -26, 6), p(-7, -26, 6), p(-2, -28, 4), p(4, -18, 5), p(12, -20, 6), p(60, -22, 4)])
    ..way('current', [p(-2, -28, 3), p(-3.4, 0, 3), p(-3.4, 40, 3), p(0, 60, 3), p(0, 84, 0), p(20, 98), if (box) p(62, 80) else p(42, 84), if (box) p(62, 44, 6) else p(42, 60)]);
}

void _egt(Work k) {
  const r = Work.side;
  V p(double x, double y) => r * x + V.up * y;
  k('tip', 'الأنبوب الواقي', 'حديد خاص مسدود الراس يدخل بنص العادم.', 'ياكله العادم أو ينلوي فتنكسر الحبة.', Role.body, cut: 124).turn(steel, const [(-52, 0), (-51.4, 3), (-49, 4.4), (0, 4.4), (0, 3.6), (-48.6, 3.6), (-50, 0)], soft: .2);
  k('powder', 'بودرة المغنيسيا', 'تعبّي الأنبوب: تنقل الحرارة وتعزل الكهرباء.', 'ترطب فالقراءة تنزل عن الحقيقة.', Role.seal, cut: 132).turn(white, const [(-49.6, 0), (-48, 3.5), (0, 3.5), (0, 0)], soft: 0);
  k('bead', 'حبة القياس', 'مقاومتها تتغيّر وية الحرارة وتتحمل ألف درجة.', 'تتشقق من الاهتزاز والحرارة، فتطلع قراءة مقطوعة.', Role.sense).ball(red, p(0, -44), 2.5);
  final legs = k('legs', 'سلكين الحبة', 'سبيكة تتحمل الحرارة توصّل الإشارة لفوق.', 'واحد ينقطع فالقراءة تطفر.', Role.contact);
  for (final s in [-1.0, 1.0]) {
    legs.pipe(gold, [p(s * 1.0, -43), p(s * 1.3, -20), p(s * 1.3, 10), p(s * 1.6, 34)], .5, sides: 6, smooth: false);
  }
  k('flange', 'مخروط السد', 'ينكبس على مكانه بالعادم ويسد الغاز.', 'يوسخ فينفّس العادم.', Role.seal, cut: 124).turn(steel, const [(0, 3.6), (0, 6), (6, 10), (10, 10), (10, 3.6)], soft: .4);
  k('nut', 'صامولة التثبيت', 'تلف وحدها بدون ما تلف الكيبل.', 'تصدي وتلزگ بالعادم.', Role.body, cut: 118)
    ..turn(steel, [(-7, 7.8), (-7, 9), ...Stock.thread(-6, 9, 10.4, 1.9), (10.4, 9), (10.4, 5)], soft: 0)
    ..nut(steel, 10.6, 22, 14, hole: 5);
  k('sleeve', 'الجلبة العليا', 'تلم طرف الأنبوب وتوصّله بالكيبل.', 'ترتخي من الاهتزاز.', Role.body, cut: 124).turn(steel, const [(10.4, 3.6), (10.4, 4.6), (24, 4.6), (26, 6.4), (44, 6.4), (46, 5.2), (46, 4.4), (26, 4.4), (25, 3.6)], soft: .3);
  k('joint', 'لحام السلك', 'مكان توصيل السلك الحراري بالسلك العادي.', 'ينكسر من الحرارة والاهتزاز.', Role.pins)
    ..rod(steel, p(-1.7, 32), p(-1.7, 40), 1.1)
    ..rod(steel, p(1.7, 32), p(1.7, 40), 1.1);
  k('sock', 'غطاء ضد الحرارة', 'قماش زجاج يحمي الأسلاك من حرارة العادم.', 'يحترق فالأسلاك تذوب.', Role.seal).pipe(paper, [p(0, 45), p(0, 58), p(6, 72), p(22, 80)], 5, sides: 12, steps: 18);
  k.cable(p(21, 79.6), r + V.up * .3, p(62, 62), V.up * -1, wiring: 'سلكين: إشارة وأرضي. ما بيهن قطبية.', up: Work.near, fall: r);
  k.line(['tip', 'powder', 'bead', 'legs', 'joint', 'sleeve', 'sock'], gap: 6, stays: 'legs');
  k['flange'].piece.away = r * -30;
  k['nut'].piece.away = r * -30 + V.up * 18;
  for (final id in ['cable', 'plug', 'wires']) {
    k[id].piece.away = r * 26 + V.up * 10;
  }
  k.way('exhaust', [p(-70, -46), p(-20, -44), p(-7, -42), Work.near * 7 + V.up * -42, p(7, -42), p(20, -40), p(70, -38)]);
}

/// A steel can with two cones, held in the exhaust pipe. Everything in it stands on [Work.side].
Made _can(Work k, double long, double r, {required String trouble, double cut = 140}) {
  const s = Work.side;
  k
    ..axis = s
    ..grain = .19;
  final m = k('shell', 'الغلاف الحديد', 'يلم الخزف ويتحمل الحرارة والاهتزاز.', trouble, Role.body, cut: cut)
    ..turn(steel, [(-long - 44, 22), (-long - 44, 23.4), (-long - 24, 23.4), (-long, r + 1.4), (long, r + 1.4), (long + 24, 23.4), (long + 44, 23.4), (long + 44, 22), (long + 24, 22), (long, r), (-long, r), (-long - 24, 22)], sides: 56, soft: 1);
  for (final h in [-long - 44, long + 40]) {
    m.ring(steel, h, h + 4, 22, 33, sides: 40, soft: .5);
  }
  return m;
}

void _brick(Work k, bool filter) {
  const s = Work.side, d = Work.near;
  final r = filter ? 50.0 : 48.0;
  _can(k, 84, r + 5, trouble: 'يصدي أو ينشق من اللحام، فيدخل هواء والحساس يقرا غلط.');
  k('mat', 'الحشوة الماسكة', 'صوف خزفي يمسك القطع ويعزل حرارتها.', 'تتاكل فالخزف يتحرك ويتكسر، وتسمع خشخشة.', Role.spring, cut: 136)
    ..ring(paper, -80, filter ? -46 : -8, r + .2, r + 4.8, sides: 48, soft: .6)
    ..ring(paper, filter ? -36 : 8, 80, r + .2, r + 4.8, sides: 48, soft: .6);
  final cell = k('cell', filter ? 'القناة (مكبّرة)' : 'طبقة المعادن (مكبّرة)', filter ? 'العادم يدخل من قناة ويعبر الجدار للقناة اللي يمها، والسخام يبقى.' : 'بلاتين وبالاديوم وروديوم على جدار كل قناة. هي اللي تنظف الغاز.', filter ? 'جدارها ينشق من حرق زايد، فيعبر السخام.' : 'تتغطى بزيت أو رصاص فتموت، حتى لو الخزف سليم.', filter ? Role.friction : Role.sense);
  // three channels cut lengthwise, many times larger than they are
  final at = V.up * 104 + s * 12, axes = (s, V.up, d);
  cell.box(paper, at - d * 14, const V(96, 66, 3), axes: axes, cut: .4);
  for (var i = 0; i < 4; i++) {
    cell.box(paper, at + V.up * ((i - 1.5) * 21), const V(96, 3, 25), axes: axes, cut: .4);
  }
  final dice = math.Random(2);
  for (var i = 0; i < 3; i++) {
    final y = (i - 1) * 21.0;
    if (filter) {
      final shut = i == 1;
      cell.box(shut ? amber : grey, at + V.up * y + s * (shut ? -43 : 43), const V(9, 17.6, 23), axes: axes, cut: .3);
      for (var n = 0; n < 46 && !shut; n++) {
        cell.ball(dark, at + V.up * (y - 8.6 + dice.nextDouble() * 1.6) + d * (dice.nextDouble() * 21 - 10) + s * (-45 + dice.nextDouble() * 80), 1 + dice.nextDouble() * 1.3, sides: 6);
      }
    } else {
      cell
        ..box(amber, at + V.up * (y - 8.2), const V(95, 1.8, 24), axes: axes, cut: .3)
        ..box(amber, at + V.up * (y + 8.2), const V(95, 1.8, 24), axes: axes, cut: .3);
      for (var n = 0; n < 26; n++) {
        cell.ball(n % 3 == 0 ? steel : (n % 3 == 1 ? gold : lamp), at + V.up * (y - 6.8) + d * (dice.nextDouble() * 21 - 10) + s * (-45 + dice.nextDouble() * 90), 1.1, sides: 7);
      }
    }
  }
  if (filter) {
    k('doc', 'دبة الأكسدة', 'قبل الفلتر: تحرق الديزل الزايد وترفع الحرارة لوقت الحرق.', 'تتلوث بزيت فالحرق ما يكمل.', Role.sense, cut: 132)
      ..disc(gold, -80, -46, r, sides: 48, soft: .6)
      ..channels(dark, -80, -46, r, 7);
    k('brick', 'خزف الفلتر', 'كربيد السيليكون. قنواته مسدودة بالتناوب، والعادم يعبر من الجدار.', 'ينشق أو يذوب من حرق زايد، ويطلع دخان أسود.', Role.filter, cut: 132)
      ..disc(grey, -36, 80, r, sides: 48, soft: .6)
      ..channels(dark, -36, 80, r, 7.6, shut: (i, j) => (i + j).isOdd, plug: paper);
    k('soot', 'السخام المتجمع', 'مو قطعة: ينحبس بالقنوات لحد ما ينحرق.', 'يزيد بمشاوير المدينة القصيرة، فيرتفع الضغط والسيارة تضعف.', Role.passage);
    for (var i = 0; i < 90; i++) {
      final a = dice.nextDouble() * 2 * math.pi, q = math.sqrt(dice.nextDouble()) * (r - 5);
      k['soot'].ball(dark, s * -37 + (V.up * math.cos(a) + d * math.sin(a)) * q, 1.2 + dice.nextDouble() * 1.8, sides: 6, flat: .5, axis: s);
    }
    final taps = k('taps', 'أنابيب فرق الضغط', 'وحدة قبل الفلتر ووحدة بعده، وتوصل للحساس.', 'تنسد بالسخام أو تنشق، فالكمبيوتر يحسب الفلتر مسدود.', Role.wire);
    for (final (x, c) in const [(-104.0, 58.0), (104.0, 58.0)]) {
      taps
        ..pipe(steel, [s * x + V.up * 24, s * x + V.up * c, s * (x * .8) + V.up * 84, s * (x * .62) + V.up * 88], 3, steps: 14)
        ..nut(steel, 22, 30, 6.4, at: s * x, axis: V.up);
    }
    final heat = k('heat', 'حساسات الحرارة', 'قبل وبعد الفلتر، حتى الحرق ما يفلت ويذوّب الخزف.', 'واحد يخرب فالكمبيوتر يمنع الحرق ويمتلي الفلتر.', Role.pins);
    for (final (x, y) in const [(-41.0, 0.0), (90.0, 0.0)]) {
      final up = V.up.turned(s, -.5);
      heat
        ..rod(steel, s * x + up * (y + 16), s * x + up * 66, 2)
        ..nut(steel, 57, 66, 8, at: s * x, axis: up)
        ..rod(dark, s * x + up * 66, s * x + up * 80, 3.4);
    }
  } else {
    k('brick', 'الخزف الأول', 'خلية نحل بيها آلاف القنوات، سطحها بگد ساحة طوبة.', 'يذوب من بنزين زايد أو تقطيع، ويسد العادم.', Role.filter, cut: 132)
      ..disc(paper, -80, -8, r, sides: 48, soft: .6)
      ..channels(dark, -80, -8, r, 6.4);
    k('brick_b', 'الخزف الثاني', 'يكمل التنظيف ويخزن أوكسجين.', 'يضعف خزن الأوكسجين، فيطلع كود كفاءة الدبة.', Role.magnet, cut: 132)
      ..disc(white, 8, 80, r, sides: 48, soft: .6)
      ..channels(dark, 8, 80, r, 6.4);
    final grid = k('grid', 'قرص التسخين', 'موجود بالهايبرد وبعض السيارات: رقائق حديد تحمى بالكهرباء حتى الدبة تشتغل من أول دقيقة.', 'رقائقه تنقطع أو أطرافه تصدي، فيطلع كود سخّان الكتلايزر.', Role.heater, cut: 132)
      ..ring(steel, -96, -88, r - 3, r, sides: 44, soft: .4);
    final (_, u, w) = around(s);
    final (open, shut) = grid.gap(s);
    for (var i = 0; i < 9; i++) {
      final q = 6.0 + i * 5;
      grid.piece.of(copper).pipe([for (var j = 0; j <= 28; j++) () {
        final angle = shut + (2 * math.pi - shut + open) * j / 28;
        return s * (-92 + (j.isEven ? 1.6 : -1.6)) + (u * math.cos(angle) + w * math.sin(angle)) * q;
      }()], .9, sides: 4, smooth: false);
    }
    for (final x in [-94.0, -90.0]) {
      final up = V.up.turned(s, x == -94 ? .5 : .8);
      grid
        ..rod(steel, s * x + up * (r - 2), s * x + up * (r + 22), 2.6)
        ..disc(white, r + 5, r + 13, 5, at: s * x, axis: up, whole: true)
        ..nut(steel, r + 17, r + 20, 5, at: s * x, axis: up);
    }
    final eyes = k('sensors', 'حساسات الأوكسجين', 'واحد قبل وواحد بعد، والكمبيوتر يقارنهم ويعرف شغل الدبة.', 'الثاني يخرب فيطلع كود الدبة وهي سليمة.', Role.pins);
    for (final x in [-98.0, 98.0]) {
      eyes
        ..disc(steel, 14, 34, 4, at: s * x, axis: V.up)
        ..nut(steel, 34, 44, 10, at: s * x, axis: V.up)
        ..disc(steel, 44, 70, 6, at: s * x, axis: V.up)
        ..disc(dark, 70, 78, 5, at: s * x, axis: V.up)
        ..pipe(rubber, [s * x + V.up * 78, s * x + V.up * 92, s * (x * .92) + V.up * 102 - d * 10, s * (x * .74) + V.up * 104 - d * 30], 2.2, steps: 14);
    }
  }
  final (from, to) = k['shell'].gap(s);
  final under = (from + to) * 90 / math.pi + 196;
  k('shield', 'صاج الحرارة', 'يحمي أرضية السيارة والعشب اليابس من الحرارة.', 'برغيه يصدي ويرن وية السلانسيه.', Role.body).arc(alloy, -76, 76, r + 13, r + 14.2, under - 46, under + 46, soft: .2, sides: 14);
  final inner = filter ? ['doc', 'soot', 'brick'] : ['grid', 'brick', 'brick_b'];
  for (final (i, id) in inner.indexed) {
    k[id].piece.away = d * 40 + V.up * -96 + s * (filter ? const [-34.0, -8.0, 14.0][i] : const [-40.0, -14.0, 14.0][i]);
  }
  k['mat'].piece.away = d * 14 + V.up * -10;
  k['shell'].piece.away = d * -14 + V.up * 6;
  k['shield'].piece.away = d * -40 + V.up * 20;
  k['cell'].piece.away = V.up * 44;
  if (filter) {
    k['taps'].piece.away = V.up * 34;
    k['heat'].piece.away = V.up * 34 + d * 16;
  } else {
    k['sensors'].piece.away = V.up * 34;
  }
  if (filter) k.way('exhaust', [at + V.up * 21 - s * 80, at + V.up * 23 - s * 40, at + V.up * 22 - s * 6, at + V.up * 10 + s * 2, at + V.up * 1 + s * 14, at + s * 48, at + s * 84]);
  for (final (y, z) in const [(0.0, 8.0), (14.0, 20.0), (-12.0, 24.0)]) {
    k.way('exhaust', [s * -176, s * -120, s * -96 + V.up * y + d * z, s * -80 + V.up * y + d * (z + 4), s * 80 + V.up * y + d * (z + 4), s * 100 + V.up * (y * .5) + d * (z * .5), s * 124, s * 178]);
  }
}

void _scr(Work k) {
  const s = Work.side, d = Work.near;
  _can(k, 88, 52, trouble: 'ياكله ملح اليوريا من مكان اللحام.');
  k('mixer', 'الخلّاط', 'ريش ثابتة تفتل الغاز حتى الأمونيا تتوزع عدل.', 'يتجمع عليه كرستال أبيض ويسد العادم.', Role.passage)
    ..ring(steel, -88, -70, 44, 46, sides: 44, soft: .3)
    ..disc(steel, -86, -72, 7)
    ..blades(steel, V.zero, s, 6, 44, -86, -72, 9, twist: 34, thick: 1.3);
  k('brick', 'دبة الـSCR', 'خزف مطلي بالزيوليت أو الفاناديوم. بيه الأمونيا تكسر النوكس.', 'تتسمم من كبريت أو ديزل، فالنوكس يبقى عالي.', Role.sense, cut: 132)
    ..disc(green, -58, 30, 47, sides: 48, soft: .6)
    ..channels(dark, -58, 30, 47, 6.6);
  k('slip', 'دبة الأمونيا', 'تنظف الأمونيا الزايدة حتى ما تطلع ريحة.', 'تضعف فتشم ريحة أمونيا من العادم.', Role.filter, cut: 132)
    ..disc(amber, 38, 80, 47, sides: 48, soft: .6)
    ..channels(dark, 38, 80, 47, 6.6);
  k('mat', 'الحشوة الماسكة', 'تمسك الخزف وتعزل حرارته.', 'تتاكل فالخزف يتحرك.', Role.spring, cut: 136).ring(paper, -58, 80, 47.3, 51.6, sides: 48, soft: .6);
  // the valve that sprays
  final out = (s * .55 + V.up * -.83).unit, tip = s * -112 + V.up * 24;
  k
    ..at = tip
    ..axis = out * -1;
  k('nozzle', 'راس الرش', 'فتحات أصغر من الشعرة تبخّ السائل مثل الضباب.', 'ينسد بكرستال اليوريا، وهذا أشهر عطل بالنظام.', Role.passage, cut: 116).turn(steel, const [(0, .8), (0, 6), (8, 7.4), (18, 7.4), (18, 3), (6, 3), (3, .8)], soft: .3);
  k('needle', 'الإبرة', 'ترتفع شعرة فيطلع الرش.', 'تعلگ أو تنقّط فيتجمع ملح بالعادم.', Role.move, motion: Slide(out * -1, 1.6, speed: 1.6, hard: true)).turn(steel, const [(2.6, 0), (6, 2), (24, 2), (24, 0)], soft: .2);
  k.coil(20, 38, 4, 12, job: 'مغناطيس يرفع الإبرة بأمر الكمبيوتر.', turns: 10, layers: 4, cut: 116);
  k('cooler', 'غلاف التبريد', 'ماي المحرك يلف حوالين الرشاش حتى ما يغلي السائل.', 'ينسد فالرشاش يحترق.', Role.body, cut: 126)
    ..turn(alloy, const [(8, 7.6), (8, 17), (42, 17), (42, 5), (39, 5), (39, 14), (18, 14), (16, 7.6)], soft: .6)
    ..rod(blue, tip - out * 26 + d * 12, tip - out * 26 + d * 28, 4)
    ..rod(blue, tip - out * 26 - d * 12, tip - out * 26 - d * 28, 4);
  k('line', 'خط اليوريا', 'هوز مسخّن يجيب السائل من الخزان.', 'يتجمّد بالبرد أو تسده الكرستالات.', Role.wire).pipe(white, [tip - out * 42, tip - out * 56, s * -134 + V.up * 86, s * -110 + V.up * 96 - d * 20], 3.4, steps: 16);
  final spray = k('spray', 'رذاذ اليوريا', 'مو قطعة: يتبخر ويصير أمونيا قبل الدبة.', 'قطرات جبيرة تعني راس مسدود.', Role.filter);
  final dice = math.Random(6);
  for (var i = 0; i < 40; i++) {
    final t = 4 + dice.nextDouble() * 22, q = t * .34 * math.sqrt(dice.nextDouble()), a = dice.nextDouble() * 2 * math.pi;
    final (_, u, w) = around(out);
    spray.ball(blue, tip + out * t + (u * math.cos(a) + w * math.sin(a)) * q, .7 + dice.nextDouble() * .5, sides: 6);
  }
  k
    ..at = V.zero
    ..axis = s;
  final eyes = k('nox', 'حساسات النوكس', 'واحد قبل وواحد بعد. الفرق بيناتهم هو شغل النظام.', 'واحد يخرب فتطلع رسالة المسافة الباقية للتشغيل.', Role.pins);
  for (final x in [-124.0, 112.0]) {
    eyes
      ..nut(steel, 23, 33, 10, at: s * x, axis: V.up)
      ..disc(steel, 33, 58, 6, at: s * x, axis: V.up)
      ..disc(steel, 8, 23, 4, at: s * x, axis: V.up)
      ..pipe(rubber, [s * x + V.up * 58, s * x + V.up * 72, s * (x * .9) + V.up * 82 - d * 14, s * (x * .7) + V.up * 84 - d * 34], 2.2, steps: 14);
  }
  k['mixer'].piece.away = V.up * -100 + s * -30;
  k['brick'].piece.away = V.up * -100;
  k['slip'].piece.away = V.up * -100 + s * 20;
  k['mat'].piece.away = V.up * -8 + d * 20;
  k['nox'].piece.away = V.up * 40 + d * -10;
  for (final (id, t) in const [('spray', 0.0), ('nozzle', 14.0), ('needle', 36.0), ('coil', 50.0), ('cooler', 74.0), ('line', 90.0)]) {
    k[id].piece.away = out * -t + s * -10;
  }
  k
    ..way('exhaust', [s * -180, s * -130 + V.up * -6, s * -96, s * -80 + d * 24, s * -58 + d * 30, s * 80 + d * 30, s * 104 + d * 10, s * 180])
    ..way('water', [s * -110 + V.up * 96 - d * 20, s * -134 + V.up * 86, tip - out * 50, tip, tip + out * 20, s * -80 + V.up * 4 + d * 10]);
}

void _defTank(Work k) {
  const x = V.front, z = V.right;
  k('tank', 'الخزان', 'بلاستك ما ياكله السائل، غالباً 10 إلى 25 لتر.', 'ينشق من التجمّد إذا انترس للآخر.', Role.body, cut: 1).crate(white, V.zero, const V(180, 120, 120), 4, gone: const [V.up, V.right, V.front]);
  k('fluid', 'سائل AdBlue', 'ماي نقي وثلث يوريا (32.5 بالمية).', 'يقدم بعد سنة تقريباً أو يتلوث، فالحساس يرفضه.', Role.passage)
    ..box(blue, const V(-52, -24, -3), const V(68, 62, 110), cut: 2)
    ..box(blue, const V(33, -24, -45), const V(102, 62, 26), cut: 2)
    ..box(blue, const V(33, -53, 11), const V(102, 5, 86), cut: 1);
  k('neck', 'فتحة التعبئة', 'غطاها أزرق حتى ما يغلط أحد ويحط ديزل.', 'يتجمع ملح أبيض حواليها.', Role.seal)
    ..pipe(white, const [V(-70, 40, -40), V(-76, 66, -44), V(-92, 88, -50)], 11, sides: 18, steps: 10)
    ..rod(blue, const V(-91, 87, -49.6), const V(-99, 98, -53), 15, sides: 18);
  k('module', 'قاعدة الوحدة', 'تشيل المضخة والحساسات وتسد الخزان.', 'جلدتها تسرّب ويطلع ملح أبيض.', Role.body)
    ..disc(dark, 60, 66, 42, at: const V(26, 0, 0), axis: V.up, sides: 40, soft: .8)
    ..rod(dark, const V(6, -46, -16), const V(6, 60, -16), 3)
    ..rod(dark, const V(46, -46, -16), const V(46, 60, -16), 3);
  k('ring', 'حلقة القفل', 'تكبس الوحدة على الخزان.', 'تنكسر من الفك الغلط.', Role.spring).ring(grey, 58, 64, 43, 50, at: const V(26, 0, 0), axis: V.up, sides: 40, soft: .8);
  k.motor(const V(10, 26, 12), V.up, 13, 30, shaft: 8, turns: 'المضخة', name: 'موتور المضخة');
  k('pump', 'المضخة', 'حجاب أو تروس تدفع السائل بضغط 5 بار تقريباً.', 'الكرستال يعلّگها إذا وقفت السيارة مدة.', Role.gear, cut: 130)
    ..turn(alloy, const [(0, 4), (0, 15), (22, 15), (22, 4), (18, 4), (18, 12), (4, 12), (4, 4)], at: const V(10, 2, 12), axis: V.up, soft: .6)
    ..cog(steel, 6, 16, 8, 10, hole: 2, at: const V(7, 2, 9), axis: V.up, whole: true)
    ..cog(steel, 6, 16, 5, 7, hole: 1.6, at: const V(17, 2, 18), axis: V.up, whole: true);
  k('filter', 'المصفي', 'يمسك الكرستال والوسخ قبل المضخة.', 'ينسد فالضغط ينزل ويطلع كود الضغط.', Role.filter).folds(paper, const V(10, -52, 12), const V(10, -16, 12), const V(9, 0, 0), const V(0, 0, 18), 9);
  k['filter']
    ..disc(dark, -18, -14, 13, at: const V(10, 2, 12), axis: V.up)
    ..disc(dark, -56, -52, 13, at: const V(10, 2, 12), axis: V.up);
  k('heater', 'السخّان', 'يذوّب السائل بالبرد، لأنه يتجمّد على سالب 11.', 'ينحرق فيطلع كود السخّان بأول برد.', Role.heater)
    .pipe(orange, [for (var i = 0; i <= 44; i++) V(26 + 34 * math.cos(i * .5), -48 + i * .9, 34 * math.sin(i * .5))], 2, sides: 7, steps: 120);
  k('level', 'حساس المستوى والجودة', 'يدز موجات صوت لفوق ويقيس الرجعة، فيعرف الارتفاع ونسبة اليوريا.', 'تتجمع عليه فقاعات أو ملح فيقرا فاضي.', Role.sense)
    ..box(dark, const V(56, -50, 10), const V(26, 8, 26), cut: 1.4)
    ..disc(gold, 4, 6, 8, at: const V(56, -50, 10), axis: V.up)
    ..disc(gold, 4, 6, 3.4, at: const V(66, -50, 20), axis: V.up);
  final waves = k('waves', 'موجات القياس', 'مو قطعة: تطلع من الحساس وترجع من وجه السائل.', 'الفقاعات تكسرها فالقراءة تطفر.', Role.filter);
  for (var i = 0; i < 4; i++) {
    waves.arc(lamp, 0, 1, 6.0 + i * 4, 7.4 + i * 4, 60, 120, at: V(56, -44 + i * 3.0, 10), axis: z, soft: .1, sides: 8);
  }
  k('out', 'خط الرشاش', 'هوز مسخّن يوصّل السائل للعادم.', 'يتجمّد أو تنكسر وصلته البلاستك.', Role.wire)
    ..pipe(dark, const [V(10, 60, 12), V(10, 80, 12), V(30, 92, 6), V(84, 94, -6), V(110, 86, -10)], 4, steps: 20)
    ..rod(blue, const V(104, 88, -9), const V(114, 84, -11), 6);
  k.plug(const V(44, 66, -10), V.up, on: 'module', wiring: 'المضخة، السخّان، الحساس، وشبكة الكمبيوتر.', pins: 6, up: z, fall: x);
  for (final (id, a, b, c) in const [
    ('tank', 0.0, -70.0, 0.0), ('fluid', 0.0, -40.0, 0.0), ('neck', -30.0, 0.0, 0.0), ('module', 0.0, 60.0, 0.0), ('ring', 0.0, 34.0, 0.0), ('can', -66.0, 60.0, 0.0), ('pump', -66.0, 36.0, 0.0), ('filter', -66.0, 24.0, 0.0), //
    ('heater', 0.0, 60.0, 0.0), ('level', 60.0, 60.0, 0.0), ('waves', 60.0, 66.0, 0.0), ('out', 16.0, 72.0, 0.0), ('plug', 0.0, 78.0, 0.0), ('wires', 0.0, 78.0, 0.0),
  ]) {
    k[id].piece.away = V(a, b, c);
  }
  k['armature'].piece.away = const V(-100, 60, 0);
  k.way('water', const [V(-30, -40, 30), V(0, -34, 26), V(10, -20, 22), V(10, 10, 20), V(10, 60, 12), V(10, 80, 12), V(30, 92, 6), V(120, 82, -12)]);
}

void _egr(Work k) {
  const r = Work.side, d = Work.near;
  V p(double x, double y, [double z = 0]) => r * x + V.up * y + d * z;
  const lift = Slide(V.up, -8, speed: .7);
  k('body', 'جسم الصمام', 'حديد يتحمل حرارة العادم، وبيه مجرى الغاز.', 'يتجمع بيه كربون ويضيّق المجرى.', Role.passage, cut: 122)
    ..turn(iron, const [(-58, 11), (-58, 26), (-52, 26), (-40, 24), (-6, 24), (0, 28), (6, 28), (6, 4), (0, 4), (-4, 18), (-32, 18), (-36, 11)], soft: 1, sides: 44)
    ..rod(iron, p(22, -18), p(50, -18), 15, sides: 26)
    ..ring(iron, 50, 56, 11, 22, at: p(0, -18), axis: r);
  k('seat', 'المقعد', 'حلقة ينزل عليها الصمام ويسد.', 'يوسخ بالكربون فما يسد زين.', Role.seal, cut: 122).turn(gold, const [(-40, 10), (-40, 17.6), (-34, 17.6), (-34, 13)], soft: .3);
  k('valve', 'الصمام', 'ينزل فيفتح ويصعد فيسد مجرى العادم.', 'يعلگ مفتوح: السلانسيه يرجف والسيارة تطفي.', Role.move, cut: 0, motion: lift)
    .turn(steel, const [(-42, 0), (-42, 10), (-39, 14.6), (-37, 14.6), (-34, 6), (-28, 3), (40, 3), (40, 0)], soft: .4, sides: 32);
  final soot = k('carbon', 'الكربون', 'مو قطعة: سخام العادم وزيت المحرك يلزگون هنا.', 'أكثر سبب لأعطال الـEGR. ينشال بالتنظيف.', Role.filter);
  final dice = math.Random(3);
  for (var i = 0; i < 46; i++) {
    final a = 2.6 + dice.nextDouble() * 3.4, y = -31 + dice.nextDouble() * 22;
    soot.ball(dark, V(17.2 * math.cos(a), y, 17.2 * math.sin(a)), 1.2 + dice.nextDouble() * 2, sides: 6, flat: .6, axis: V(math.cos(a), 0, math.sin(a)));
  }
  k('guide', 'الدليل والجلدة', 'يمسك العمود ويمنع الغاز يصعد للموتور.', 'يتاكل فالسخام يوصل للتروس.', Role.bearing, cut: 118)
    ..ring(gold, 4, 16, 3.2, 6.6)
    ..ring(rubber, 16.6, 20, 3.1, 7);
  k.coiled(const V(0, 20, 0), const V(0, 36, 0), 9, 1.3, job: 'يسد الصمام من تنقطع الكهرباء.', turns: 4);
  k('rack', 'الذراع والبكرة', 'يحوّل دوران الترس إلى صعود ونزول.', 'بكرته تنكسر فالصمام يوقف.', Role.bearing, motion: lift)
    ..ring(steel, 36, 40, 3, 11)
    ..ring(gold, -3, 3, 1.6, 5, at: p(0, 46, 4), axis: d, whole: true)
    ..rod(steel, p(0, 46, -4), p(0, 46, 8), 1.6);
  final pivot = p(-20, 58), turn = Sway(pivot, d, -.55, speed: .7);
  k('sector', 'الترس الجبير', 'بيه مجرى مايل يدفع البكرة لجوّا.', 'أسنانه البلاستك تنبري.', Role.gear, motion: turn)
    ..shape(white, 0, 6, (t) => 27 + 1.5 * (math.cos(t * 34) * 2.2).clamp(-1.0, 1.0), (_) => 3, at: pivot, axis: d, from: 20, to: 250, sides: 90)
    ..rod(steel, pivot - d * 6, pivot + d * 10, 3);
  k.motor(p(26, 62, -40), d, 13, 40, shaft: 14, turns: 'التروس', speed: 2);
  k('pinion', 'ترس الموتور', 'ترس صغير يعض على الترس الجبير.', 'يفلت من محوره.', Role.contact, motion: Spin(p(26, 62), d, 2)).cog(gold, 2, 10, 8, 10, hole: 1.2, at: p(26, 62), axis: d);
  k('cover', 'غطاء التروس', 'يحمي التروس والحساس.', 'يتشقق من الحرارة فيدخل ماي.', Role.body, cut: 1)
    ..box(alloy, p(2, 62, -9), const V(92, 66, 3), axes: (r, V.up, d), cut: 1)
    ..box(alloy, p(2, 94, 2), const V(92, 3, 24), axes: (r, V.up, d), cut: 1)
    ..box(alloy, p(-43, 62, 2), const V(3, 66, 24), axes: (r, V.up, d), cut: 1)
    ..box(dark, p(2, 62, 15), const V(92, 66, 3), axes: (r, V.up, d), cut: 1, gone: true);
  k('sensor', 'حساس المكان', 'يقرا زاوية الترس ويخبر الكمبيوتر شگد الصمام مفتوح.', 'قراءته تطفر فيطلع كود المدى.', Role.sense)
    ..ring(red, 6.4, 10, 3, 8, at: pivot, axis: d)
    ..box(board, pivot + d * 12.4, const V(20, 16, 1), axes: (r, V.up, d), cut: .1)
    ..box(dark, pivot + d * 13.4, const V(7, 7, 1.4), axes: (r, V.up, d), cut: .1);
  k.plug(p(48, 74, 2), r, on: 'cover', wiring: 'سلكين للموتور، 5 فولت، أرضي، وإشارة المكان.', pins: 5);
  for (final (id, a, b, c) in const [
    ('body', 0.0, -20.0, 0.0), ('seat', -48.0, -20.0, 0.0), ('carbon', -48.0, -30.0, 0.0), ('valve', 0.0, 10.0, 30.0), ('guide', -40.0, 14.0, 0.0), ('spring', -40.0, 20.0, 0.0), ('rack', -40.0, 24.0, 0.0), ('sector', -30.0, 40.0, 30.0), ('sensor', -46.0, 66.0, 40.0), //
    ('pinion', 30.0, 20.0, 40.0), ('can', 44.0, 0.0, 10.0), ('cover', 0.0, 44.0, -30.0), ('plug', 20.0, 44.0, -30.0), ('wires', 20.0, 44.0, -30.0),
  ]) {
    k[id].piece.away = p(a, b, c);
  }
  k['armature'].piece.away = p(44, -30, 60);
  k.way('exhaust', [p(0, -90), p(0, -60), p(0, -46), p(8, -40, 10), p(12, -28, 12), p(24, -18, 6), p(56, -18), p(90, -18)]);
}

void _egrCooler(Work k) {
  const s = Work.side, d = Work.near;
  const axes = (s, V.up, d);
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  k('shell', 'الغلاف', 'ستيل أو ألمنيوم يحبس الماي حوالين الأنابيب.', 'ينشق من اللحام فينزل ماي.', Role.body, cut: 1).crate(alloy, V.zero, const V(150, 62, 50), 2.4, gone: const [V.up, V.right], axes: axes);
  final tubes = k('tubes', 'أنابيب الغاز', 'العادم يمر بيها والماي حواليها ياخذ حرارته.', 'وحدة تنثقب فالماي يدخل للمحرك: دخان أبيض وماي ينقص.', Role.passage);
  for (var j = 0; j < 4; j++) {
    for (var i = 0; i < 3; i++) {
      tubes
        ..rod(steel, p(-76, -21 + j * 14.0, -14 + i * 14.0), p(76, -21 + j * 14.0, -14 + i * 14.0), 4.6, sides: 12, cut: 0)
        ..rod(dark, p(75.8, -21 + j * 14.0, -14 + i * 14.0), p(76.4, -21 + j * 14.0, -14 + i * 14.0), 3.6, sides: 10, cut: 0);
    }
  }
  final fins = k('fins', 'الصفايح الموجّهة', 'تخلي الماي يلف يمين ويسار حتى يبرد أكثر.', 'تتآكل فتصير نقطة تغلي.', Role.filter);
  for (var i = 0; i < 5; i++) {
    fins.box(copper, p(-50 + i * 25.0, i.isEven ? -8 : 8), const V(1.4, 40, 44), axes: axes, cut: .2);
  }
  k('water', 'ماي التبريد', 'يدخل من جهة ويطلع من الثانية.', 'ناقص أو بيه هواء فالمبرد يحترق.', Role.passage).box(blue, p(0, -16, -4), const V(143, 24, 38), axes: axes, cut: 1);
  final ends = k('ends', 'روس التوصيل', 'توزع العادم على كل الأنابيب.', 'تنشق من تغيّر الحرارة.', Role.seal, cut: 110);
  for (final s2 in [-1.0, 1.0]) {
    ends
      ..box(steel, p(s2 * 77, 0), const V(3, 68, 56), axes: axes, cut: .6)
      ..turn(steel, const [(78, 24), (78, 27), (100, 15), (112, 15), (112, 13), (100, 13)], at: V.zero, axis: s * s2, sides: 32, soft: .6)
      ..ring(steel, 110, 115, 13, 23, at: V.zero, axis: s * s2, sides: 32);
  }
  final pipes = k('ports', 'وصلات الماي', 'هوزات الماي تركب عليها.', 'جلدتها تيبس فتنقّط.', Role.wire);
  for (final x in [-52.0, 52.0]) {
    pipes
      ..rod(alloy, p(x, 30, -12), p(x, 46, -12), 9)
      ..pipe(rubber, [p(x, 42, -12), p(x, 58, -12), p(x * 1.3, 72, -20), p(x * 1.8, 76, -30)], 11, sides: 16, steps: 14);
  }
  final turn = Sway(p(98, 0), d, 1.2, speed: .6);
  k('flap', 'باب العبور', 'يخلي الغاز يعبر بدون تبريد والمحرك بارد.', 'يعلگ من السخام، فالمحرك يتأخر حتى يحمى.', Role.move, motion: turn)
    ..disc(gold, -.9, .9, 12.4, at: p(98, 0), axis: s, soft: .2)
    ..rod(steel, p(98, 0, -18), p(98, 0, 24), 2.4)
    ..box(steel, p(98, -6, 25), const V(5, 18, 2.4), axes: axes, cut: .6);
  k('actuator', 'مشغّل الباب', 'حجاب فاكيوم يسحب الذراع.', 'ينشق حجابه أو هوزه.', Role.coil, cut: 120)
    ..turn(steel, const [(-13, 0), (-13, 17), (0, 20), (12, 17), (12, 3), (10, 3), (10, 15), (0, 18), (-11, 15), (-11, 0)], at: p(98, -52, 25), axis: V.up, soft: .6)
    ..turn(rubber, const [(-.8, 0), (-.8, 18), (.8, 18), (2, 10), (2, 0)], at: p(98, -52, 25), axis: V.up, soft: .3)
    ..rod(steel, p(98, -50, 25), p(98, -14, 25), 1.8)
    ..rod(steel, p(98, -65, 25), p(98, -76, 25), 2.6);
  k.coiled(p(98, -62, 25), p(98, -53, 25), 8, 1.1, job: 'يرجّع الباب على وضع التبريد.', turns: 3);
  final soot = k('soot', 'السخام', 'مو قطعة: يغطي الأنابيب من داخل ويعزل الحرارة.', 'يضعّف التبريد ويسد المبرد بالتدريج.', Role.friction);
  final dice = math.Random(5);
  for (var i = 0; i < 44; i++) {
    final a = dice.nextDouble() * 2 * math.pi, q = 14 + dice.nextDouble() * 8;
    soot.ball(dark, p(-79.6, math.cos(a) * q, math.sin(a) * q), 1.2 + dice.nextDouble() * 1.6, sides: 6, flat: .5, axis: s);
  }
  k('sensor', 'حساس الحرارة', 'يقيس حرارة الغاز بعد التبريد.', 'يتغطى بالسخام فيقرا متأخر.', Role.sense)
    ..rod(steel, p(-96, 10), p(-96, 24), 2.4)
    ..nut(steel, 16, 24, 8, at: p(-96, 0), axis: V.up)
    ..rod(dark, p(-96, 24), p(-96, 40), 5);
  for (final (id, a, b, c) in const [('shell', 0.0, -52.0, 0.0), ('water', 0.0, -26.0, 0.0), ('tubes', 0.0, 44.0, 0.0), ('fins', 0.0, 44.0, 44.0), ('ports', 0.0, 66.0, -20.0), ('ends', 0.0, 0.0, 0.0), ('soot', -34.0, 0.0, 0.0), ('flap', 40.0, 0.0, 0.0), ('actuator', 40.0, -14.0, 0.0), ('spring', 74.0, -14.0, 0.0), ('sensor', 0.0, 30.0, 0.0)]) {
    k[id].piece.away = p(a, b, c);
  }
  k
    ..way('exhaust', [p(-160, 0), p(-110, 0), p(-84, 7, 10), p(-70, 7, 14), p(70, 7, 14), p(86, 5, 8), p(112, 0), p(160, 0)])
    ..way('water', [p(-94, 76, -30), p(-60, 66, -16), p(-52, 40, -12), p(-52, 6, -4), p(-26, -16, 8), p(0, 10, 8), p(26, -16, 8), p(52, 6, -4), p(52, 40, -12), p(94, 76, -30)]);
}

void _exhaustFlap(Work k) {
  const s = Work.side, d = Work.near;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  final turn = const Sway(V.zero, V.up, 1.35, speed: .6);
  k.axis = s;
  k('pipe', 'أنبوب العادم', 'البوابة تركب بنصه.', 'ينشق أو يصدي يم اللحام.', Role.passage, cut: 150).turn(steel, const [(-90, 27), (-90, 29), (-24, 29), (-20, 31), (20, 31), (24, 29), (90, 29), (90, 27), (22, 27), (18, 29), (-18, 29), (-22, 27)], sides: 48, soft: .6);
  k('plate', 'البوابة', 'قرص يلف ربع دورة ويضيّق العادم.', 'تعلگ من الصدأ والكربون.', Role.move, motion: turn)
    ..disc(iron, -1.2, 1.2, 26.4, sides: 44, soft: .3)
    ..box(iron, p(3, 0), const V(5, 44, 9), axes: (s, V.up, d), cut: 1);
  k('shaft', 'المحور', 'يوصل حركة الموتور للبوابة.', 'يصدي بجلبته فالموتور ما يكدر يلفه.', Role.bearing, motion: turn).rod(steel, p(0, -38), p(0, 62), 4, sides: 16);
  k('bushes', 'الجلبات', 'تمسك المحور وتسد الغاز.', 'تتآكل فيطلع صوت تنفيس وطگطگة.', Role.seal, cut: 116)
    ..ring(gold, 31, 42, 4.2, 8, at: V.zero, axis: V.up)
    ..ring(gold, -42, -31, 4.2, 8, at: V.zero, axis: V.up)
    ..ring(iron, 29, 43, 8, 12, at: V.zero, axis: V.up)
    ..ring(iron, -44, -29, 8, 12, at: V.zero, axis: V.up);
  k('shield', 'صاج الحرارة', 'يحمي الموتور من حرارة الأنبوب.', 'ينفك فالموتور يذوب.', Role.body)
    ..disc(steel, 46, 47.4, 34, at: V.zero, axis: V.up, sides: 40)
    ..rod(steel, p(-26, 30), p(-26, 46), 2.4)
    ..rod(steel, p(26, 30), p(26, 46), 2.4);
  k('coupling', 'الوصلة النابضية', 'تنقل اللف وما تنقل الحرارة.', 'ترتخي فتسمع رنين.', Role.spring, motion: turn).spring(steel, p(0, 48), p(0, 58), 7, 1.3, turns: 3);
  k('house', 'علبة الموتور', 'تحمي التروس من الماي والتراب.', 'يدخلها ماي من فيشتها.', Role.body, cut: 1).crate(dark, p(18, 78), const V(84, 36, 50), 2.4, gone: const [V.up, V.right], axes: (s, V.up, d));
  k('sector', 'الترس الجبير', 'مربوط بالمحور ويلف البوابة.', 'أسنانه تنبري فتسمع تكتكة.', Role.gear, motion: turn).cog(white, 66, 72, 19, 36, hole: 4, at: V.zero, axis: V.up);
  k('middle', 'الترس الوسطي', 'يقلل السرعة ويزيد العزم.', 'ينكسر سنه إذا البوابة عالگة.', Role.contact, motion: Sway(p(24, 0, 9), V.up, -5.2, speed: .6))
    ..cog(white, 73, 79, 13, 24, hole: 1.6, at: p(24, 0, 9), axis: V.up)
    ..cog(white, 66, 73, 6, 10, hole: 1.6, at: p(24, 0, 9), axis: V.up);
  k.motor(p(64, 76, -7), s * -1, 10, 28, shaft: 28, turns: 'التروس', speed: 2.4);
  k.worm(k['armature'], p(34, 76, -7), p(12, 76, -7), 3.4);
  k('sensor', 'حساس المكان', 'يخبر الكمبيوتر وين وصلت البوابة.', 'يدخله ماي فيقرا مكان غلط.', Role.sense)
    ..ring(red, 72.6, 76, 4.4, 9, at: V.zero, axis: V.up)
    ..box(board, p(0, 80), const V(30, 1.4, 24), axes: (s, V.up, d), cut: .1)
    ..box(dark, p(0, 78.6), const V(6, 1.4, 6), axes: (s, V.up, d), cut: .1);
  k.plug(p(68, 78, 8), s, on: 'house', wiring: 'سلكين للموتور، 5 فولت، أرضي، وإشارة المكان.', pins: 5);
  for (final (id, x, y, z) in const [
    ('pipe', 0.0, -40.0, 0.0), ('bushes', -66.0, -30.0, 0.0), ('plate', 60.0, -28.0, 40.0), ('shaft', 60.0, -10.0, 0.0), ('shield', -66.0, 0.0, 0.0), ('coupling', -66.0, 20.0, 0.0), ('sector', -40.0, 34.0, 0.0), ('sensor', -40.0, 62.0, 0.0), //
    ('middle', 0.0, 40.0, 10.0), ('can', 24.0, 40.0, 0.0), ('house', 10.0, 0.0, 0.0), ('plug', 30.0, 0.0, 0.0), ('wires', 30.0, 0.0, 0.0),
  ]) {
    k[id].piece.away = p(x, y, z);
  }
  k['armature'].piece.away = p(-6, 66, 10);
  k
    ..way('exhaust', [p(-150, 0), p(-60, 6, 10), p(-14, 12, 16), p(14, 10, 18), p(60, 4, 10), p(150, 0)])
    ..way('exhaust', [p(-150, -4), p(-60, -10, 8), p(-10, -14, 16), p(20, -12, 16), p(60, -6, 8), p(150, -4)]);
}

void _secondAir(Work k) {
  const s = Work.side, d = Work.near;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  k.axis = s;
  k('filter', 'فلتر المدخل', 'ينظف الهواء قبل المضخة.', 'ينسد أو يتبلل فالهواء يقل.', Role.filter, cut: 150)
    ..ring(paper, -84, -66, 12, 30, soft: 1.4)
    ..ring(dark, -88, -84, 6, 32, soft: .8);
  k('volute', 'غلاف المروحة', 'يجمع الهواء ويدفعه للمخرج.', 'ينشق فالهواء يضيع والصوت يعلى.', Role.passage, cut: 150)
    ..turn(dark, const [(-64, 14), (-64, 34), (-58, 46), (-40, 46), (-34, 40), (-34, 12), (-37, 12), (-37, 38), (-42, 43), (-56, 43), (-61, 33), (-61, 14)], sides: 48, soft: .8)
    ..rod(dark, p(-49, 34, -18), p(-49, 70, -18), 11, sides: 24);
  final spin = const Spin(V.zero, s, 2.4);
  k('wheel', 'المروحة', 'تندار آلاف الدورات وتدفع هواء هواي.', 'ريشها ياكله الصدأ إذا دخل ماي.', Role.move, motion: spin)
    ..turn(alloy, const [(-40, 0), (-40, 34), (-42, 34), (-44, 12), (-52, 6), (-52, 0)], soft: .4)
    ..blades(alloy, V.zero, s, 9, 34, -56, -42, 13, sweep: -38, thick: 1.2, foot: (t) => -57 + 6 * t);
  k.motor(p(-30, 0), s, 27, 72, shaft: 0, turns: 'المروحة', speed: 2.4);
  k['armature'].rod(steel, p(-52, 0), p(-28, 0), 3.4);
  k('mount', 'قواعد المطاط', 'تعزل صوت المضخة عن الشاصي.', 'تنكسر فتسمع هدير أول التشغيل.', Role.spring);
  for (final x in [-20.0, 30.0]) {
    k['mount']
      ..box(steel, p(x, -31), const V(14, 3, 36), axes: (s, V.up, d), cut: .8)
      ..rod(rubber, p(x, -44), p(x, -33), 7)
      ..rod(steel, p(x, -52), p(x, -44), 2.6);
  }
  k('hose', 'هوز الهواء', 'يوصّل المضخة بالصمام.', 'ينشق فيطلع صفير قوي أول التشغيل.', Role.wire).pipe(rubber, [p(-49, 68, -18), p(-49, 86, -18), p(-30, 100, -14), p(20, 102, -6), p(48, 98)], 12, sides: 18, steps: 24);
  // the valve that lets the air into the exhaust
  final at = p(76, 92);
  k
    ..at = at
    ..axis = V.up;
  k('body', 'جسم الصمام', 'يوصّل الهواء لمجمّع العادم.', 'ياكله العادم فما يسد.', Role.body, cut: 128)
    ..turn(alloy, const [(-46, 9), (-46, 15), (-22, 17), (18, 20), (20, 24), (24, 24), (24, 8), (18, 8), (16, 16), (-10, 14), (-16, 9)], soft: .8)
    ..rod(alloy, at + s * -14, at + s * -30, 13, sides: 22);
  k('disc', 'قرص الصمام', 'يفتح للهواء ويسد على العادم حتى ما يرجع.', 'يعلگ مفتوح، فالعادم والماي يوصلون للمضخة ويخربوها.', Role.seal, motion: const Slide(V.up, 6, speed: .6))
    ..turn(gold, const [(-20, 0), (-20, 11), (-17, 13), (-15, 13), (-15, 3), (30, 3), (30, 0)], soft: .3)
    ..disc(rubber, -15, -12.6, 12);
  k('diaphragm', 'الحجاب', 'الفاكيوم أو ملف كهرباء يرفعه فيفتح الصمام.', 'ينشق فالصمام ما يفتح ويطلع كود الكمية قليلة.', Role.coil, cut: 128, motion: const Slide(V.up, 6, speed: .6)).turn(rubber, const [(26, 3), (26, 13), (23.4, 18), (23.4, 23), (25, 23), (28, 13), (28, 3)], soft: .3);
  k('cap', 'غطاء الحجاب', 'بيه وصلة الفاكيوم.', 'وصلته تنكسر.', Role.pins, cut: 128)
    ..turn(steel, const [(25, 24), (28, 24), (46, 17), (46, 0), (44.4, 0), (44.4, 16), (27, 22)], soft: .6)
    ..rod(steel, at + V.up * 46, at + V.up * 56, 2.8);
  k.coiled(at + V.up * 30, at + V.up * 43, 9, 1.2, job: 'يسد الصمام من يطفي النظام.', turns: 3);
  k('gasket', 'الگازگيت', 'يسد بين الصمام ومجمّع العادم.', 'ينفّس فتسمع طگطگة والمحرك بارد.', Role.friction, cut: 128)
    ..ring(copper, -48.4, -46.2, 9, 22)
    ..ring(iron, -58, -48.6, 9, 24, soft: 1);
  k
    ..at = V.zero
    ..axis = s;
  k.plug(p(43, 0), s, on: 'can', wiring: 'سلكين سميكين من ريليه خاص، لأن التيار عالي.', size: 1.1);
  for (final (id, x, y, z) in const [('filter', -50.0, 0.0, 0.0), ('volute', -30.0, 0.0, 0.0), ('wheel', -20.0, -60.0, 20.0), ('can', 10.0, 0.0, 0.0), ('mount', 10.0, -30.0, 0.0), ('hose', -40.0, 40.0, 0.0), ('body', 26.0, 10.0, 0.0), ('gasket', 26.0, -4.0, 0.0), ('disc', 70.0, 30.0, 0.0), ('diaphragm', 26.0, 34.0, 0.0), ('spring', 26.0, 42.0, 0.0), ('cap', 26.0, 58.0, 0.0), ('plug', 26.0, 0.0, 0.0), ('wires', 26.0, 0.0, 0.0)]) {
    k[id].piece.away = p(x, y, z);
  }
  k['armature'].piece.away = p(10, -64, 20);
  k.way('air', [p(-130, 0), p(-90, 0, 6), p(-62, 0, 8), p(-50, 20, 26), p(-49, 50, 0), p(-49, 80, -18), p(-10, 101, -10), p(50, 96), p(74, 84, 8), p(76, 60), p(76, 20)]);
}

void _canister(Work k) {
  const x = V.front, z = V.right;
  k('box', 'العلبة', 'بلاستك مسدود، غالباً يم الخزان.', 'تنشق من حجر أو ضربة فيطلع كود تسريب.', Role.body, cut: 1).crate(dark, V.zero, const V(170, 90, 80), 3, gone: const [V.up, V.right, V.front]);
  k('wall', 'الحاجز', 'يخلي البخار يمشي طريق أطول داخل الفحم.', 'نادراً يخرب.', Role.contact).box(dark, const V(-14, 0, 0), const V(3, 84, 74), cut: .6);
  final coal = k('coal', 'حبات الفحم الفعّال', 'كيلو منها بيه مسام بگد ملعب، تمسك بخار البنزين.', 'يتشبع ببنزين سائل من التعبئة الزايدة، أو ينطحن وينزل بالهوزات.', Role.passage)
    ..box(dark, const V(-49, -7, -1), const V(64, 52, 72), cut: 2)
    ..box(dark, const V(35, -7, -1), const V(90, 52, 72), cut: 2);
  final dice = math.Random(7);
  for (var i = 0; i < 230; i++) {
    final a = -80 + dice.nextDouble() * 158;
    if ((a + 14).abs() < 5) continue;
    final top = i % 5 < 3;
    final from = top ? V(a, 19.4, -34 + dice.nextDouble() * 68) : V(a, -31 + dice.nextDouble() * 48, 35.4), turn = dice.nextDouble() * 3;
    coal.rod(i % 3 == 0 ? grey : iron, from, from + (top ? V(math.cos(turn), .2, math.sin(turn)) : V(math.cos(turn), math.sin(turn), .2)) * 5, 1.6, sides: 6, cut: 0);
  }
  k('foam', 'الإسفنج', 'يمنع حبات الفحم تطلع للهوزات.', 'يتلف فالفحم يوصل لصمام البيرج ويعلّگه.', Role.filter)
    ..box(paper, const V(-49, 25, -1), const V(64, 5, 72), cut: 1)
    ..box(paper, const V(35, 25, -1), const V(90, 5, 72), cut: 1)
    ..box(paper, const V(-7, -36, -1), const V(150, 5, 72), cut: 1);
  k('plate', 'الصفيحة المثقبة', 'تكبس الفحم وتوزع البخار.', 'تنكسر من الاهتزاز فتسمع خشخشة.', Role.friction).box(steel, const V(35, 29, -1), const V(88, 1.6, 70), cut: .4);
  for (var i = 0; i < 7; i++) {
    for (var j = 0; j < 5; j++) {
      k['plate'].rod(dark, V(-1 + i * 12.0, 29.4, -28 + j * 13.5), V(-1 + i * 12.0, 30.1, -28 + j * 13.5), 2.4, sides: 10, cut: 0);
    }
  }
  final springs = k('springs', 'السبرنگات', 'تبقي الفحم مكبوس حتى ما ينطحن.', 'تصدي وتضعف.', Role.spring);
  for (final a in [8.0, 62.0]) {
    springs.spring(steel, V(a, 30, 0), V(a, 46, 0), 8, 1.2, turns: 4);
  }
  k('lid', 'الغطاء والوصلات', 'بيه وصلة الخزان ووصلة المحرك ووصلة الهواء.', 'وصلته تنكسر من الفك، ويطلع كود تسريب صغير.', Role.seal)
    ..box(dark, const V(0, 49, -16), const V(170, 5, 50), cut: 1.4)
    ..rod(dark, const V(-64, 50, -14), const V(-64, 72, -14), 7)
    ..rod(dark, const V(-32, 50, -14), const V(-32, 72, -14), 5);
  final hoses = k('hoses', 'هوزات البخار', 'واحد من الخزان وواحد لصمام البيرج.', 'تيبس وتتشقق، وهذا أكثر مكان تسريب.', Role.wire)
    ..pipe(green, const [V(-64, 66, -14), V(-64, 88, -14), V(-90, 100, -20), V(-120, 98, -30)], 8.4, sides: 14, steps: 16)
    ..pipe(rubber, const [V(-32, 66, -14), V(-32, 92, -14), V(-20, 112, -26), V(6, 118, -50)], 6.4, sides: 14, steps: 16);
  hoses.piece.away = const V(-20, 78, 0);
  // the valve that closes the canister for the leak test
  final at = const V(46, 52, -14);
  k.at = at;
  k('vent', 'صمام التهوية', 'مفتوح دايماً ويسد بس وقت فحص التسريب.', 'ينسد بالتراب فالبنزين ما ينعبّى بسهولة، أو ما يسد فيطلع كود.', Role.passage, cut: 118)
    ..turn(dark, const [(0, 5), (0, 15), (14, 15), (14, 6), (9, 6), (6, 5)], soft: .6)
    ..rod(dark, at + x * 13 + V.up * 7, at + x * 34 + V.up * 7, 6.4);
  k.solenoid(16, 42, 13, moves: 'يكبس الجلدة على المقعد فيسد الهواء.', stroke: 2.4, speed: .5, foot: 5);
  k('sponge', 'فلتر الهواء', 'ينظف الهواء اللي يدخل للعلبة.', 'ينسد بتراب الشارع، وهذا شائع بجونا.', Role.sense).rod(paper, at + x * 34 + V.up * 7, at + x * 50 + V.up * 7, 13, sides: 24);
  k.plug(at + V.up * 28 + z * 13, z, on: 'frame', wiring: 'سلك 12 فولت وسلك من الكمبيوتر.');
  k.at = V.zero;
  for (final (id, a, b, c) in const [
    ('box', 0.0, -70.0, 0.0), ('wall', 0.0, -52.0, 0.0), ('coal', 0.0, -30.0, 0.0), ('foam', 0.0, 4.0, 0.0), ('plate', 0.0, 16.0, 0.0), ('springs', 0.0, 26.0, 0.0), ('lid', 0.0, 58.0, 0.0), ('vent', 0.0, 72.0, 0.0), ('sponge', 24.0, 72.0, 0.0), //
    ('frame', -30.0, 92.0, 0.0), ('coil', 34.0, 92.0, 0.0), ('plunger', 0.0, 86.0, 0.0), ('spring', 0.0, 96.0, 0.0), ('core', 0.0, 108.0, 0.0), ('plug', -30.0, 92.0, 20.0), ('wires', -30.0, 92.0, 20.0),
  ]) {
    k[id].piece.away = V(a, b, c);
  }
  k
    ..way('vapour', const [V(-120, 98, -30), V(-90, 100, -20), V(-64, 86, -14), V(-64, 30, 0), V(-60, 0, 38), V(-40, -30, 38), V(-14, -38, 38), V(14, -20, 38), V(-6, 30, 20), V(-32, 60, -10), V(-32, 92, -14), V(6, 118, -50)])
    ..way('air', const [V(110, 59, -14), V(80, 59, -14), V(46, 58, -14), V(46, 40, -8), V(44, 20, 38), V(30, -14, 38), V(0, -38, 38)]);
}

/// A small electric valve between two hoses, that lets [what] through.
void switching(Work k, String flow, String what, {String wiring = 'سلك 12 فولت وسلك يقطّعه الكمبيوتر بنبضات سريعة.'}) {
  const s = Work.side;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + Work.near * z;
  k('body', 'جسم الصمام', 'بيه غرفتين ومدخل ومخرج.', 'يتشقق من الحرارة فيهرب $what.', Role.body, cut: 122)
    ..turn(dark, const [(-22, 0), (-22, 18), (16, 18), (16, 4), (6, 4), (6, 3), (3, 3), (3, 12), (-3, 15), (-18, 15), (-18, 0)], soft: .8, sides: 40)
    ..rod(dark, p(-15, -10), p(-44, -10), 6.4)
    ..rod(dark, p(-40, -10), p(-44, -10), 7.6)
    ..rod(dark, p(15, 9), p(44, 9), 6.4)
    ..rod(dark, p(40, 9), p(44, 9), 7.6);
  k('seat', 'مقعد الصمام', 'حافة يكبس عليها القلب ويسد.', 'توصله حبة فحم أو وسخ فما يسد زين.', Role.passage, cut: 122).turn(gold, const [(-1, 3), (-1, 6), (2.6, 8), (2.6, 3)], soft: .2);
  k('pad', 'الجلدة على القلب', 'مطاط يسد المقعد بدون صوت.', 'تيبس أو تنبري فيهرب $what والسلانسيه يتخربط.', Role.seal, motion: const Slide(V.up, 3, speed: 1.6, hard: true)).disc(rubber, 3, 6, 7, soft: .5);
  k.solenoid(18, 52, 17, moves: 'يرتفع فيفتح الطريق، وينزل فيسد.', stroke: 3, speed: 1.6, foot: 12);
  k('screen', 'المصفي', 'يمنع الوسخ يوصل للمقعد.', 'ينسد فالكمية تقل.', Role.filter, cut: 122)
    ..ring(paper, -17, -4, 9, 11, soft: .3)
    ..disc(steel, -17.6, -16.6, 11, soft: .1);
  k('damper', 'مخمّد الصوت', 'مطاط يهدّي صوت التكتكة.', 'ينبري فتسمع طگطگة من الصمام وهي طبيعية.', Role.friction, cut: 122).ring(rubber, 16.4, 18, 6, 17, soft: .3);
  final cap = k('cap', 'الغلاف وأذن التثبيت', 'يحمي الملف ويثبت الصمام.', 'ينكسر من الاهتزاز.', Role.bearing, cut: 130)
    ..turn(dark, const [(17, 17.2), (17, 19), (54, 19), (56, 16), (56, 0), (53, 0), (53, 17.2)], soft: .7, sides: 40)
    ..box(steel, p(0, 34, -24), const V(18, 28, 2.4), axes: (s, V.up, Work.near), cut: .8);
  k.bolt(cap, p(0, 42, -22.8), Work.near, 2.6, 14);
  k.plug(p(18, 42), s + V.up * .2, on: 'cap', wiring: wiring);
  final hose = k('hoses', 'الهوزات', 'توصّل الصمام بالنظام.', 'تيبس وتتشقق فيدخل هواء.', Role.wire)
    ..pipe(rubber, [p(-38, -10), p(-54, -10), p(-76, -14, -4), p(-92, -30, -8)], 8.4, sides: 14, steps: 14)
    ..pipe(rubber, [p(38, 9), p(54, 9), p(76, 4, -4), p(92, -12, -8)], 8.4, sides: 14, steps: 14);
  k.line(['screen', 'body', 'seat', 'pad', 'plunger', 'spring', 'core'], gap: 8, stays: 'body');
  for (final (id, a, b) in const [('damper', 0.0, 62.0), ('frame', -46.0, 32.0), ('coil', 46.0, 32.0), ('cap', 0.0, 84.0), ('plug', 14.0, 84.0), ('wires', 14.0, 84.0)]) {
    k[id].piece.away = p(a, b);
  }
  k['damper'].piece.away = p(-46, 20);
  hose.piece.away = V.zero;
  k.way(flow, [p(-92, -30, -8), p(-60, -11), p(-14, -10, 6), p(-6, -8, 8), p(0, 0, 3), p(0, 2.8, 6), p(8, 9, 9), p(20, 9, 4), p(60, 8), p(92, -12, -8)]);
}
