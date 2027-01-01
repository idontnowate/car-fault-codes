import 'dart:math' as math;

import 'stock.dart';
import 'work.dart';

/// Where the electricity comes from and goes to, and the computers.
final electricParts = [
  const Inside(
    'battery', 'البطارية', _battery,
    works: 'ست خلايا، كل خلية 2.1 فولت، يصيرن 12.6. صفايح رصاص بالحامض، ومن تاخذ منها كهرباء يتكون عليها ملح أبيض، والشحن يرجّعه.',
    checks: [
      'والمحرك طافي من ساعات: 12.6 فولت مليانة، 12.2 نص، أقل من 12 فارغة.',
      'والمحرك شغّال: 13.8 إلى 14.7 فولت. أقل يعني الدينمو.',
      'وقت السلف لا تنزل عن 9.6 فولت.',
      'نظّف الأقطاب من البودرة البيضا والخضرا وشدها زين.',
    ],
  ),
  const Inside(
    'alternator', 'الدينمو', _alternator,
    works: 'القايش يلف الدوّار، والدوّار مغناطيس كهربائي. مغناطيسه يمر على ملفات الستيتر فتطلع كهرباء متغيّرة، والدايودات تعدلها، والريگوليتر يثبت الفولتية.',
    checks: [
      'قيس على البطارية: 13.8 إلى 14.7 فولت والمحرك شغّال.',
      'شغّل الإنارة والمكيّف: ما لازم تنزل عن 13.5.',
      'لمبة البطارية تشتغل خفيف: دايود أو فحمات.',
      'ونين يصعد وية الدوران: البيرنگ أو القايش.',
    ],
  ),
  const Inside(
    'starter', 'السلف', _starter,
    works: 'تدير السويچ فالملف يسحب القلب. القلب يدفع الترس على فلاي ويل المحرك ويسد تماس جبير، فالموتور يلف المحرك.',
    checks: [
      'طگة وحدة وما يلف: البطارية أو أقطابها أول شي، وبعدها تماس السلف.',
      'يلف بسرعة والمحرك ما يلف: الكلتش مال الترس.',
      'شيّك التأريض بين المحرك والبدي.',
      'التيار الطبيعي 100 إلى 200 أمبير حسب المحرك.',
    ],
  ),
  const Inside(
    'relay', 'الريليه والفيوز', _relay,
    works: 'تيار صغير يمر بالملف فيصير مغناطيس ويسحب الذراع، فيسد تماس يمرر تيار جبير. يعني مفتاح صغير يتحكم بحمل ثقيل.',
    checks: [
      'بدّله بواحد يشبهه من نفس العلبة وجرّب. أسرع فحص.',
      'اسمع الطگة من يشتغل.',
      'الملف بين 85 و86: غالباً 50 إلى 120 أوم.',
      'فيوز محروق مرتين يعني تماس. لا تركّب أجبر منه.',
    ],
  ),
  const Inside(
    'harness', 'الأسلاك والفيشات والتأريض', _harness,
    works: 'الكمبيوتر يدز 5 فولت ثابتة للحساسات، والحساس يرجّع جزء منها. أي سلك مجروح أو تأريض وسخ يغيّر الرقم، فيطلع كود لحساس سليم.',
    checks: [
      'افتح الفيشة وشوف: خضار، ماي، دبوس راجع لورا.',
      'هز الواير والمحرك شغّال وراقب القراءة.',
      'هبوط التأريض وهو شغّال لازم أقل من 0.1 فولت.',
      'خط 5 فولت نازل؟ افصل الحساسات واحد واحد لحد ما يرجع.',
    ],
  ),
  const Inside(
    'network', 'شبكة السيارة (CAN)', _network,
    works: 'سلكين مجدولين يمرون على كل الكمبيوترات. كل واحد يحچي وياهم والباقي يسمع. بكل نهاية مقاومة 120 أوم حتى الإشارة ما ترجع.',
    checks: [
      'والبطارية مفصولة قيس بين 6 و14 بفيشة الفحص: لازم 60 أوم.',
      '120 أوم يعني نهاية مقطوعة، وقريب من صفر يعني تماس.',
      'أكواد U هواي سوة: الفولتية أو التأريض أو الشبكة، مو كل الكمبيوترات.',
      'شيل الجهاز الإضافي (تتبّع، صوت) وجرّب.',
    ],
  ),
  const Inside(
    'ecu', 'كمبيوتر المحرك', _engineComputer,
    works: 'يقرا الحساسات، يحسب بأجزاء من الثانية، ويأمر البخاخات والبلكات والصمامات. برنامجه بذاكرة ما تنمسح، وكل خرج وراه ترانزستور.',
    checks: [
      'قبل ما تحكم عليه: التغذية والتأريض والفيوزات.',
      'شم اللوحة وشوف المكثفات: حرق أو نفخ.',
      'ماي داخل الفيشة أكثر سبب لتلفه.',
      'أي تبديل يحتاج برمجة وتعريف على السيارة.',
    ],
  ),
  const Inside(
    'key', 'المفتاح والمنع (الإموبلايزر)', _key,
    works: 'داخل المفتاح شريحة ما تحتاج بطارية. الحلقة يم السويچ تشحنها بالهواء فتدز رمزها. إذا الرمز صح السيارة تشتغل، وإذا لا تنطفي بثانية أو ثانيتين.',
    checks: [
      'لمبة المفتاح ترمش: جرّب المفتاح الثاني.',
      'بطارية الريموت 3 فولت، والسيارة تشتغل حتى لو خلصت، قرّبه من السويچ.',
      'شيل باقي المفاتيح والمعدن من يمه.',
      'المفتاح الجديد لازم يتعرّف بجهاز.',
    ],
  ),
  const Inside(
    'cluster', 'الطبلون', _cluster,
    works: 'يستلم السرعة والدوران والحرارة من الشبكة. كل إبرة يحركها موتور خطوات صغير، واللمبات LED، والشاشة تعرض الباقي.',
    checks: [
      'سد السويچ وافتحه: كل الإبر لازم تصفّر وترجع.',
      'إبرة وحدة تعلگ: موتورها. كلهن سوة: التغذية أو الشبكة.',
      'لمبة المحرك ما تشتغل بالبداية؟ أحد شالها حتى يخفي عطل.',
      'العداد ما يتصفّر ولا يتغيّر، وقارنه بالفحص الفني.',
    ],
  ),
  const Inside(
    'speaker', 'السماعة', _speaker,
    works: 'التيار يمر بملف الصوت داخل مغناطيس فيتحرك قدام وورا، ويسحب وياه المخروط، والمخروط يحرّك الهواء.',
    checks: [
      'قيس المقاومة: غالباً 2 إلى 4 أوم.',
      'خشخشة: المخروط مشقوق أو الملف يحك.',
      'سماعة وحدة ساكتة: بدّل مكانها حتى تعرف هي لو السلك.',
      'السلك ينقطع بمفصل الباب.',
    ],
  ),
  const Inside(
    'switch', 'مفتاح الدواسة', _pedalSwitch,
    works: 'من تدوس الدواسة يطلع الدبوس فيتبدل التماس. واحد يشغّل لمبات البريك والثاني يخبر الكمبيوتر، ولازم الاثنين يتفقون.',
    checks: [
      'خلي أحد يشوف لمبات البريك وأنت تدوس وتشيل.',
      'لمبات البريك تبقى شغّالة: العيار أو المطاطة الصغيرة وقعت من الدواسة.',
      'مثبت السرعة ما يشتغل؟ أول شي هذا المفتاح.',
      'رخيص وسهل، وعياره يهم.',
    ],
  ),
];

void _battery(Work k) {
  const x = V.front;
  k.grain = .18;
  k('case', 'العلبة', 'بلاستك مقسوم ست غرف.', 'تنتفخ من شحن زايد أو تتشقق من برد.', Role.body, cut: 1).crate(dark, const V(0, 0, 0), const V(246, 130, 118), 3, gone: const [V.up, V.right]);
  for (var i = 1; i < 6; i++) {
    k['case'].box(dark, V(-120 + i * 40.0, -6, -2), const V(2, 116, 110), cut: 0);
  }
  k('acid', 'الحامض', 'ماي وحامض الكبريتيك، ومنه تمشي الكهرباء بين الصفايح.', 'ينقص بالحر فتنكشف الصفايح وتموت.', Role.passage).box(blue, const V(0, -30, -24), const V(226, 62, 44), cut: 0);
  final plus = k('plus', 'الصفايح الموجبة', 'أوكسيد الرصاص، لونه بني.', 'تتفتت وتنزل بالقاع وتسوي تماس.', Role.heater), minus = k('minus', 'الصفايح السالبة', 'رصاص إسفنجي رمادي.', 'يتجمع عليها ملح أبيض من ترك السيارة أسابيع.', Role.coil), sep = k('sep', 'العوازل', 'تمنع الموجب يلزگ بالسالب وتخلي الحامض يعبر.', 'تنثقب فالخلية تموت: 10.5 فولت بدل 12.6.', Role.filter);
  final straps = k('straps', 'جسور الرصاص', 'توصّل صفايح كل خلية والخلايا ببعض.', 'ينكسر لحامها من الرجّات، فتشتغل وتقطع فجأة.', Role.contact);
  for (var i = 0; i < 6; i++) {
    final at = -120 + i * 40.0 + 20;
    for (var j = 0; j < 7; j++) {
      (j.isEven ? minus : plus).box(j.isEven ? grey : copper, V(at - 15 + j * 5.0, -14, 0), V(1.8, 88, j.isEven ? 100 : 96), cut: 0);
      if (j < 6) sep.box(white, V(at - 12.5 + j * 5.0, -13, 0), const V(.8, 92, 104), cut: 0);
    }
    straps
      ..box(steel, V(at, 34, 34), const V(33, 6, 9), cut: 1)
      ..box(steel, V(at, 34, -34), const V(33, 6, 9), cut: 1);
    if (i < 5) straps.box(steel, V(at + 20, 40, i.isEven ? 34 : -34), const V(20, 8, 8), cut: 1);
  }
  k('lid', 'الغطاء', 'ملحوم على العلبة وبيه فتحات تنفيس.', 'فتحة التنفيس تنسد فتنتفخ البطارية.', Role.seal, cut: 1)
    ..box(dark, const V(0, 70, -40), const V(250, 10, 40), cut: 2)
    ..box(dark, const V(0, 70, 20), const V(250, 10, 80), cut: 2, gone: true);
  final caps = k('caps', 'أغطية الخلايا', 'منها ينضاف ماي مقطّر بالأنواع القديمة.', 'لا تحط ماي حنفية.', Role.pins);
  for (var i = 0; i < 6; i++) {
    caps.rod(amber, V(-100 + i * 40.0, 74, -38), V(-100 + i * 40.0, 80, -38), 8, sides: 18);
  }
  final posts = k('posts', 'الأقطاب', 'رصاص، الموجب أثخن من السالب.', 'يرتخون فالسيارة تقطع والشحن يخربط.', Role.bearing);
  posts
    ..rod(steel, const V(-98, 38, -34), const V(-98, 96, -34), 8.6, r2: 7.8, sides: 24)
    ..rod(steel, const V(98, 38, -34), const V(98, 96, -34), 7.8, r2: 7, sides: 24);
  final clamps = k('clamps', 'الكلامبات', 'تمسك الواير على القطب.', 'بودرة بيضا أو خضرا تمنع الكهرباء.', Role.friction);
  for (final (a, stuff) in const [(-98.0, red), (98.0, dark)]) {
    clamps
      ..ring(steel, 80, 92, 8.8, 14, at: V(a, 0, -34), sides: 28, soft: .8)
      ..box(steel, V(a, 86, -18), const V(12, 11, 10), cut: 1.4)
      ..pipe(stuff, [V(a, 86, -12), V(a * 1.06, 90, 14), V(a * 1.2, 80, 60), V(a * 1.25, 50, 90)], 6.4, sides: 14, steps: 18);
  }
  final rust = k('salt', 'الأملاح', 'مو قطعة: تتكون من تسرّب الحامض.', 'اغسلها بماي حار وكاربونات.', Role.gear), dice = math.Random(4);
  for (var i = 0; i < 16; i++) {
    rust.ball(i % 3 == 0 ? green : white, V(98 + 13 * (dice.nextDouble() - .5) * 2, 78 + dice.nextDouble() * 5, -34 + 13 * (dice.nextDouble() - .5) * 2), 2 + dice.nextDouble() * 1.6, sides: 7);
  }
  k('sensor', 'حساس البطارية', 'يقيس التيار والفولتية والحرارة ويخبر الكمبيوتر شگد بيها.', 'ينراد تعريف البطارية الجديدة عليه.', Role.sense)
    ..box(dark, const V(98, 96, -4), const V(24, 12, 22), cut: 2)
    ..box(gold, const V(98, 103, -4), const V(12, 1, 8), cut: .2);
  k.plug(const V(110, 96, -4), x, on: 'sensor', wiring: 'سلك LIN للكمبيوتر وتغذية.');
  for (final (id, y, z, a) in const [('case', -60.0, 0.0, 0.0), ('acid', -60.0, 70.0, 0.0), ('minus', 0.0, 0.0, 0.0), ('plus', 0.0, 76.0, 0.0), ('sep', 0.0, 38.0, 0.0), ('straps', 46.0, 0.0, 0.0), ('lid', 66.0, 0.0, 0.0), ('caps', 96.0, 0.0, 0.0), ('posts', 66.0, 0.0, 0.0), ('clamps', 100.0, 0.0, 0.0), ('salt', 100.0, 0.0, 0.0), ('sensor', 108.0, 0.0, 20.0), ('plug', 108.0, 0.0, 30.0), ('wires', 108.0, 0.0, 30.0)]) {
    k[id].piece.away = V(a, y, z);
  }
}

void _alternator(Work k) {
  const s = Work.side;
  k
    ..axis = s
    ..grain = .16;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + Work.near * z;
  final turn = const Spin(V.zero, s, 1.3);
  k('pulley', 'البكرة', 'القايش يلفها. وبالأنواع الحديثة بيها كلتش أحادي يهدّي القايش.', 'كلتشها يعلگ فتسمع صرير وية الطفي.', Role.gear, motion: turn)
    ..turn(steel, [(-98, 9), (-98, 30), for (var i = 0; i < 6; i++) ...[(-95.0 + i * 4, 30), (-93.0 + i * 4, 26)], (-71, 30), (-68, 30), (-68, 9)], sides: 40, soft: .2)
    ..nut(steel, -106, -98, 12);
  k('front', 'الغطاء الأمامي', 'ألمنيوم يشيل البيرنگ ويتربط بالمحرك.', 'تنكسر أذنه فينعوج القايش.', Role.body, cut: 132)
    .turn(alloy, const [(-62, 18), (-62, 34), (-56, 58), (-42, 70), (-22, 72), (-22, 68), (-40, 66), (-52, 55), (-57, 34), (-57, 18)], sides: 52, soft: 1);
  k('bearing', 'البيرنگ الأمامي', 'يشيل شد القايش.', 'أول شي يخلص: ونين يصعد وية الدوران.', Role.bearing);
  k.bearing(k['bearing'], p(-59, 0), s, 9, 18, 9);
  k('shaft', 'المحور', 'يحمل الدوّار.', 'ينخدش مكان البيرنگ.', Role.pins, motion: turn).rod(steel, p(-100, 0), p(66, 0), 8.6, sides: 22);
  final rotor = k('claws', 'أقطاب الدوّار', 'مخالب فولاذ متداخلة: شمال وجنوب.', 'ترتخي فتحك بالستيتر.', Role.magnet, motion: turn);
  for (final (a, off, stuff) in const [(-1.0, 0.0, iron), (1.0, math.pi / 6, steel)]) {
    rotor.shape(stuff, a < 0 ? -38 : 24, a < 0 ? -28 : 34, (t) => 34 + 11 * math.max(0.0, math.cos((t - off) * 6)), (_) => 9, whole: true, sides: 84);
    for (var i = 0; i < 6; i++) {
      final v = V.up.turned(s, off + i * math.pi / 3), t = s.cross(v), root = a * 31, tip = a * -22;
      rotor.plate(stuff, [s * root + v * 45 + t * 11, s * root + v * 45 - t * 11, s * tip + v * 45 - t * 4, s * tip + v * 45 + t * 4], v * 7, soft: true);
    }
  }
  k.coil(-26, 22, 11, 36, id: 'field', name: 'ملف الدوّار', job: 'كهرباءه تصير مغناطيس. كل ما زادت زاد الشحن.', trouble: 'ينقطع فالدينمو ما يشحن أبداً. مقاومته 2 إلى 5 أوم.', turns: 10, layers: 6, cut: 120);
  k('stator', 'حديد الستيتر', 'صفايح حديد رفيعة تركّز المغناطيس.', 'ينحك إذا البيرنگ خلص.', Role.friction, cut: 128)
    .shape(grey, -20, 16, (_) => 68, (t) => 50 + 7 * ((math.cos(t * 36) * 3).clamp(-1.0, 1.0) + 1) / 2, sides: 216);
  final coils = k('coils', 'ملفات الستيتر', 'ثلاث مجاميع، منها تطلع الكهرباء.', 'تحترق من حمل زايد أو تماس.', Role.coil, cut: 128);
  final (from, to) = coils.gap(s);
  final (_, u, w) = around(s);
  for (var i = 0; i < 36; i++) {
    // none in the opening
    final a = i * math.pi / 18;
    if ((a + .5 - from) % (2 * math.pi) < to - from + .5) continue;
    V at(double angle, double r, double h) => (u * math.cos(angle) + w * math.sin(angle)) * r + s * h;
    coils
      ..pipe(copper, [at(a, 56, -20), at(a + .05, 60, -30), at(a + .26, 60, -33), at(a + .47, 60, -30), at(a + .52, 56, -20)], 2.2, sides: 6, steps: 8)
      ..pipe(copper, [at(a, 56, 16), at(a + .05, 60, 26), at(a + .26, 60, 29), at(a + .47, 60, 26), at(a + .52, 56, 16)], 2.2, sides: 6, steps: 8);
  }
  k('rings', 'حلقات الانزلاق', 'نحاس تمشي عليها الفحمات وتوصّل الكهرباء للدوّار.', 'تتوسخ أو تنحفر فالشحن يقطع.', Role.contact, motion: turn)
    ..ring(copper, 44, 50, 8.6, 13, sides: 28, soft: .3)
    ..ring(copper, 53, 59, 8.6, 13, sides: 28, soft: .3)
    ..ring(dark, 50, 53, 8.6, 12, sides: 28, soft: .1);
  final brushes = k('brushes', 'الفحمات', 'كربون يلزگ على الحلقات.', 'تخلص بعد 150 إلى 200 ألف كم. رخيصة وتنبدل وحدها.', Role.friction);
  for (final h in const [47.0, 56.0]) {
    brushes
      ..box(dark, p(h, 21), const V(5, 15, 7), axes: (s, V.up, Work.near), cut: .5)
      ..spring(steel, p(h, 28.6), p(h, 38), 2.6, .5, turns: 5);
  }
  k('regulator', 'الريگوليتر', 'يزيد أو ينقص مغناطيس الدوّار حتى تبقى الفولتية ثابتة.', 'يخرب: 15 أو 16 فولت تحرق اللمبات، أو ما يشحن.', Role.chip)
    ..box(dark, p(51, 45), const V(22, 13, 26), axes: (s, V.up, Work.near), cut: 1.6)
    ..box(alloy, p(51, 53), const V(22, 3, 26), axes: (s, V.up, Work.near), cut: .6);
  final diodes = k('diodes', 'الدايودات', 'ستة صمامات كهربائية تعدل التيار لاتجاه واحد.', 'واحد يخرب فتفرغ البطارية بالليل أو ترجف الإنارة.', Role.heater)..arc(alloy, 44, 48, 26, 58, 130, 330, soft: .4, sides: 34);
  for (var i = 0; i < 6; i++) {
    final a = (148 + i * 33) * math.pi / 180, v = (u * math.cos(a) + w * math.sin(a)) * 42;
    diodes
      ..rod(steel, v + s * 48, v + s * 55, 6, sides: 20)
      ..rod(copper, v + s * 55, v + s * 62, 1.4);
  }
  k('back', 'الغطاء الخلفي', 'بيه فتحات هواء تبرّد الدايودات.', 'ينسد بزيت ووسخ فيحمى الدينمو.', Role.filter, cut: 132)
    .turn(dark, const [(18, 70), (18, 73), (56, 70), (72, 58), (76, 40), (76, 10), (73.4, 10), (73.4, 39), (70, 55.6), (54, 67)], sides: 52, soft: 1);
  k('bearing2', 'البيرنگ الخلفي', 'أصغر من الأمامي.', 'صوت خشن من ورا.', Role.move);
  k.bearing(k['bearing2'], p(66, 0), s, 7, 14, 8);
  k('terminal', 'برغي الشحن B+', 'يروح منه واير سميك للبطارية.', 'صامولته ترتخي فتحمى وتذوب.', Role.wire)
    ..rod(copper, p(48, -48), p(92, -48), 4)
    ..nut(steel, 80, 86, 9, at: p(0, -48), axis: s)
    ..pipe(red, [p(88, -48), p(104, -46), p(116, -62), p(118, -92)], 5.4, sides: 12, steps: 14)
    ..ring(copper, 86, 88.4, 4.2, 9, at: p(0, -48), axis: s);
  k.plug(p(74, 44), s, on: 'regulator', wiring: 'أمر من الكمبيوتر، ولمبة البطارية.', pins: 3);
  k.line(['pulley', 'front', 'bearing', 'claws', 'field', 'stator', 'rings', 'diodes', 'bearing2', 'back'], gap: 14, stays: 'claws');
  final f = k['claws'].piece.away!, st = k['stator'].piece.away!, b = k['diodes'].piece.away!;
  k['field'].piece.away = f - V.up * 96;
  k['coils'].piece.away = st + V.up * 0;
  k['shaft'].piece.away = f + V.up * 96;
  k['brushes'].piece.away = k['rings'].piece.away! + V.up * 24;
  k['regulator'].piece.away = b + V.up * 56;
  k['terminal'].piece.away = b - V.up * 30;
  k['plug'].piece.away = k['wires'].piece.away = b + V.up * 56 + s * 16;
}

void _starter(Work k) {
  const s = Work.side, d = Work.near;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  final turn = const Spin(V.zero, s, 1.6);
  k.motor(p(96, 0), s * -1, 32, 84, shaft: 92, turns: 'ترس السلف', speed: 1.6);
  k('gears', 'تروس التقليل', 'تضاعف العزم 4 أو 5 مرات.', 'تنكسر من رجعة المحرك.', Role.gear, motion: turn)
    ..ring(alloy, -4, 1, 6, 27, axis: s, sides: 40, soft: .4)
    ..cog(steel, 1, 10, 9, 12, hole: 4, axis: s);
  for (var i = 0; i < 3; i++) {
    k['gears'].cog(gold, 1, 10, 9, 13, hole: 3, axis: s, at: V.up.turned(s, i * 2.094) * 17);
  }
  k('ringgear', 'الترس الثابت', 'التروس الصغيرة تمشي بداخله.', 'بلاستك بأنواع منها، ينشق.', Role.friction, cut: 128).cog(dark, 0, 11, 30, 40, hole: 31, inside: true, axis: s);
  k('clutch', 'الكلتش الأحادي', 'يفلت أول ما المحرك يشتغل، حتى المحرك ما يلف السلف.', 'يزحلق: السلف يلف والمحرك واقف.', Role.bearing, cut: 118, motion: turn)
    .turn(steel, const [(-34, 8), (-34, 21), (-14, 21), (-14, 17), (-30, 17), (-30, 8)], axis: s, soft: .6, sides: 36);
  for (var i = 0; i < 6; i++) {
    final v = V.up.turned(s, i * math.pi / 3 + .3) * 14;
    k['clutch'].rod(lamp, v + s * -29, v + s * -16, 2.8, sides: 10);
  }
  const move = Slide(s, -12, speed: .6, hard: true);
  k('pinion', 'ترس السلف', 'يدخل بالفلاي ويل ويلفه.', 'أسنانه تنبري فتسمع صوت حديد.', Role.pins, motion: move).cog(steel, -62, -42, 14, 10, hole: 6, deep: 5, axis: s);
  k('flywheel', 'أسنان الفلاي ويل', 'طوق أسنان حوالين دولاب المحرك.', 'سن مكسور بمكان واحد: مرة يشتغل ومرة لا.', Role.contact).shape(iron, -88, -76, (t) => 170 + 6 * ((math.cos(t * 72) * 2.2).clamp(-1.0, 1.0) + 1) / 2, (_) => 158, at: p(0, -190), axis: s, from: 66, to: 114, sides: 60);
  k('lever', 'الشوكة', 'القلب يسحبها فتدفع الترس لقدام.', 'تنكسر إذا كانت بلاستك.', Role.move, motion: Sway(p(-14, 34), d, -.24, speed: .6))
    ..plate(orange, [p(-10, 58, 0), p(-2, 58, 0), p(-8, 34, 0), p(-20, 12, 0), p(-28, 12, 0), p(-20, 34, 0)], d * 8)
    ..rod(steel, p(-14, 34, -10), p(-14, 34, 10), 3.4);
  k('nose', 'مقدمة السلف', 'ألمنيوم يتربط بالگير.', 'جلبتها تخلص فالترس يميل ويعلگ.', Role.body, cut: 150)
    .turn(alloy, const [(-70, 7), (-70, 20), (-52, 24), (-36, 32), (-6, 36), (12, 36), (12, 33), (-6, 32.6), (-34, 28.6), (-50, 21), (-66, 17), (-66, 7)], axis: s, soft: 1, sides: 44);
  k
    ..at = p(12, 64)
    ..axis = s;
  k.solenoid(2, 48, 20, moves: 'يدفع الترس ويسد التماس الجبير، شغلتين بحركة.', stuck: 'يعلگ أو تماسه يحترق فتسمع طگة وبس.', stroke: 7, speed: .6, foot: 8);
  k('disc', 'قرص التماس', 'نحاس يسد بين البرغيين ويمرر مئات الأمبيرات.', 'يحترق وجهه: طگة وما يلف.', Role.wire, motion: const Slide(s, 5, speed: .6, hard: true))
    ..disc(copper, 54, 57, 12, soft: .4)
    ..disc(steel, 46, 54, 2.4);
  k('cap', 'غطاء التماس', 'يعزل برغي البطارية عن برغي الموتور.', 'يتشقق من الحرارة.', Role.seal, cut: 122).turn(dark, const [(49, 21), (72, 20), (76, 14), (76, 0), (73, 0), (73, 12), (70, 17.4), (49, 17.4)], soft: .8);
  final studs = k('studs', 'براغي الكهرباء', 'فوق من البطارية، وتحت للموتور.', 'ترتخي فتحمى. شدها وهي نظيفة.', Role.heater);
  for (final y in const [8.0, -8.0]) {
    studs
      ..rod(copper, p(72, 64 + y), p(98, 64 + y), 3.6)
      ..rod(copper, p(70, 64 + y), p(74, 64 + y), 5.4, sides: 16)
      ..nut(steel, 72, 77, 7, at: p(12, 64 + y), axis: s);
  }
  studs
    ..pipe(red, [p(96, 72), p(112, 74), p(126, 90), p(128, 116)], 5.6, sides: 12, steps: 14)
    ..pipe(copper, [p(94, 56), p(104, 50), p(104, 36), p(96, 28)], 3, sides: 10, steps: 12);
  k
    ..at = V.zero
    ..axis = V.up;
  k.plug(p(44, 85), V.up, on: 'frame', wiring: 'سلك رفيع من السويچ أو الريليه: 12 فولت وقت التشغيل بس.', up: s, fall: d, pins: 1);
  for (final (id, x, y) in const [('flywheel', -70.0, 0.0), ('pinion', -46.0, 0.0), ('clutch', -30.0, 0.0), ('nose', -50.0, -84.0), ('lever', -40.0, 30.0), ('gears', 0.0, 0.0), ('ringgear', 10.0, -80.0), ('can', 90.0, -76.0), ('armature', 34.0, 0.0), ('magnets', 90.0, -76.0), ('brushes', 90.0, -76.0), ('plunger', -24.0, 60.0), ('spring', -6.0, 60.0), ('coil', 26.0, 40.0), ('frame', 26.0, 100.0), ('core', 50.0, 60.0), ('disc', 60.0, 60.0), ('cap', 96.0, 60.0), ('studs', 120.0, 60.0), ('plug', 26.0, 112.0), ('wires', 26.0, 112.0)]) {
    k[id].piece.away = p(x, y);
  }
}

void _relay(Work k) {
  const s = Work.side, d = Work.near;
  const axes = (s, V.up, d);
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  k('case', 'الغطاء', 'يحمي التماس من التراب والرطوبة.', 'يتشقق فتصدي التماسات.', Role.body, cut: 1).crate(dark, p(0, 14), const V(92, 84, 72), 2.4, gone: const [V.right, V.front], axes: axes);
  k('base', 'القاعدة', 'تمسك الأرجل بمكانها.', 'تذوب من حرارة تيار عالي.', Role.friction).box(dark, p(0, -30), const V(92, 7, 72), axes: axes, cut: 1.4);
  k
    ..at = p(-18, 0)
    ..axis = V.up;
  k.coil(-22, 26, 8, 20, job: 'تيار 0.15 أمبير يخليه مغناطيس.', trouble: 'ينقطع سلكه فما تسمع طگة.', turns: 12, layers: 5, cut: 126);
  k('core', 'القلب الحديد', 'يركّز المغناطيس ويسحب الذراع.', 'يلزگ من مغناطيس باقي.', Role.magnet).disc(steel, -24, 30, 7.4);
  k('yoke', 'حامل الذراع', 'حديد على شكل L يكمّل دائرة المغناطيس.', 'نادراً يخرب.', Role.bearing)
    ..box(iron, p(-44, 2), const V(4, 64, 30), axes: axes, cut: .8)
    ..box(iron, p(-28, -27), const V(36, 4, 30), axes: axes, cut: .8);
  final hinge = p(-42, 36);
  k('arm', 'الذراع المتحرك', 'ينسحب لتحت من يشتغل الملف.', 'يعلگ أو يرتخي فتسمع طگطگة سريعة.', Role.move, motion: Sway(hinge, d, -.075, speed: .7))
    ..box(steel, p(-14, 36), const V(58, 4, 28), axes: axes, cut: .8)
    ..box(copper, p(24, 37), const V(34, 1.6, 12), axes: axes, cut: .3)
    ..rod(gold, p(36, 33), p(36, 41), 5, sides: 20);
  k('spring', 'سبرنگ الرجوع', 'يفتح التماس من تنقطع الكهرباء.', 'يضعف فالريليه يبقى شغّال والبطارية تفرغ.', Role.spring).spring(steel, p(-56 + 6, 30), p(-52 + 2, 2), 3.4, .7, turns: 8);
  k('no', 'تماس التشغيل (87)', 'يسد من يشتغل الريليه ويمرر التيار الجبير.', 'يحترق ويسود فالكهرباء تضعف أو تنقطع.', Role.contact)
    ..rod(gold, p(36, 25), p(36, 28), 5, sides: 20)
    ..box(copper, p(36, 24), const V(13, 2, 12), axes: axes, cut: .3)
    ..box(copper, p(41.6, -2), const V(1.8, 54, 12), axes: axes, cut: .3);
  k('nc', 'تماس الراحة (87a)', 'مسدود والريليه طافي. موجود بالريليه أبو خمس أرجل.', 'يلتحم من شرارة قوية.', Role.seal)
    ..rod(gold, p(36, 44), p(36, 47), 5, sides: 20)
    ..box(copper, p(36, 48), const V(22, 2, 12), axes: axes, cut: .3);
  k('guard', 'المقاومة أو الدايود', 'يمتص شرارة الملف حتى ما تضرب الكمبيوتر.', 'ينكسر فتطلع تشويشات غريبة.', Role.chip)
    ..rod(amber, p(-26, -20, 26), p(-6, -20, 26), 3.6, sides: 16)
    ..rod(red, p(-20, -20, 26), p(-18, -20, 26), 3.8, sides: 16)
    ..rod(green, p(-14, -20, 26), p(-12, -20, 26), 3.8, sides: 16)
    ..rod(steel, p(-34, -20, 26), p(2, -20, 26), .8);
  final legs = k('legs', 'الأرجل', '85 و86 للملف، 30 من البطارية، 87 للحمل.', 'ترتخي بالقاعدة فتحمى وتذوب.', Role.pins);
  for (final (x, z, wide) in const [(-34.0, 18.0, 9.0), (-34.0, -18.0, 9.0), (4.0, 0.0, 12.0), (36.0, 14.0, 12.0), (36.0, -16.0, 12.0)]) {
    legs.box(gold, p(x, -46, z), V(wide, 28, 1.8), axes: axes, cut: .4);
  }
  k('fuse', 'الفيوز', 'أضعف نقطة بالدائرة، يحترق هو ويحميها.', 'محروق يعني أكو تماس. دوّر السبب.', Role.heater, cut: 1)
    ..box(blue, p(98, 4), const V(38, 20, 12), axes: axes, cut: 2)
    ..box(steel, p(86, -20), const V(10, 34, 1.8), axes: axes, cut: .4)
    ..box(steel, p(110, -20), const V(10, 34, 1.8), axes: axes, cut: .4);
  final fuse = k['fuse'];
  fuse.lid!.skins.addAll(fuse.piece.skins);
  fuse.piece.skins.clear();
  fuse
    ..box(blue, p(98, 4, -5), const V(38, 20, 2), axes: axes, cut: .8)
    ..box(steel, p(86, -10), const V(10, 48, 1.8), axes: axes, cut: .4)
    ..box(steel, p(110, -10), const V(10, 48, 1.8), axes: axes, cut: .4)
    ..pipe(lamp, [p(88, 2), p(93, 9), p(98, 2), p(103, 9), p(108, 2)], 1.1, sides: 7, steps: 18);
  for (final (id, x, y, z) in const [('case', 0.0, 84.0, 0.0), ('nc', 40.0, 40.0, 0.0), ('arm', 6.0, 26.0, 0.0), ('spring', -40.0, 0.0, 0.0), ('yoke', -36.0, 0.0, 0.0), ('coil', 0.0, 0.0, 0.0), ('core', 0.0, 0.0, 60.0), ('no', 40.0, 0.0, 0.0), ('guard', 0.0, -10.0, 50.0), ('base', 0.0, -34.0, 0.0), ('legs', 0.0, -60.0, 0.0), ('fuse', 46.0, 0.0, 0.0)]) {
    k[id].piece.away = p(x, y, z);
  }
}

void _harness(Work k) {
  const s = Work.side, d = Work.near;
  const axes = (s, V.up, d);
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  final loom = k('loom', 'الهوز المشرشر', 'بلاستك يحمي الأسلاك من الحرارة والاحتكاك.', 'يتفتت من حرارة المحرك، فتبدي المشاكل.', Role.body, cut: 128);
  loom.turn(dark, [for (var i = 0; i < 16; i++) ...[(-150.0 + i * 5, 13.4), (-147.6 + i * 5, 16)], (-70, 13.4), (-70, 11.6), (-150, 11.6)], axis: s, sides: 28, soft: .2);
  k('tape', 'التيب', 'يلم الأسلاك بعد الهوز.', 'تيب عادي يذوب. لازم تيب قماش.', Role.seal).turn(grey, const [(-70, 11.4), (-70, 14.4), (-54, 13.6), (-54, 11)], axis: s, sides: 26, soft: .3);
  final wires = k('lines', 'الأسلاك', 'كل لون إله شغلة: تغذية، أرضي، إشارة.', 'ينكسر النحاس جوّا العازل وما يبين من برّا.', Role.wire);
  const colours = [red, dark, green, blue, amber, white, orange];
  for (var i = 0; i < 7; i++) {
    final a = i * 2 * math.pi / 6, y = i == 6 ? 0.0 : 6.6 * math.sin(a), z = i == 6 ? 0.0 : 6.6 * math.cos(a);
    wires.pipe(colours[i], [p(-160, y, z), p(-60, y, z), p(-34, y * 1.4, z * 1.3), if (i == 3) p(-8, 14, 6) else p(0, y * 2.6, z * 1.6), p(36, (i - 3) * 6.0, 0), p(60, (i - 3) * 6.0, 0)], 2.7, sides: 9, steps: 24);
  }
  k('wound', 'الجرح', 'مو قطعة: سلك حك بحديد وانكشف نحاسه.', 'يسوي تماس وية البدي، فيطلع كود مرة ويختفي مرة.', Role.heater)
    ..rod(copper, p(-13, 13.6, 6), p(-3, 14, 6), 3, sides: 10)
    ..pipe(copper, [p(-9, 15, 6), p(-7, 19, 8), p(-4, 21, 10)], .5, sides: 5, steps: 8)
    ..pipe(copper, [p(-7, 15, 6), p(-6, 19, 5), p(-8, 22, 4)], .5, sides: 5, steps: 8)
    ..pipe(copper, [p(-5, 15, 6), p(-2, 18, 7), p(2, 19, 9)], .5, sides: 5, steps: 8);
  k('splice', 'الوصلة', 'نقطة يتفرع منها خط 5 فولت لعدة حساسات.', 'تصدي داخل اللفة وما يشوفها أحد.', Role.bearing).rod(gold, p(12, -12, 8), p(24, -13, 8), 4.4, sides: 16);
  final shell = k('shell', 'جسم الفيشة', 'يصف الدبابيس بمكانها.', 'لسانها ينكسر فترتخي وتقطع.', Role.friction, cut: 1);
  shell
    ..box(dark, p(82, 0, -12), const V(44, 56, 4), axes: axes, cut: 1)
    ..box(dark, p(82, 26, 0), const V(44, 4, 26), axes: axes, cut: 1)
    ..box(dark, p(82, -26, 0), const V(44, 4, 26), axes: axes, cut: 1)
    ..box(dark, p(82, 0, 12), const V(44, 56, 3), axes: axes, cut: 1, gone: true)
    ..box(red, p(82, 31, 0), const V(20, 5, 8), axes: axes, cut: 1);
  final females = k('sockets', 'الدبابيس الأنثى', 'تمسك الدبوس الثاني بنابض صغير.', 'تتوسع من دخول إبرة الفحص، فترتخي.', Role.contact), seals = k('seals', 'جلد الأسلاك', 'جلدة صغيرة لكل سلك تمنع الماي.', 'تنسحب فيدخل ماي وتخضرّ الدبابيس.', Role.passage), males = k('pins', 'الدبابيس الذكر', 'بجهة الحساس أو الكمبيوتر.', 'ينعوج أو يرجع لورا من تركيب بالقوة.', Role.pins);
  for (var i = 0; i < 7; i++) {
    final y = (i - 3) * 6.0;
    seals.rod(i.isEven ? green : blue, p(62, y), p(70, y), 2.9, sides: 12);
    females
      ..rod(copper, p(70, y), p(78, y), 1.6, sides: 8)
      ..box(gold, p(88, y), const V(20, 4, 4.4), axes: axes, cut: .4);
    males.box(gold, p(114, y), const V(28, 1.8, 2.4), axes: axes, cut: .3);
  }
  males
    ..box(dark, p(134, 0), const V(12, 60, 32), axes: axes, cut: 2)
    ..box(dark, p(120, 0, -15), const V(24, 60, 3), axes: axes, cut: .8);
  final rust = k('rust', 'الصدأ الأخضر', 'مو قطعة: نحاس وماي وملح.', 'يزيد المقاومة فالقراءة تطلع غلط. نظّفه ببخاخ تلامسات.', Role.filter), dice = math.Random(7);
  for (var i = 0; i < 22; i++) {
    rust.ball(green, p(100 + dice.nextDouble() * 9, -12 + (dice.nextDouble() - .5) * 7, (dice.nextDouble() - .3) * 6), .8 + dice.nextDouble() * 1.2, sides: 6);
  }
  // the ground
  k('ground', 'نقطة التأريض', 'أسلاك كثيرة تتجمع ببرغي على البدي.', 'صدأ أو صبغ تحتها: أعطال غريبة بكل مكان.', Role.magnet)
    ..box(grey, p(-20, -58), const V(70, 4, 40), axes: axes, cut: 1)
    ..ring(copper, -55.6, -53.6, 5, 12, at: p(-20, 0), axis: V.up)
    ..ring(copper, -53.4, -51.4, 5, 12, at: p(-20, 0), axis: V.up)
    ..rod(copper, p(-31, -54.6), p(-50, -54), 4, sides: 12)
    ..rod(copper, p(-31, -52.4), p(-48, -48), 4, sides: 12)
    ..pipe(dark, [p(-48, -54), p(-80, -50), p(-120, -34), p(-150, -8)], 3.4, sides: 10, steps: 16)
    ..pipe(dark, [p(-46, -48), p(-74, -36), p(-110, -22), p(-140, -6)], 3.4, sides: 10, steps: 16);
  k.bolt(k['ground'], p(-20, -51), V.up, 4.6, 14);
  for (final (id, x, y, z) in const [('loom', -40.0, 0.0, 0.0), ('tape', -30.0, 40.0, 0.0), ('lines', 0.0, 0.0, 0.0), ('wound', 0.0, 30.0, 0.0), ('splice', 0.0, -34.0, 0.0), ('seals', 20.0, 0.0, 0.0), ('sockets', 44.0, 0.0, 0.0), ('shell', 50.0, 62.0, 0.0), ('pins', 90.0, 0.0, 0.0), ('rust', 66.0, -48.0, 0.0), ('ground', 0.0, -30.0, 0.0)]) {
    k[id].piece.away = p(x, y, z);
  }
  k.way('current', [p(-160, 6.6), p(-60, 6.6), p(0, 14, 6), p(36, 0), p(88, 0), p(130, 0)]);
}

void _network(Work k) {
  const s = Work.side, d = Work.near;
  const axes = (s, V.up, d);
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  k('obd', 'فيشة الفحص (OBD)', 'هنا تركب القطعة اللي يقرا بيها هذا التطبيق.', 'دبوس راجع لورا فالجهاز ما يتصل.', Role.body)
    ..plate(dark, [p(-150, -40), p(-86, -40), p(-80, -12), p(-156, -12)], d * 24, soft: true)
    ..plate(grey, [p(-146, -37, 12), p(-90, -37, 12), p(-85, -15, 12), p(-151, -15, 12)], d * 1.2);
  final pins = k('contacts', 'الدبابيس 16', '16 بطارية، 4 و5 أرضي، 6 و14 الشبكة.', 'وسخة أو مرتخية من كثر الاستعمال.', Role.pins);
  for (var i = 0; i < 8; i++) {
    for (var j = 0; j < 2; j++) {
      final hot = j == 0 && i == 5 || j == 1 && i == 5, power = j == 1 && i == 7;
      pins.box(hot ? orange : (power ? red : gold), p(-142 + i * 6.9, -21 - j * 11.0, 13), const V(3.2, 5.6, 6), axes: axes, cut: .3);
    }
  }
  // two wires around each other, along the whole car
  final high = k('high', 'سلك CAN-H', 'يصعد من 2.5 إلى 3.5 فولت.', 'يلمس البدي فتسكت الشبكة كلها.', Role.wire), low = k('low', 'سلك CAN-L', 'ينزل من 2.5 إلى 1.5 فولت، عكس الأول، فالتشويش ينلغي.', 'ينقطع فتطلع أكواد U من كل مكان.', Role.contact);
  V twist(double t, double off) => p(-128 + 256 * t, 40 + 5 * math.cos(t * 60 + off), 5 * math.sin(t * 60 + off));
  for (final (m, stuff, off) in [(high, orange, 0.0), (low, green, math.pi)]) {
    m.pipe(stuff, [for (var i = 0; i <= 120; i++) twist(i / 120, off)], 2.5, sides: 7, smooth: false);
  }
  k('stub', 'تفرعات الشبكة', 'سلكين لكل كمبيوتر.', 'فيشة وسطية يدخلها ماي.', Role.friction);
  void stub(double x, double y1) => k['stub']
    ..pipe(orange, [p(x - 2, 36), p(x - 2, (36 + y1) / 2, 2), p(x - 2, y1)], 1.8, sides: 7, steps: 8)
    ..pipe(green, [p(x + 3, 36), p(x + 3, (36 + y1) / 2, 2), p(x + 3, y1)], 1.8, sides: 7, steps: 8);
  stub(-118, -10);
  void module(String id, String name, String job, String trouble, double x, double y, Role role, int seed) {
    k(id, name, job, trouble, role).box(alloy, p(x, y, -9), const V(56, 42, 6), axes: axes, cut: 1.4);
    k.circuit(k[id], p(x, y, -4), s, V.up, 48, 34, chips: const [(-6, 2, 12), (12, -6, 7)], seed: seed);
    k[id].box(dark, p(x, y + (y < 40 ? 24 : -24), -4), const V(24, 8, 12), axes: axes, cut: 1);
  }

  module('gateway', 'البوابة (Gateway)', 'توصل الشبكات ببعض وتترجم بين السريعة والبطيئة.', 'تنام أو تعلگ فالجهاز ما يشوف شي.', -44, -20, Role.magnet, 101);
  stub(-44, 8);
  module('engine', 'كمبيوتر المحرك', 'يحچي على الشبكة 100 مرة بالثانية.', 'فيوزه محروق فالباقين كلهم يشتكون منه.', 28, -20, Role.chip, 102);
  stub(28, 8);
  module('brakes', 'كمبيوتر البريك', 'يدز سرعة العجلات للكل.', 'يطلع من الشبكة فيتأثر الگير والستيرن.', 100, -20, Role.move, 103);
  stub(100, 8);
  module('body', 'كمبيوتر البدي', 'الإنارة والأقفال والجام.', 'رطوبة تحت الطبلون.', -8, 104, Role.gear, 104);
  k['stub']
    ..pipe(orange, [p(-10, 44), p(-10, 60, 2), p(-10, 76)], 1.8, sides: 7, steps: 8)
    ..pipe(green, [p(-5, 44), p(-5, 60, 2), p(-5, 76)], 1.8, sides: 7, steps: 8);
  final ends = k('ends', 'مقاومات النهاية', 'وحدة بكل طرف، 120 أوم، تمنع الإشارة ترجع وتخربط.', 'وحدة تنقطع: القياس يصير 120 بدل 60.', Role.heater);
  for (final x in const [-136.0, 136.0]) {
    ends
      ..rod(amber, p(x, 32), p(x, 48), 4.6, sides: 18)
      ..rod(red, p(x, 36), p(x, 38), 4.9, sides: 18)
      ..rod(dark, p(x, 40), p(x, 42), 4.9, sides: 18)
      ..rod(copper, p(x, 28), p(x, 52), .9)
      ..pipe(copper, [p(x, 52), p(x * .97, 50), p(x * .95, 45)], .9, sides: 5, steps: 6)
      ..pipe(copper, [p(x, 28), p(x * .97, 30), p(x * .95, 35)], .9, sides: 5, steps: 6);
  }
  // how the two voltages look on a scope
  final wave = k('wave', 'شكل الإشارة', 'مو قطعة: هيچ تشوفها على الأوسلوسكوب، سلك يصعد والثاني ينزل.', 'شكلها مكسّر يعني تشويش أو نهاية ناقصة.', Role.sense);
  const bits = [0, 1, 1, 0, 1, 0, 0, 1, 0, 1, 1, 0];
  for (final (stuff, way) in const [(orange, 1.0), (green, -1.0)]) {
    final line = <V>[];
    for (final (i, b) in bits.indexed) {
      final y = 104 + way * (b == 1 ? 14 : 2);
      line
        ..add(p(48 + i * 8.0, y))
        ..add(p(55.6 + i * 8.0, y));
    }
    wave.pipe(stuff, line, 1.1, sides: 6, smooth: false);
  }
  for (final (id, x, y) in const [('obd', -20.0, -30.0), ('contacts', -20.0, -60.0), ('high', 0.0, 16.0), ('low', 0.0, -6.0), ('stub', 0.0, 0.0), ('gateway', -10.0, -46.0), ('engine', 10.0, -46.0), ('brakes', 30.0, -46.0), ('body', -10.0, 30.0), ('ends', 0.0, 44.0), ('wave', 20.0, 30.0)]) {
    k[id].piece.away = p(x, y);
  }
  k.way('current', [for (var i = 0; i <= 12; i++) p(-128 + 256 * i / 12, 40, 9)]);
}

void _engineComputer(Work k) {
  const x = V.front, z = V.right;
  k('box', 'العلبة', 'ألمنيوم يطلّع الحرارة لبرّا.', 'تصدي من ماي البطارية.', Role.body, cut: 1).crate(alloy, const V(0, -4, 0), const V(190, 34, 140), 3, gone: const [V.up, V.right, V.front]);
  for (var i = 0; i < 9; i++) {
    k['box'].box(alloy, V(-80 + i * 20.0, -24, 0), const V(5, 7, 132), cut: .8);
  }
  k('paste', 'المعجون الحراري', 'ينقل حرارة الترانزستورات للعلبة.', 'يجف فتحمى وتخرب.', Role.filter)
    ..box(white, const V(56, -15, -34), const V(54, 2, 34), cut: .6)
    ..box(white, const V(-60, -15, -40), const V(30, 2, 24), cut: .6);
  final sheet = k('board', 'اللوحة', 'طبقات نحاس فوق بعضها.', 'لحام يتشقق من حر وبرد، فتشتغل باردة وتوقف حارة.', Role.wire);
  k.circuit(sheet, const V(0, -10, -4), x, z * -1, 178, 126, chips: const [(-14, 6, 26), (24, 12, 16), (-52, 30, 14), (-52, -14, 11), (62, 30, 13), (62, 4, 13), (38, 34, 10)], seed: 111, thick: 2);
  k('cpu', 'المعالج', 'يحسب آلاف المرات بالثانية.', 'نادراً يخرب، والسبب غالباً تغذية أو ماي.', Role.chip);
  k.chip(k['cpu'], const V(-14, -8.6, -10), x, z * -1, 28);
  k('flash', 'الذاكرة', 'بيها برنامج السيارة وتعلّمها وأكوادها.', 'تتعطل من برمجة انقطعت بالنص.', Role.contact);
  k.chip(k['flash'], const V(24, -8.6, -16), x, z * -1, 17);
  final outs = k('drivers', 'ترانزستورات الخرج', 'كل بخاخ وكل كويل وراه واحد.', 'يحترق من تماس بالقطعة اللي يشغّلها. صلّح القطعة قبل الكمبيوتر.', Role.heater);
  for (final (a, c) in const [(62.0, -34.0), (62.0, -8.0), (38.0, -38.0)]) {
    outs
      ..box(dark, V(a, -6.6, c), const V(13, 4, 12), cut: .6)
      ..box(steel, V(a, -7.6, c - 9), const V(13, 1.4, 6), cut: .3);
    for (var i = -1; i < 2; i++) {
      outs.box(gold, V(a + i * 4, -8, c + 8), const V(1.4, .8, 6), cut: 0);
    }
  }
  final caps = k('caps', 'المكثفات', 'تنعّم الكهرباء وتحفظها لحظة.', 'تنتفخ أو تسرّب، وتاكل الخطوط اللي يمها.', Role.coil);
  for (final (a, c, r) in const [(-80.0, 34.0, 8.0), (-62.0, 40.0, 6.4), (-80.0, 12.0, 6.4), (0.0, 34.0, 5.4)]) {
    caps
      ..rod(blue, V(a, -9, c), V(a, 8, c), r, sides: 24)
      ..rod(lamp, V(a, 8, c), V(a, 8.6, c), r * .84, sides: 22);
  }
  k('power', 'شريحة التغذية', 'تسوي 5 فولت للحساسات و3.3 للمعالج.', 'يطيح خط 5 فولت من تماس بحساس واحد.', Role.magnet).box(dark, const V(-52, -7, -34), const V(15, 4, 15), cut: .6);
  k('baro', 'حساس الضغط الجوي', 'يعرف ارتفاعك عن البحر حتى يضبط الهواء.', 'فتحته تنسد.', Role.sense)
    ..box(blue, const V(-52, -6.6, 10), const V(11, 5, 11), cut: .6)
    ..rod(steel, const V(-52, -4, 10), const V(-52, 1, 10), 3, sides: 16);
  k('clock', 'الكرستالة', 'نبضها يضبط وقت كل شي.', 'تتشقق من ضربة فالكمبيوتر يموت.', Role.gear).box(steel, const V(12, -7, 14), const V(12, 4, 6), cut: 1.4);
  k('seal', 'الجلدة', 'تسد بين العلبة والغطاء.', 'تتلف من فتح سابق فيدخل ماي.', Role.seal)
    .pipe(green, const [V(-92, 14, -66), V(92, 14, -66), V(92, 14, 66), V(-92, 14, 66), V(-92, 14, -66)], 1.6, sides: 7, smooth: false);
  k('lid', 'الغطاء', 'مربوط ببراغي أو ملصوق.', 'اللي ينفتح بالقوة ينعوج وما يسد.', Role.friction, cut: 1)
    .box(steel, const V(0, 18, 0), const V(190, 3, 140), cut: 1, gone: true);
  k['lid'].box(steel, const V(0, 18, -62), const V(190, 3, 16), cut: 1);
  k('vent', 'فتحة التنفس', 'غشا يعبّر الهواء ويمنع الماي.', 'تنسد فالعلبة تسحب ماي وية البرودة.', Role.passage).rod(white, const V(70, 19, -62), const V(70, 21.6, -62), 6, sides: 20);
  k.plug(const V(0, -4, 70), z, on: 'board', wiring: 'أكثر من 100 سلك: حساسات، بخاخات، تغذية، وشبكة CAN.', pins: 14, size: 1.8, up: V.up, colours: const [red, dark, green, blue, amber, white, orange]);
  for (final (id, y, a) in const [('box', -44.0, 0.0), ('paste', -26.0, 0.0), ('board', 0.0, 0.0), ('cpu', 26.0, 0.0), ('flash', 26.0, 0.0), ('drivers', 26.0, 10.0), ('power', 26.0, -10.0), ('baro', 34.0, -10.0), ('clock', 26.0, 0.0), ('caps', 40.0, 0.0), ('seal', 60.0, 0.0), ('lid', 76.0, 0.0), ('vent', 88.0, 0.0), ('plug', 0.0, 0.0), ('wires', 0.0, 0.0)]) {
    k[id].piece.away = V(a, y, id == 'plug' || id == 'wires' ? 30 : 0);
  }
}

void _key(Work k) {
  const s = Work.side, d = Work.near;
  const axes = (s, V.up, d);
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  double egg(double t, double w, double h) => 1 / math.sqrt(math.pow(math.cos(t) / w, 2) + math.pow(math.sin(t) / h, 2));
  k.axis = d;
  k('back', 'الغلاف الخلفي', 'يشيل اللوحة والبطارية.', 'مشابكه تنكسر فتدخل رطوبة.', Role.body)
    ..shape(dark, -9, -6.6, (t) => egg(t, 46, 27), (_) => 0, at: p(-46, 0), sides: 60, whole: true)
    ..shape(dark, -6.6, 0, (t) => egg(t, 46, 27), (t) => egg(t, 43.6, 24.6), at: p(-46, 0), sides: 60, whole: true);
  final sheet = k('board', 'لوحة الريموت', 'تدز رمز يتغيّر كل ضغطة.', 'لحام البطارية ينكسر من السقوط.', Role.chip);
  k.circuit(sheet, p(-52, 0, -4), s, V.up, 62, 34, chips: const [(4, 4, 8), (-18, -6, 6)], seed: 121, thick: 1.2);
  k('cell', 'البطارية', 'CR2032 ثلاث فولت، للأزرار بس.', 'تخلص بعد سنتين أو ثلاثة، فتقصر المسافة.', Role.spring)
    ..rod(steel, p(-28, -2, -3), p(-28, -2, -.4), 10, sides: 32)
    ..rod(lamp, p(-28, -2, -.4), p(-28, -2, 0), 8.6, sides: 30);
  k('buttons', 'الأزرار', 'قفل، فتح، صندوق.', 'المطاط ينشق فيدخل عرق وماي.', Role.contact);
  for (final (x, stuff) in const [(-76.0, green), (-62.0, red), (-48.0, amber)]) {
    k['buttons']
      ..rod(steel, p(x, 1, -3.2), p(x, 1, -.6), 3, sides: 16)
      ..rod(stuff, p(x, 1, 2.6), p(x, 1, 6), 5.6, sides: 22);
  }
  k('shell', 'الغلاف الأمامي', 'يغطي ويثبت الأزرار.', 'ينشق من السقوط. ينبدل وحده.', Role.friction, cut: 1).shape(dark, .4, 4, (t) => egg(t, 46, 27), (_) => 0, at: p(-46, 0), sides: 60, whole: true);
  final face = k['shell'];
  face.lid!.skins.addAll(face.piece.skins);
  face.piece.skins.clear();
  face.shape(dark, .2, 1.4, (t) => egg(t, 46, 27), (t) => egg(t, 43.6, 24.6), at: p(-46, 0), sides: 60, whole: true);
  k('chip', 'شريحة المنع', 'زجاجة صغيرة بيها ملف ورمز. ما تحتاج بطارية.', 'تضيع إذا بدّلت الغلاف ونسيتها: السيارة تشتغل وتنطفي.', Role.sense, cut: 0)
    ..rod(glass, p(-14, -9, -3), p(-14, 9, -3), 2.8, sides: 16)
    ..rod(copper, p(-14, -6, -3), p(-14, 2, -3), 1.9, sides: 14)
    ..box(gold, p(-14, 5, -3), const V(2, 4, 1), axes: axes, cut: 0);
  k('blade', 'لسان المفتاح', 'يفتح الباب إذا البطارية خلصت.', 'ينبري فيعلگ بالسويچ.', Role.move)
    ..plate(steel, [p(-2, 5, -3), p(62, 5, -3), p(68, 0, -3), p(62, -5, -3), p(52, -2.6, -3), p(44, -5, -3), p(36, -1.6, -3), p(26, -4.4, -3), p(16, -2, -3), p(8, -5, -3), p(-2, -5, -3)], d * 2.6)
    ..rod(steel, p(-4, 0, -6), p(-4, 0, 0), 6, sides: 22);
  // the ignition switch with the ring around it
  final lock = p(98, 0, -3);
  k('ring', 'حلقة القراءة', 'ملف حوالين السويچ يشحن الشريحة ويقرا رمزها.', 'سلكه ينقطع فلمبة المفتاح ترمش.', Role.coil, cut: 124)
    ..ring(dark, -8, 6, 19, 28, at: lock, axis: s, sides: 44, soft: 1)
    ..winding(-5, 3, 21, 26, at: lock, axis: s, turns: 4, layers: 3, sides: 44);
  k('lock', 'السويچ', 'يلف وية المفتاح الصح.', 'ريشه تنبري فيعلگ المفتاح.', Role.gear, cut: 124)
    .turn(alloy, const [(-4, 3), (-4, 18), (44, 18), (44, 14), (0, 14), (0, 3)], at: lock, axis: s, soft: .8, sides: 40);
  k('barrel', 'قلب السويچ', 'بيه ريش صغيرة كل وحدة بطول مختلف.', 'تعلگ من تراب. رش گرافيت مو زيت.', Role.pins, motion: Sway(lock, s, 1.1, speed: .5)).ring(gold, 2, 42, 5.6, 13, at: lock, axis: s, sides: 32, soft: .6);
  for (var i = 0; i < 6; i++) {
    k['barrel'].box(steel, lock + s * (9.0 + i * 6) + V.up * 13, const V(2, 3, 6), axes: axes, cut: 0);
  }
  k('reader', 'كمبيوتر المنع', 'يقارن الرمز، وإذا غلط يمنع البخاخات.', 'ينسى المفاتيح بعد تفريغ البطارية.', Role.magnet).box(dark, p(120, 48, -3), const V(44, 30, 14), axes: axes, cut: 2);
  k['reader'].pipe(dark, [p(98, 27, -3), p(98, 36, -3), p(104, 44, -3)], 2, sides: 8, steps: 10);
  final wave = k('wave', 'الشحن بالهواء', 'مو قطعة: مجال مغناطيسي 125 كيلوهرتز يشحن الشريحة من سانتيمترات.', 'مفتاح ثاني أو معدن يمه يشوّش.', Role.passage);
  for (var i = 0; i < 3; i++) {
    wave.arc(lamp, -.5, .5, 14.0 + i * 8, 15.2 + i * 8, -34, 34, at: p(-6, 0, 2), axis: d, soft: .1, sides: 12);
  }
  k.plug(p(142, 48, -3), s, on: 'reader', wiring: 'تغذية وشبكة لكمبيوتر المحرك.', pins: 4);
  for (final (id, x, y, z) in const [('back', -20.0, -30.0, -40.0), ('board', -20.0, 0.0, 0.0), ('cell', 0.0, -36.0, 20.0), ('chip', 4.0, 40.0, 0.0), ('shell', -20.0, 60.0, 40.0), ('buttons', -20.0, 60.0, 80.0), ('blade', 10.0, 0.0, 0.0), ('wave', 20.0, 34.0, 0.0), ('ring', 30.0, 0.0, 0.0), ('barrel', 60.0, 0.0, 0.0), ('lock', 90.0, -44.0, 0.0), ('reader', 50.0, 40.0, 0.0), ('plug', 60.0, 40.0, 0.0), ('wires', 60.0, 40.0, 0.0)]) {
    k[id].piece.away = p(x, y, z);
  }
}

void _cluster(Work k) {
  const s = Work.side, d = Work.near;
  const axes = (s, V.up, d);
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  k('case', 'العلبة الخلفية', 'تجمع كل شي.', 'أذنها تنكسر فيرجف الطبلون.', Role.body, cut: 1).crate(white, p(0, 0, -24), const V(270, 118, 22), 2.6, gone: const [V.right], axes: axes);
  k['case'].box(white, p(0, 0, -34), const V(268, 116, 2), axes: axes, cut: 0);
  final sheet = k('board', 'لوحة الطبلون', 'تستلم الأرقام من الشبكة وتوزعها.', 'لحامها يتشقق، فيموت الطبلون من ضربة وترجعه ضربة.', Role.chip);
  k.circuit(sheet, p(0, 0, -22), s, V.up, 256, 104, chips: const [(0, -20, 18), (30, -26, 9), (-30, -24, 9)], seed: 131);
  k('memory', 'ذاكرة العداد', 'تحفظ الكيلومترات.', 'تتلف فيثبت الرقم أو يختفي.', Role.contact).box(dark, p(26, 22, -19), const V(12, 9, 3), axes: axes, cut: .4);
  final motors = k('motors', 'موتورات الإبر', 'موتور خطوات صغير لكل إبرة.', 'تتآكل تروسه فالإبرة ترجف أو تعلگ.', Role.coil), needles = <Made>[];
  for (final (i, x, y, far) in const [(0, -72.0, 0.0, -2.4), (1, 72.0, 0.0, -2.9)]) {
    motors
      ..box(dark, p(x, y, -15), const V(30, 26, 9), axes: axes, cut: 2)
      ..rod(steel, p(x, y, -10), p(x, y, 4), 1.6);
    final at = p(x, y), motion = Sway(at, d, far, speed: .35), start = V.up.turned(d, 2.2);
    final m = i == 0 ? k('needles', 'الإبر', 'السرعة والدوران.', 'ترتخي من محورها فتقرا غلط.', Role.move, motion: motion) : k.more('needles', motion);
    m
      ..plate(red, [at + start * 40 + d * 3, at + d.cross(start) * 2.6 - start * 9 + d * 3, at - d.cross(start) * 2.6 - start * 9 + d * 3], d * 1.4)
      ..rod(dark, at + d * 2, at + d * 6.4, 7, sides: 24);
    needles.add(m);
  }
  final face = k('face', 'وجه العدادات', 'مطبوع بالأرقام والضوء يعبر منها.', 'يبهت لونه من الشمس.', Role.friction)
    ..box(dark, p(-72, 0, -2), const V(104, 104, 1.4), axes: axes, cut: 0)
    ..box(dark, p(72, 0, -2), const V(104, 104, 1.4), axes: axes, cut: 0);
  for (final x in const [-72.0, 72.0]) {
    face.ring(lamp, -1.2, .2, 47, 48.6, at: p(x, 0), axis: d, sides: 56, soft: 0);
    for (var i = 0; i <= 24; i++) {
      final v = V.up.turned(d, 2.2 - i * 4.4 / 24), long = i % 3 == 0 ? 9.0 : 4.6;
      face.box(i > 19 ? red : lamp, p(x, 0, -.8) + v * (46 - long / 2), V(i % 3 == 0 ? 1.8 : 1, long, .8), axes: (v.cross(d), v, d), cut: 0);
    }
  }
  k('screen', 'الشاشة', 'الكيلومترات والبنزين والرسائل.', 'خطوطها تختفي من كيبل مسطح مرتخي.', Role.magnet)
    ..box(dark, p(0, 14, -3), const V(38, 54, 3), axes: axes, cut: .8)
    ..box(blue, p(0, 14, -1.2), const V(33, 48, .6), axes: axes, cut: 0, lift: .2)
    ..box(lamp, p(0, 26, -.7), const V(24, 3, .4), axes: axes, cut: 0, lift: .4)
    ..box(lamp, p(0, 16, -.7), const V(24, 9, .4), axes: axes, cut: 0, lift: .4)
    ..box(green, p(-4, 3, -.7), const V(16, 3, .4), axes: axes, cut: 0, lift: .4);
  final lights = k('lights', 'لمبات التحذير', 'LED صغيرة: محرك، زيت، بطارية، إيرباگ.', 'تنشال أو تتغطى حتى ينخفي عطل. شوفها تشتغل أول ما تفتح السويچ.', Role.heater);
  for (final (i, stuff) in const [red, amber, amber, red, green, amber].indexed) {
    lights.rod(stuff, p(-17 + (i % 3) * 17.0, -26 - (i ~/ 3) * 12.0, -3), p(-17 + (i % 3) * 17.0, -26 - (i ~/ 3) * 12.0, 0), 4.2, sides: 18);
  }
  final leds = k('leds', 'إنارة الخلفية', 'تضوي الأرقام بالليل.', 'وحدة تنطفي فيصير مكانها مظلم.', Role.wire);
  for (var i = 0; i < 16; i++) {
    final v = V.up.turned(d, i * math.pi / 4) * 34;
    leds.box(lamp, p(i < 8 ? -72 : 72, 0, -20) + v, const V(4, 4, 1.6), axes: axes, cut: .3);
  }
  k('guide', 'موزّع الضوء', 'بلاستك شفاف يوزّع الضوء بالتساوي.', 'يصفر من الحرارة.', Role.passage)
    ..ring(white, -10, -7, 18, 48, at: p(-72, 0), axis: d, sides: 48, soft: .4)
    ..ring(white, -10, -7, 18, 48, at: p(72, 0), axis: d, sides: 48, soft: .4);
  k('lens', 'الزجاجة', 'تحمي الإبر.', 'تنخدش من مسح ناشف.', Role.seal, cut: 1)
    ..box(glass, p(-120, 0, 14), const V(30, 118, 2), axes: axes, cut: .6)
    ..box(glass, p(15, 0, 14), const V(240, 118, 2), axes: axes, cut: .6, gone: true);
  k('frame', 'الإطار', 'يخفي الحواف ويمنع اللمعة.', 'يخشخش من مشبك مكسور.', Role.filter)
    ..box(dark, p(0, 57, 4), const V(270, 5, 20), axes: axes, cut: 1)
    ..box(dark, p(0, -57, 4), const V(270, 5, 20), axes: axes, cut: 1)
    ..box(dark, p(-133, 0, 4), const V(5, 114, 20), axes: axes, cut: 1)
    ..box(dark, p(133, 0, 4), const V(5, 114, 20), axes: axes, cut: 1);
  k.plug(p(60, 59, -24), V.up, on: 'board', wiring: 'تغذية، أرضي، وشبكة CAN. هذا كل اللي يحتاجه.', pins: 6, size: 1.3, up: s, fall: d * -1);
  for (final (id, x, z) in const [('case', -150.0, -150.0), ('board', -100.0, -100.0), ('leds', -100.0, -96.0), ('memory', -100.0, -84.0), ('motors', -70.0, -60.0), ('guide', -40.0, -30.0), ('face', 0.0, 0.0), ('screen', 0.0, 12.0), ('lights', 0.0, 12.0), ('needles', 40.0, 40.0), ('frame', 90.0, 90.0), ('lens', 140.0, 140.0), ('plug', -100.0, -100.0), ('wires', -100.0, -100.0)]) {
    k[id].piece.away = p(x * 1.1, x * -.55, z);
  }
  assert(needles.length == 2);
}

void _speaker(Work k) {
  const s = Work.side;
  k.axis = s;
  V p(double x, double y) => s * x + V.up * y;
  const go = Slide(s, 3, speed: 5);
  k('basket', 'الهيكل', 'يمسك الأطراف والمغناطيس بخط واحد.', 'ينعوج من تركيب بالقوة فيحك الملف.', Role.body, cut: 128)
    .turn(iron, const [(-6, 20), (-6, 42), (14, 52), (34, 74), (40, 88), (44, 88), (44, 80), (37, 72), (17, 49), (-3, 39), (-3, 20)], sides: 56, soft: .8);
  k('back', 'الصفيحة الخلفية والقطب', 'توصّل المغناطيس لوسط الملف.', 'تتحرك من سقطة.', Role.bearing, cut: 124).turn(steel, const [(-34, 0), (-34, 40), (-28, 40), (-28, 12.6), (-2, 12.6), (-2, 0)], soft: .5, sides: 44);
  k('magnet', 'المغناطيس', 'مجال ثابت يدفع الملف.', 'ينفك لصقه فتسمع طگة.', Role.magnet, cut: 128).ring(dark, -27.6, -11.4, 20, 44, sides: 48, soft: 1);
  k('front', 'الصفيحة الأمامية', 'تترك فراغ ضيق للملف، أقل من مليمتر بكل جهة.', 'برادة حديد بالفراغ تسوي خشخشة.', Role.friction, cut: 126).ring(steel, -11, -5.6, 15.4, 42, sides: 48, soft: .4);
  k('coil', 'ملف الصوت', 'التيار يحرّكه عشرات آلاف المرات بالدقيقة.', 'يحترق من صوت عالي مشوّه، فتموت السماعة.', Role.coil, cut: 124, motion: go)
    ..ring(paper, -16, 9, 13.2, 13.8, soft: 0)
    ..winding(-15, -3, 13.8, 15, turns: 11, layers: 1);
  k('spider', 'العنكبوت', 'قماش مموّج يبقي الملف بالنص ويرجّعه.', 'يرتخي فالبيس يصير رخو.', Role.spring, cut: 126, motion: const Slide(s, 1.6, speed: 5))
    .turn(amber, [for (var i = 0; i <= 12; i++) (4 + (i.isEven ? 1.6 : -1.6), 14.0 + i * 2.8), for (var i = 12; i >= 0; i--) (3 + (i.isEven ? 1.6 : -1.6), 14.0 + i * 2.8)], sides: 52, soft: 0);
  k('cone', 'المخروط', 'يحرّك الهواء فتسمع الصوت.', 'ينشق أو يترطب بالباب فيطلع صوت مبحوح.', Role.move, cut: 126, motion: go).turn(grey, const [(7, 13.8), (12, 26), (22, 46), (36, 68), (37.4, 67), (23.6, 45), (13.6, 25), (8.4, 13.8)], sides: 56, soft: 0);
  k('surround', 'الطوق المطاط', 'يسد الطرف ويخلي المخروط يتحرك.', 'الإسفنج يتفتت بعد سنين، ويتبدل وحده.', Role.seal, cut: 126)
    .turn(rubber, [for (var i = 0; i <= 10; i++) (37 + 6 * math.sin(math.pi * i / 10), 67.0 + i * 1.6), for (var i = 10; i >= 0; i--) (35.6 + 6 * math.sin(math.pi * i / 10), 67.0 + i * 1.6)], sides: 56, soft: 0);
  k('cap', 'غطاء الغبار', 'يمنع التراب ينزل على الملف.', 'ينضغط لجوّا من لمسة.', Role.filter, cut: 126, motion: go).turn(dark, [for (var i = 0; i <= 8; i++) (13 + 7 * math.cos(math.pi / 2 * i / 8), 24 * math.sin(math.pi / 2 * i / 8)), for (var i = 8; i >= 0; i--) (12 + 7 * math.cos(math.pi / 2 * i / 8), 23 * math.sin(math.pi / 2 * i / 8))], sides: 44, soft: 0);
  k('leads', 'أسلاك الملف', 'مرنة مثل شعر، توصّل الكهرباء للملف المتحرك.', 'تنكسر من الحركة: الصوت يروح ويرجع.', Role.wire)
    .pipe(copper, [p(9, -16), p(12, -30), p(4, -44), p(6, -56)], 1, sides: 7, steps: 16);
  k('terminals', 'نقاط التوصيل', 'موجب وسالب. العكس يضعف البيس.', 'تصدي من رطوبة الباب.', Role.pins)
    ..box(board, p(4, -62), const V(3, 20, 26), axes: (s, V.up, Work.near), cut: .5)
    ..box(gold, p(-3, -62) + Work.near * 7, const V(12, 5, 1.4), axes: (s, V.up, Work.near), cut: .3)
    ..box(gold, p(-3, -62) - Work.near * 7, const V(12, 5, 1.4), axes: (s, V.up, Work.near), cut: .3);
  final waves = k('waves', 'موجات الصوت', 'مو قطعة: الهواء اللي يتحرك.', 'ضعيفة إذا وراها هواء يهرب من الباب.', Role.passage);
  for (var i = 0; i < 3; i++) {
    waves.arc(lamp, -.6, .6, 40.0 + i * 16, 41.4 + i * 16, -24, 24, at: p(34, 0), axis: Work.near, soft: .1, sides: 16);
  }
  k.plug(p(-9, -62), s * -1, on: 'terminals', wiring: 'سلكين من المسجّل أو المكبّر، ويمرون من مفصل الباب.', colours: const [red, dark]);
  k.line(['back', 'magnet', 'front', 'coil', 'spider', 'basket', 'cone', 'surround', 'cap', 'waves'], gap: 12, stays: 'spider');
  final b = k['basket'].piece.away!;
  k['leads'].piece.away = b - V.up * 30;
  k['terminals'].piece.away = b - V.up * 40;
  k['plug'].piece.away = k['wires'].piece.away = b - V.up * 40 - s * 14;
}

void _pedalSwitch(Work k) {
  const s = Work.side, d = Work.near;
  const axes = (s, V.up, d);
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  k.axis = s;
  const go = Slide(s, -7, speed: .6, hard: true);
  k('house', 'الجسم المسنّن', 'ينفتل بحامل الدواسة، ومنه العيار.', 'عياره يتغيّر فلمبات البريك تبقى شغّالة.', Role.body, cut: 124)
    ..turn(dark, [(-46, 5), (-46, 13), ...Stock.thread(-44, -8, 14, 3), (-8, 18), (0, 26), (44, 26), (44, 23), (3, 23), (-4, 14), (-6, 5)], sides: 40, soft: .2)
    ..nut(white, -26, -18, 21, hole: 14);
  k('plunger', 'الدبوس', 'الدواسة تضغطه وهي مرتاحة، ومن تدوس يطلع.', 'يعلگ من وسخ أو ينبري راسه.', Role.move, motion: go)
    ..rod(white, p(-64, 0), p(8, 0), 4.6, sides: 20)
    ..ball(white, p(-64, 0), 4.8, sides: 18)
    ..rod(white, p(8, 0), p(14, 0), 11, sides: 28);
  k('stopper', 'مطاطة الدواسة', 'قطعة بلاستك على الدواسة يضغط عليها الدبوس.', 'تتفتت وتوقع: لمبات البريك شغّالة دايماً والبطارية تفرغ.', Role.seal)
    ..rod(orange, p(-76, 0), p(-69, 0), 8, sides: 24)
    ..box(iron, p(-79, 0), const V(5, 60, 30), axes: axes, cut: 1);
  k.coiled(p(14, 0), p(38, 0), 8.6, 1.2, job: 'يدفع الدبوس لبرّا من تبعد الدواسة.', turns: 5);
  k('bridge', 'الجسر المتحرك', 'صفيحة نحاس تسد التماسين من تدوس.', 'يسود من الشرر فلمبات البريك تقطع.', Role.contact, motion: go)
    ..box(copper, p(16, 0), const V(2, 40, 8), axes: axes, cut: .4)
    ..rod(gold, p(13, 16), p(15, 16), 3.4, sides: 16)
    ..rod(gold, p(13, -16), p(15, -16), 3.4, sides: 16)
    ..rod(gold, p(17, 16), p(19, 16), 3.4, sides: 16)
    ..rod(gold, p(17, -16), p(19, -16), 3.4, sides: 16);
  k('one', 'تماس لمبات البريك', 'يشغّل الضوا الخلفي.', 'يحترق إذا ركّبت لمبات أقوى.', Role.heater)
    ..rod(gold, p(4, 16), p(6.4, 16), 3.4, sides: 16)
    ..box(copper, p(28, 20.4), const V(50, 1.6, 7), axes: axes, cut: .3)
    ..box(copper, p(3.4, 18.6), const V(1.6, 5, 7), axes: axes, cut: .3)
    ..rod(gold, p(4, -16), p(6.4, -16), 3.4, sides: 16)
    ..box(copper, p(28, -20.4), const V(50, 1.6, 7), axes: axes, cut: .3)
    ..box(copper, p(3.4, -18.6), const V(1.6, 5, 7), axes: axes, cut: .3);
  k('two', 'تماس الكمبيوتر', 'مسدود والدواسة مرتاحة، عكس الأول. الكمبيوتر يقارنهم.', 'يختلفون فيطلع كود ومثبت السرعة ما يشتغل.', Role.sense)
    ..rod(gold, p(27, 16), p(29.6, 16), 3.4, sides: 16)
    ..box(steel, p(40, 14), const V(24, 1.6, 7), axes: axes, cut: .3)
    ..rod(gold, p(27, -16), p(29.6, -16), 3.4, sides: 16)
    ..box(steel, p(40, -14), const V(24, 1.6, 7), axes: axes, cut: .3);
  k('cap', 'القاعدة', 'تمسك الأطراف وتسد الجسم.', 'تذوب إذا التيار زاد.', Role.friction, cut: 124).turn(grey, const [(44, 0), (44, 26), (49, 26), (49, 0)], soft: .6, sides: 40);
  k('legs', 'أرجل الفيشة', 'أربعة: اثنين للضوا واثنين للكمبيوتر.', 'تتأكسد من رطوبة أرضية السيارة.', Role.pins);
  for (final y in const [20.4, 14.0, -14.0, -20.4]) {
    k['legs'].box(gold, p(56, y), const V(14, 1.6, 7), axes: axes, cut: .3);
  }
  k('lampa', 'لمبة البريك', 'تشتغل من يسد التماس الأول.', 'تنحرق وحدة وما تدري. شوفها كل شهر.', Role.magnet)
    ..ball(red, p(120, 62), 13, sides: 24)
    ..rod(steel, p(120, 34), p(120, 52), 7.4, sides: 22)
    ..pipe(red, [p(70, 22), p(90, 26), p(116, 20), p(120, 34)], 1.6, sides: 8, steps: 14);
  k.plug(p(60, 0), s, on: 'cap', wiring: '12 فولت دايمة، ضوا البريك، وإشارتين للكمبيوتر.', pins: 4, size: 1.3, colours: const [red, green, blue, amber]);
  k.line(['stopper', 'plunger', 'house', 'one', 'bridge', 'spring', 'two', 'cap', 'legs'], gap: 14, stays: 'one');
  final far = k['legs'].piece.away!;
  k['plunger'].piece.away = k['plunger'].piece.away! + V.up * 0;
  k['house'].piece.away = k['house'].piece.away! - V.up * 70;
  k['plug'].piece.away = k['wires'].piece.away = far + s * 20;
  k['lampa'].piece.away = far * .6 + V.up * 20;
}
