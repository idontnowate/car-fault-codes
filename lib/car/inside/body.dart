import 'dart:math' as math;

import 'stock.dart';
import 'work.dart';

/// The doors, the windows, the lamps and what else is on the outside of the car.
final bodyParts = [
  const Inside(
    'lock', 'قفل الباب', _doorLock,
    works: 'من تسد الباب تلف المخلب حوالين المسمار وينزل اللسان يمسكه. الموتور الصغير يفصل أو يوصّل الاوكرة، ومفتاح صغير يخبر السيارة إن الباب مفتوح.',
    checks: [
      'لمبة الباب تبقى شغّالة: رش القفل بمزيّت وحرّك المخلب بمفك كم مرة.',
      'اسمع كل باب من تقفل: الساكت موتوره خربان أو سلكه مقطوع.',
      'السلك ينقطع بالمطاطة بين الباب والبدي.',
      'باب ما ينفتح من جوّا؟ شوف قفل الأطفال.',
    ],
  ),
  const Inside(
    'window', 'رافع الزجاج', _window,
    works: 'الموتور يلف بكرة، والبكرة تسحب سلك فولاذ يرفع حامل الزجاج على سكة. وحساس بالموتور يعد اللفات، وإذا حس بيد يرجّع الزجاج.',
    checks: [
      'تسمع الموتور والزجاج ما يصعد: السلك أو الحامل.',
      'ساكت كلش: جرّب المفتاح الثاني وبعده الفيوز.',
      'يصعد ويرجع وحده: نظّف المجرى وزيّته بسيليكون وسوّي تعلّم.',
      'اضرب الباب خفيف وأنت ضاغط: إذا اشتغل فالموتور تعبان.',
    ],
  ),
  const Inside(
    'mirror', 'المراية الجانبية', _mirror,
    works: 'موتورين صغار ورا الزجاجة: واحد يميلها فوق وتحت والثاني يمين ويسار. وخط تسخين يذوّب الندى، وموتور ثالث يطويها.',
    checks: [
      'جهة وحدة تتحرك؟ واحد من الموتورين.',
      'التسخين يشتغل وية تسخين الجامة الخلفية عادة.',
      'سلك المراية ينقطع بمفصل الباب.',
      'الزجاجة تنبدل وحدها، تنطبق بالضغط.',
    ],
  ),
  const Inside(
    'seat', 'الكرسي الكهربائي', _seat,
    works: 'كل حركة إلها موتور يلف لولب طويل، واللولب يسحب الكرسي على السكة. حساس يعد اللفات حتى يحفظ مكانك.',
    checks: [
      'شوف تحت الكرسي: قنينة أو لعبة عالگة بالسكة.',
      'الفيشات تحته تنسحب من تحريكه لآخر الحد.',
      'حركة وحدة ما تشتغل: موتورها. كلهن: الفيوز أو الفيشة.',
      'الذاكرة ضاعت؟ حرّكه لآخر الجهتين حتى يتعلّم.',
    ],
  ),
  const Inside(
    'wiper', 'المسّاحات', _wiper,
    works: 'الموتور يلف ترس، والترس يحرّك ذراع مثل دواسة البايسكل، والأذرع تحول اللف لرايح جاي. وتماس داخل الترس يوقفها دايماً بمكانها.',
    checks: [
      'توقف بنص الجامة: تماس التوقف داخل الموتور.',
      'الموتور يلف والمسّاحة لا: صامولة الذراع أو المفصل.',
      'لا تشغّلها على جامة ناشفة أو متجمدة.',
      'بدّل المطاط كل سنة، بشمسنا يتلف أسرع.',
    ],
  ),
  const Inside(
    'headlamp', 'اللايت الأمامي', _headlamp,
    works: 'اللمبة بمركز العاكس، والعاكس يجمع الضوء ويدزه من العدسة. لوحة صغيرة تنزل وتصعد بين الواطي والعالي، وموتور ينزل الضوء من تحمّل السيارة.',
    checks: [
      'لمبة تنحرق هواي: الفولتية زايدة أو تأريض وسخ.',
      'لا تلمس زجاجة اللمبة بإيدك، تنحرق أسرع.',
      'ماي داخله: الجلدة الخلفية أو فتحة التنفس.',
      'اصفر من برّا؟ يتصلّح بتلميع.',
    ],
  ),
  const Inside(
    'tail', 'الأضوية الخلفية والإشارات', _tailLamp,
    works: 'لمبات أو LED ورا بلاستك ملوّن. نفس اللمبة بيها سلكين: ضعيف للتيل وقوي للبريك. والكمبيوتر يقيس التيار ويعرف إذا وحدة محروقة.',
    checks: [
      'الإشارة ترمش بسرعة: لمبة محروقة بهالجهة.',
      'لمبات غريبة تشتغل سوة: التأريض مال اللايت.',
      'قاعدة اللمبة سودة أو ذايبة: بدّلها وياها.',
      'ركّبت LED بمكان عادية؟ يطلع كود، تحتاج مقاومة.',
    ],
  ),
  const Inside(
    'horn', 'الهورن', _horn,
    works: 'الملف يسحب الصفيحة فينفتح التماس، فترجع فينسد. هذا يتكرر 400 مرة بالثانية ويطلع الصوت من الحلزون.',
    checks: [
      'وصّله على البطارية مباشرة. إذا صاح فالمشكلة بالريليه أو السويچ.',
      'صوت مبحوح: ماي داخله أو يحتاج عيار من البرغي.',
      'يصيح وحده: الريليه لازگ أو شريط المقود.',
      'مكانه يبيّن قدام الراديتر، نظّف فيشته.',
    ],
  ),
  const Inside(
    'camera', 'كاميرا المساعدة', _camera,
    works: 'عدسات تجمع الصورة على شريحة، ومعالج يعرف منها الخطوط والسيارات والناس، ويخبر البريك والستيرن. وأغلب السيارات وياها رادار بالمقدمة يقيس المسافة.',
    checks: [
      'نظّف الجامة قدام الكاميرا، والشعار إذا الرادار وراه.',
      'بعد تبديل الجامة أو الميزان لازم عيار.',
      'تتعطل بالمطر القوي والشمس المقابلة، هذا طبيعي.',
      'مرض حرارة: توقف بالصيف وهي واقفة بالشمس.',
    ],
  ),
  const Inside(
    'sonar', 'حساس الباركنگ', _sonar,
    works: 'قرص سيراميك يهتز 40 ألف مرة بالثانية ويطلع صوت ما تسمعه. الصوت يضرب الحاجز ويرجع، ومن الوقت ينعرف البعد.',
    checks: [
      'قرّب إذنك: السليم بيه طقطقة خفيفة، والخربان ساكت.',
      'نظّفه من الطين، ولا تصبغه بصبغ ثخين.',
      'صوت متواصل: وحدة خربانة أو راكبة مايلة.',
      'بدّل مكانه وية اللي يمه وشوف الكود يمشي وياه.',
    ],
  ),
  const Inside(
    'rain', 'حساس المطر والضوا', _rainSensor,
    works: 'يدز ضوء ما تشوفه على الجامة بزاوية فيرجع كله. قطرة الماي تخلي جزء منه يطلع لبرّا، وكل ما نقص الراجع زادت سرعة المسّاحة.',
    checks: [
      'لازم لازگ على الجامة بدون فقاعات، وإلا يشتغل وحده.',
      'بعد تبديل الجامة: طبقة الجل لازم جديدة.',
      'رش ماي خفيف عليه والمفتاح على AUTO.',
    ],
  ),
  Inside(
    'seat_heat', 'تسخين الكرسي', (k) => _heating(k, false),
    works: 'سلك رفيع يمشي متعرّج تحت الجلد، يحمى من تيار البطارية. وحساس حرارة يفصل ويشغّل حتى تبقى بحدود 40 درجة.',
    checks: const [
      'قيس مقاومته: غالباً 1 إلى 5 أوم. ما لا نهاية يعني مقطوع.',
      'يحمى بنقطة وحدة؟ اطفيه وبدّله، ممكن يحرق الجلد.',
      'لا تركع على الكرسي، السلك ينكسر.',
      'شيّك الفيشة تحت الكرسي.',
    ],
  ),
  Inside(
    'defog', 'تسخين الجامة الخلفية', (k) => _heating(k, true),
    works: 'خطوط رفيعة مطبوعة على الجامة تحمى من التيار وتنشّف الندى. ريليه بمؤقت يطفيها بعد 10 إلى 15 دقيقة، وبأغلب السيارات بيها هوائي الراديو.',
    checks: const [
      'خط واحد ما ينشّف: مقطوع، ويتصلّح بصبغ فضة.',
      'كلهن ما يشتغلن: الفيوز أو الريليه أو الطرف المنفك.',
      'امسح الجامة بالعرض وية الخطوط، مو عكسها.',
    ],
  ),
];

void _doorLock(Work k) {
  const s = Work.side, d = Work.near;
  const axes = (s, V.up, d);
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  k
    ..axis = d
    ..grain = .2;
  k('case', 'جسم القفل', 'فولاذ وبلاستك مربوط بطرف الباب.', 'شحمه القديم يلم تراب فيعلگ.', Role.body, cut: 1).crate(dark, p(0, 0, -4), const V(180, 130, 30), 2.6, gone: const [V.right], axes: axes);
  const claw = -52.0;
  final fork = p(claw, 26), pawl = p(claw + 34, -10);
  k('claw', 'المخلب', 'يلف حوالين المسمار ويمسكه.', 'يعلگ من شحم يابس فالباب ما ينسد.', Role.move, motion: Sway(fork, d, .9, speed: .35, hard: true))
    ..shape(steel, -2, 5, (t) {
      final a = (t - 3.0) % (2 * math.pi);
      return a < .62 ? 11 : (a > 5.6 ? 27 : 24);
    }, (_) => 5, at: fork, sides: 80, whole: true)
    ..rod(steel, fork - d * 10, fork + d * 9, 4.8, sides: 18);
  k('pawl', 'لسان المسك', 'يمنع المخلب يفتح.', 'ينبري طرفه فالباب ينفتح وحده.', Role.contact, motion: Sway(pawl, d, .35, speed: .35, hard: true))
    ..plate(steel, [pawl + V.up * 8, pawl - s * 14 + V.up * 20, pawl - s * 20 + V.up * 14, pawl - s * 8 - V.up * 4, pawl + s * 26 - V.up * 10, pawl + s * 28 - V.up * 2], d * 5)
    ..rod(steel, pawl - d * 10, pawl + d * 8, 4, sides: 16);
  k('springs', 'السبرنگات', 'وحد يفتح المخلب وواحد يرجّع اللسان.', 'تنكسر فالباب ينسد وما يمسك.', Role.spring)
    ..spring(steel, fork + s * 10 + V.up * 30, fork + s * 44 + V.up * 26, 3.4, .8, turns: 8)
    ..spring(steel, pawl + s * 8 - V.up * 14, pawl - s * 18 - V.up * 20, 3, .7, turns: 7);
  k('striker', 'مسمار البدي', 'ثابت بالبدي والمخلب يمسكه.', 'يتحرك من مكانه فالباب يصير ثقيل.', Role.friction)
    ..rod(steel, p(claw - 14, 26, -26), p(claw - 14, 26, 24), 5.4, sides: 20)
    ..box(steel, p(claw - 14, 26, -27), const V(50, 34, 4), axes: axes, cut: 1.4);
  final wheel = p(48, 16);
  k.motor(p(4, 46), s, 12, 34, shaft: 26, turns: 'قرص القفل', speed: 2.4);
  k('worm', 'الدودي', 'يلف وية الموتور.', 'ينبري لأنه بلاستك.', Role.bearing, motion: Spin(p(0, 46), s, 2.4)).thread(gold, p(40, 46), p(62, 46), 4.4, 4);
  k('wheel', 'قرص القفل', 'يلف ويحرّك ذراع القفل.', 'سنه ينكسر: تسمع الموتور والباب ما يقفل.', Role.gear, motion: Sway(wheel, d, 1.3, speed: .5, hard: true))
    ..cog(white, -3, 4, 26, 40, at: wheel, hole: 4)
    ..rod(orange, wheel - V.up * 16 + d * 3, wheel - V.up * 16 + d * 11, 4, sides: 14);
  k('lever', 'ذراع الاوكرة', 'يوصّل الاوكرة باللسان، والقفل يفصله.', 'ينعوج أو ينفك سلكه.', Role.magnet, motion: Sway(p(40, -34), d, -.3, speed: .5, hard: true))
    ..plate(orange, [p(34, -28), p(46, -28), p(50, -4), p(42, 4), p(36, -6)], d * 5)
    ..plate(orange, [p(46, -40), p(46, -28), p(-6, -18), p(-8, -26)], d * 5)
    ..rod(steel, p(40, -34, -8), p(40, -34, 10), 4, sides: 16);
  k('switch', 'مفتاح الباب', 'يخبر السيارة: الباب مفتوح لو مسدود.', 'يعلگ فلمبة الباب والإنارة تبقى شغّالة.', Role.sense)
    ..box(blue, p(claw - 26, -22, 0), const V(22, 14, 10), axes: axes, cut: 1)
    ..box(steel, p(claw - 18, -8, 0), const V(20, 1.2, 6), axes: ((s + V.up * .3).unit, (V.up - s * .3).unit, d), cut: .2)
    ..rod(red, p(claw - 20, -15, 0), p(claw - 20, -12, 0), 2, sides: 12);
  k('switch2', 'مفتاح القفل', 'يخبر الكمبيوتر إن القفل وصل لآخره.', 'يعلگ فالأقفال تقفل وتفتح وحدها.', Role.chip).box(blue, p(78, 30, 0), const V(12, 20, 10), axes: axes, cut: 1);
  k('cable', 'سلك الاوكرة الداخلية', 'يسحب الذراع من تفتح من جوّا.', 'ينفك طرفه البلاستك.', Role.wire)
    ..pipe(dark, [p(86, -40, 2), p(110, -44, 2), p(136, -66, 6), p(150, -100, 6)], 3.4, sides: 12, steps: 16)
    ..rod(steel, p(48, -34, 2), p(88, -40, 2), 1.2);
  k('child', 'قفل الأطفال', 'يفصل الاوكرة الداخلية.', 'ينقفل بالغلط وتحسبه عطل.', Role.filter)
    ..rod(red, p(6, -54, -4), p(6, -54, 12), 7, sides: 24)
    ..box(dark, p(6, -54, 12.6), const V(9, 2, 1), axes: axes, cut: 0);
  k('lid', 'الغطاء', 'يحمي الموتور من ماي المطر.', 'ينشق فيدخل ماي ويصدي الموتور.', Role.seal, cut: 1)
    .box(dark, p(0, 0, 13), const V(180, 130, 2.6), axes: axes, cut: 1, gone: true);
  k['lid'].box(dark, p(0, 60, 13), const V(180, 10, 2.6), axes: axes, cut: 1);
  k.plug(p(90, 6), s, on: 'case', wiring: 'سلكين للموتور، وواحد لكل مفتاح.', pins: 5);
  for (final (id, x, y, z) in const [('case', 0.0, 0.0, -50.0), ('claw', -40.0, 30.0, 40.0), ('pawl', -10.0, -40.0, 40.0), ('springs', -10.0, 20.0, 60.0), ('striker', -90.0, 20.0, 0.0), ('can', 0.0, 60.0, 0.0), ('armature', 10.0, 92.0, 0.0), ('worm', 40.0, 60.0, 0.0), ('wheel', 40.0, 10.0, 60.0), ('lever', 30.0, -40.0, 60.0), ('switch', -70.0, -40.0, 20.0), ('switch2', 60.0, 40.0, 40.0), ('cable', 50.0, -40.0, 20.0), ('child', 0.0, -60.0, 20.0), ('lid', 0.0, 120.0, 40.0), ('plug', 50.0, 0.0, 0.0), ('wires', 50.0, 0.0, 0.0)]) {
    k[id].piece.away = p(x, y, z);
  }
}

void _window(Work k) {
  const s = Work.side, d = Work.near;
  const axes = (s, V.up, d);
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  k
    ..axis = d
    ..grain = .2;
  const go = Slide(V.up, -54, speed: .25);
  k('glass', 'الزجاج', 'يمشي بمجرى مطاط.', 'ثقيل من مجرى ناشف فالموتور يتعب.', Role.body, motion: go).plate(glass, [p(-120, 60, -4), p(120, 60, -4), p(112, 176, -4), p(-40, 190, -4), p(-104, 130, -4)], d * 4);
  final rails = k('rails', 'السكك', 'توجّه الحامل عدل.', 'تنعوج فالزجاج يميل ويعلگ.', Role.friction), carriers = k('carriers', 'حوامل الزجاج', 'تمسك الزجاج وتمشي على السكة.', 'بلاستكها ينكسر فالزجاج يطيح داخل الباب. أشهر عطل.', Role.contact, motion: go);
  final rollers = k('rollers', 'البكرات الصغيرة', 'السلك يلف عليها براس كل سكة.', 'تتآكل فالسلك يتنسل.', Role.bearing);
  for (final x in const [-70.0, 70.0]) {
    rails
      ..box(steel, p(x, 0), const V(20, 210, 2), axes: axes, cut: .6)
      ..box(steel, p(x - 9, 0, 4), const V(2, 210, 8), axes: axes, cut: .4)
      ..box(steel, p(x + 9, 0, 4), const V(2, 210, 8), axes: axes, cut: .4);
    carriers
      ..box(orange, p(x, 46, 8), const V(30, 26, 8), axes: axes, cut: 2)
      ..box(orange, p(x, 64, 0), const V(26, 14, 14), axes: axes, cut: 1.6)
      ..rod(steel, p(x, 64, -8), p(x, 64, 10), 3.4, sides: 14);
    for (final y in const [-100.0, 100.0]) {
      rollers
        ..ring(white, 3, 9, 3, 11, at: p(x, y), sides: 24, soft: 1)
        ..rod(steel, p(x, y, 0), p(x, y, 11), 3, sides: 12);
    }
  }
  k('rope', 'سلك الفولاذ', 'حلقة وحدة تلف على كل البكرات والدرم.', 'يتنسل ويلتف على نفسه: صوت خشن وبعدها يوقف.', Role.wire)
    ..pipe(lamp, [p(-59, -100, 6), p(-59, 96, 6), p(-62, 108, 6), p(-72, 110, 6), p(-80, 102, 6), p(-30, 0, 6), p(20, -78, 6), p(60, -108, 6), p(72, -110, 6), p(81, -100, 6), p(81, 100, 6), p(72, 111, 6), p(60, 104, 6), p(26, 10, 6), p(-8, -62, 6)], 1.4, sides: 6, smooth: false)
    ..pipe(lamp, [p(-59, -100, 6), p(-66, -110, 6), p(-76, -108, 6), p(-50, -96, 6), p(-14, -72, 6)], 1.4, sides: 6, smooth: false);
  final hub = p(6, -72);
  k('drum', 'الدرم', 'السلك يلتف على حزوزه.', 'حزوزه تنبري فالسلك يفلت.', Role.gear, cut: 120, motion: Sway(hub, d, 5, speed: .25))
    .turn(white, [(1, 6), for (var i = 0; i < 4; i++) ...[(1.0 + i * 3, 21), (2.5 + i * 3, 18.6)], (13, 21), (13, 6)], at: hub, sides: 40, soft: .1);
  k('wheel', 'الترس الجبير', 'الدودي يلفه ببطء وقوة.', 'أسنانه البلاستك تنكسر من زجاج عالگ.', Role.magnet, motion: Sway(hub, d, 5, speed: .25))
    ..cog(white, -20, -12, 30, 48, at: hub, hole: 6, whole: true)
    ..rod(steel, hub - d * 24, hub + d * 14, 5.6, sides: 6);
  k('house', 'علبة التروس', 'تلم الترس والدودي.', 'تدخلها ماي من تصريف الباب المسدود.', Role.seal, cut: 150).turn(alloy, const [(-26, 6), (-26, 34), (-8, 34), (-8, 31), (-23, 31), (-23, 6)], at: hub, sides: 44, soft: .8);
  k.motor(p(78, -104, -16), s * -1, 16, 48, shaft: 56, turns: 'الدرم', speed: 2);
  k.worm(k['armature'], p(24, -104, -16), p(-14, -104, -16), 4.4);
  k('hall', 'حساس اللفات', 'يعد اللفات فيعرف وين الزجاج، ويحس بالمقاومة.', 'يضيع العد فالزجاج يرجع وحده.', Role.sense)
    ..box(blue, p(30, -86, -16), const V(12, 8, 10), axes: axes, cut: .8)
    ..ring(red, -2, 2, 3, 9, at: p(36, -104, -16), axis: s, sides: 22, soft: .3);
  k('seal', 'مطاط المجرى', 'يمسك الزجاج ويمنع الهواء والماي.', 'ييبس من الشمس فيعلگ الزجاج.', Role.passage)
    ..box(rubber, p(-126, 110, -4), const V(8, 150, 14), axes: axes, cut: 2)
    ..box(rubber, p(124, 110, -4), const V(8, 150, 14), axes: axes, cut: 2);
  k('switch', 'مفتاح الجام', 'ضغطة خفيفة ترفع، والقوية ترفع للآخر.', 'يدخله تراب ومشروب فيقطع.', Role.pins)
    ..box(dark, p(170, -20, 10), const V(40, 12, 40), axes: axes, cut: 3)
    ..box(grey, p(170, -12, 10), const V(16, 6, 24), axes: axes, cut: 2);
  k.plug(p(104, -104, -16), s, on: 'can', wiring: 'سلكين سميكين للموتور، وتعكس اتجاهها حتى يصعد أو ينزل.', pins: 4);
  for (final (id, x, y, z) in const [('glass', 0.0, 60.0, -20.0), ('seal', 0.0, 60.0, -20.0), ('rails', 0.0, 0.0, 0.0), ('rollers', 0.0, 0.0, 40.0), ('carriers', 0.0, 10.0, 80.0), ('rope', 0.0, 0.0, 60.0), ('drum', 0.0, -60.0, 60.0), ('wheel', 0.0, -110.0, 0.0), ('house', 0.0, -150.0, -30.0), ('can', 80.0, -80.0, 0.0), ('armature', 60.0, -30.0, 0.0), ('hall', 40.0, 0.0, 40.0), ('switch', 40.0, 40.0, 0.0), ('plug', 100.0, -80.0, 0.0), ('wires', 100.0, -80.0, 0.0)]) {
    k[id].piece.away = p(x, y, z);
  }
}

void _mirror(Work k) {
  const s = Work.side, d = Work.near;
  const axes = (s, V.up, d);
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  k
    ..axis = d
    ..grain = .2;
  double shape(double t, double w, double h) => 1 / math.pow(math.pow((math.cos(t) / w).abs(), 3.4) + math.pow((math.sin(t) / h).abs(), 3.4), 1 / 3.4).toDouble();
  const tilt = Sway(V.zero, s, .16, speed: .4);
  k('shell', 'الغلاف', 'مصبوغ بلون السيارة.', 'ينكسر من ضربة، وينبدل وحده.', Role.body)
    ..shape(red, -46, -12, (t) => shape(t, 100, 62), (t) => shape(t, 97, 59), sides: 72, whole: true)
    ..shape(red, -62, -46, (t) => shape(t, 88, 50), (_) => 0, sides: 72, whole: true)
    ..shape(red, -52, -44, (t) => shape(t, 97, 59), (t) => shape(t, 80, 44), sides: 72, whole: true);
  final glassy = k('glass', 'زجاجة المراية', 'محدبة حتى تشوف أكثر.', 'تنكسر أو تطفر إذا انضغطت من طرف.', Role.passage, cut: 1, motion: tilt);
  glassy.shape(lamp, 6, 8, (t) => shape(t, 90, 52), (_) => 0, sides: 72, whole: true);
  glassy.lid!.skins.addAll(glassy.piece.skins);
  glassy.piece.skins.clear();
  glassy.shape(lamp, 6, 8, (t) => shape(t, 90, 52), (_) => 0, sides: 40, from: 100, to: 260);
  k('heat', 'طبقة التسخين', 'خط رفيع يذوّب الندى والثلج.', 'ينقطع خطها فتبقى مغبشة.', Role.heater, motion: tilt).shape(orange, 3, 4, (t) => shape(t, 84, 46), (_) => 0, sides: 60, whole: true);
  final lines = <V>[];
  for (var i = 0; i < 7; i++) {
    final y = -36.0 + i * 12, w = shape(math.atan2(y, 60), 78, 42) * .86;
    lines.addAll(i.isEven ? [p(-w, y, 4.6), p(w, y, 4.6)] : [p(w, y, 4.6), p(-w, y, 4.6)]);
  }
  k['heat'].pipe(gold, lines, .9, sides: 5, smooth: false);
  k('back', 'حامل الزجاجة', 'يلم الزجاجة ويطبق على الموتور.', 'مشابكه تنكسر فالزجاجة ترجف.', Role.friction, motion: tilt).shape(dark, -2, 1, (t) => shape(t, 86, 48), (_) => 16, sides: 60, whole: true);
  k('ball', 'المفصل الكروي', 'الزجاجة تميل حواليه.', 'يرتخي فالزجاجة تنزل وحدها.', Role.bearing)
    ..ball(lamp, p(0, 0, -6), 13, sides: 26)
    ..rod(dark, p(0, 0, -34), p(0, 0, -12), 8, sides: 20);
  final box = k('unit', 'وحدة الموتورات', 'موتورين ولوالبهم بعلبة وحدة.', 'تنبدل كاملة عادة.', Role.gear);
  box.ring(dark, -36, -24, 14, 44, sides: 48, soft: 1);
  final screws = k('screws', 'لوالب الدفع', 'وحد يدفع من فوق والثاني من الجنب.', 'سنها ينبري: تسمع الموتور وما تتحرك.', Role.contact, motion: const Slide(d, 6, speed: .4));
  for (final (x, y) in const [(0.0, 30.0), (30.0, 0.0)]) {
    screws
      ..thread(gold, p(x, y, -28), p(x, y, -6), 4, 3)
      ..ball(gold, p(x, y, -4), 4.6, sides: 14);
  }
  final motors = k('motors', 'الموتورات الصغيرة', 'بگد إصبعك، يعكسون الاتجاه من تعكس الكهرباء.', 'واحد يموت فتتحرك باتجاه واحد بس.', Role.coil);
  for (final (a, b) in [(p(-34, 16, -46), p(4, 30, -46)), (p(-20, -34, -46), p(20, -10, -46))]) {
    final way = (b - a).unit;
    motors
      ..rod(steel, a, a + way * 26, 8, sides: 20)
      ..rod(steel, a + way * 26, a + way * 36, 1.4)
      ..thread(gold, a + way * 28, a + way * 38, 2.6, 2.2);
  }
  k('sensor', 'حساس الموقع', 'يحفظ الزاوية وية ذاكرة الكرسي.', 'يضيع الحفظ.', Role.sense).box(blue, p(-34, -14, -28), const V(16, 12, 8), axes: axes, cut: 1);
  k('lampa', 'إشارة المراية', 'LED لونها أصفر.', 'يدخلها ماي فتموت.', Role.magnet)
    .shape(amber, -40, -20, (t) => shape(t, 103, 65), (t) => shape(t, 100.4, 62.4), from: 120, to: 200, sides: 30);
  k('fold', 'موتور الطي', 'يلف المراية على القاعدة.', 'سنه ينكسر من ضربة أو طي باليد: طگطگة.', Role.spring, motion: Sway(p(118, -50, -40), V.up, -.3, speed: .3))
    ..rod(dark, p(118, -62, -40), p(118, -20, -40), 14, sides: 28)
    ..cog(white, -62, -56, 20, 30, hole: 14, at: p(118, 0, -40), axis: V.up);
  k('foot', 'القاعدة', 'مربوطة بالباب.', 'براغيها ترتخي فتصفّر بالسرعة.', Role.pins)
    ..box(dark, p(140, -74, -40), const V(70, 18, 40), axes: axes, cut: 5)
    ..box(dark, p(176, -60, -40), const V(8, 60, 56), axes: axes, cut: 3);
  k('cam', 'كاميرا أو لمبة أرضية', 'بأنواع منها: كاميرا 360 تحت المراية.', 'عدستها توسخ.', Role.chip)
    ..rod(dark, p(20, -66, -34), p(20, -56, -34), 9, sides: 24)
    ..rod(glass, p(20, -68, -34), p(20, -66, -34), 6, sides: 20);
  k.plug(p(180, -40, -40), s, on: 'foot', wiring: 'أسلاك الموتورات والتسخين والإشارة، كلها تمر من مفصل الباب.', pins: 8);
  for (final (id, x, y, z) in const [('shell', -120.0, 40.0, -110.0), ('lampa', -120.0, 40.0, -80.0), ('unit', -60.0, 20.0, -40.0), ('motors', -60.0, 90.0, -40.0), ('sensor', -60.0, -66.0, -20.0), ('ball', -20.0, 10.0, 0.0), ('screws', -20.0, 10.0, 0.0), ('back', 40.0, -14.0, 40.0), ('heat', 80.0, -28.0, 80.0), ('glass', 130.0, -44.0, 130.0), ('fold', 40.0, 60.0, -60.0), ('foot', 60.0, 30.0, -60.0), ('cam', -100.0, -40.0, -80.0), ('plug', 70.0, 30.0, -60.0), ('wires', 70.0, 30.0, -60.0)]) {
    k[id].piece.away = p(x, y, z);
  }
}

void _seat(Work k) {
  const x = V.front, z = V.right;
  k.grain = .2;
  final low = k('rails', 'السكك السفلية', 'مربوطة بأرضية السيارة.', 'تلم أوساخ فالكرسي يعلگ.', Role.friction);
  const go = Slide(x, 26, speed: .25);
  final high = k('sliders', 'السكك المتحركة', 'الكرسي يمشي وياها.', 'كراتها تتآكل فالكرسي يلعب.', Role.bearing, motion: go);
  final screws = k('screws', 'اللوالب الطويلة', 'الصامولة تمشي عليها فيمشي الكرسي.', 'يابسة أو بيها شعر وتراب، نظّفها وشحّمها.', Role.gear, motion: const Spin(V(0, -92, 0), x, 1.5));
  for (final (i, c) in const [-86.0, 86.0].indexed) {
    low.box(iron, V(0, -100, c), const V(240, 8, 26), cut: 1.4);
    high.box(steel, V(0, -88, c), const V(200, 9, 18), cut: 1.4);
    (i == 0 ? screws.piece : k.more('screws', Spin(V(0, -92, c), x, 1.5)).piece).of(gold).cylinder(V(-100, -92, c + 14), V(100, -92, c + 14), 3.4, sides: 8);
  }
  k.motor(const V(96, -76, 0), z, 13, 40, shaft: 30, turns: 'لوالب السكة', speed: 1.5, name: 'موتور السكة');
  k('flex', 'السلك المرن', 'ينقل اللف من الموتور للجهتين.', 'ينقطع من جهة فالكرسي يميل ويعلگ.', Role.wire)
    ..pipe(dark, const [V(96, -76, -44), V(98, -84, -60), V(100, -92, -72)], 3, sides: 10, steps: 10)
    ..pipe(dark, const [V(96, -76, 34), V(98, -84, 60), V(100, -92, 98)], 3, sides: 10, steps: 10);
  k('frame', 'هيكل الكرسي', 'أنابيب فولاذ.', 'لحامه ينكسر من وزن زايد فتسمع صرير.', Role.body)
    ..pipe(iron, const [V(-90, -56, -90), V(96, -46, -90), V(104, -46, -70), V(104, -46, 70), V(96, -46, 90), V(-90, -56, 90), V(-90, -56, -90)], 6, sides: 12, steps: 60)
    ..pipe(iron, const [V(-94, -50, -84), V(-124, 60, -80), V(-138, 128, -60), V(-140, 134, 0), V(-138, 128, 60), V(-124, 60, 80), V(-94, -50, 84)], 6, sides: 12, steps: 60);
  k('lift', 'أذرع الرفع', 'ترفع وتنزل الكرسي.', 'مسمارها ينبري فالكرسي ينزل من جهة.', Role.move, motion: const Sway(V(70, -86, 0), z, .2, speed: .25));
  for (final c in const [-86.0, 86.0]) {
    for (final a in const [-70.0, 70.0]) {
      k['lift'].box(orange, V(a, -70, c), const V(9, 40, 5), axes: ((x + V.up * -.4).unit, (V.up + x * .4).unit, z), cut: 1);
    }
  }
  k('tilt', 'موتور الظهر', 'يلف ترس المفصل فينزل الظهر.', 'ترسه ينكسر من أحد يدفع الكرسي من ورا.', Role.magnet)
    ..rod(dark, const V(-104, -40, -20), const V(-104, -40, 30), 12, sides: 24)
    ..rod(steel, const V(-104, -40, -76), const V(-104, -40, 76), 3.4)
    ..cog(steel, -5, 5, 20, 30, hole: 3, at: const V(-104, -40, 80), axis: z)
    ..cog(steel, -5, 5, 20, 30, hole: 3, at: const V(-104, -40, -80), axis: z);
  k('foam', 'الإسفنج والجلد', 'تحته حساس الجالس والتسخين.', 'ينهبط من جهة السايق.', Role.seal, cut: 1)
    ..box(seat, const V(4, -24, -40), const V(200, 34, 90), cut: 10)
    ..box(seat, const V(4, -24, 48), const V(200, 34, 82), cut: 10, gone: true)
    ..box(seat, const V(-116, 60, -40), const V(30, 150, 90), axes: ((x + V.up * .24).unit, (V.up - x * .24).unit, z), cut: 10)
    ..box(seat, const V(-116, 60, 44), const V(30, 150, 78), axes: ((x + V.up * .24).unit, (V.up - x * .24).unit, z), cut: 10, gone: true)
    ..box(seat, const V(-146, 160, 0), const V(26, 40, 80), cut: 9);
  k('lumbar', 'كيس الظهر', 'ينتفخ ويسند ظهرك.', 'يسرّب فينزل بعد دقايق.', Role.passage).box(blue, const V(-100, 24, 30), const V(12, 40, 60), axes: ((x + V.up * .24).unit, (V.up - x * .24).unit, z), cut: 5);
  k('hall', 'حساس الموقع', 'يعد لفات الموتور ويحفظ المكان.', 'يضيع العد فالذاكرة تخربط.', Role.sense).box(green, const V(96, -76, 40), const V(16, 16, 8), cut: 1.6);
  final sheet = k('module', 'كمبيوتر الكرسي', 'يحفظ وضعية كل سايق.', 'مشروب ينزل عليه من فوق.', Role.chip);
  k.circuit(sheet, const V(-10, -72, 0), x, z * -1, 70, 60, chips: const [(-8, 8, 14), (18, -10, 9)], seed: 151);
  k('switch', 'مفاتيح الجنب', 'شكلها مثل الكرسي حتى تعرفها بدون ما تشوف.', 'تتوسخ فتقطع.', Role.pins)
    ..box(dark, const V(20, -34, 108), const V(110, 26, 8), cut: 3)
    ..box(grey, const V(26, -36, 114), const V(50, 8, 6), cut: 2.6)
    ..box(grey, const V(-14, -28, 114), const V(8, 26, 6), axes: ((x + V.up * .2).unit, (V.up - x * .2).unit, z), cut: 2.6);
  k.plug(const V(-10, -80, 40), z, on: 'module', wiring: 'تغذية بفيوز 30 أمبير، شبكة، وأسلاك الموتورات.', pins: 6, size: 1.4);
  for (final (id, a, y, c) in const [('rails', 0.0, -80.0, 0.0), ('sliders', 0.0, -50.0, 0.0), ('screws', 0.0, -66.0, 0.0), ('can', 70.0, -50.0, 0.0), ('armature', 120.0, -50.0, 0.0), ('flex', 70.0, -70.0, 0.0), ('lift', 0.0, -30.0, 0.0), ('frame', 0.0, 0.0, 0.0), ('tilt', -80.0, 0.0, 0.0), ('foam', 0.0, 120.0, 0.0), ('lumbar', 0.0, 40.0, 60.0), ('hall', 70.0, -50.0, 40.0), ('module', 0.0, -20.0, 60.0), ('switch', 0.0, 10.0, 60.0), ('plug', 0.0, -20.0, 80.0), ('wires', 0.0, -20.0, 80.0)]) {
    k[id].piece.away = V(a, y, c);
  }
}

void _wiper(Work k) {
  const s = Work.side, d = Work.near;
  const axes = (s, V.up, d);
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  k
    ..axis = d
    ..grain = .2;
  final hub = p(20, -40);
  k.motor(p(-52, -58, -10), s, 17, 46, shaft: 34, turns: 'ترس المسّاحة', speed: 2);
  k.worm(k['armature'], p(-2, -58, -10), p(32, -58, -10), 4.6);
  k('wheel', 'ترس المسّاحة', 'يلف مرة لكل حركة رايح جاي.', 'أسنانه تنكسر من مسّاحة متجمدة.', Role.gear, motion: Spin(hub, d, .6))
    ..cog(white, -14, -6, 27, 42, at: hub, hole: 5)
    ..rod(steel, hub - d * 18, hub + d * 16, 5, sides: 18);
  k('park', 'تماس التوقف', 'قرص نحاس بيه مكان مقطوع، يخلي المسّاحة توقف تحت دايماً.', 'يحترق فتوقف بنص الجامة.', Role.contact)
    ..arc(gold, -5.4, -4.6, 15, 20, 30, 340, at: hub, soft: 0, sides: 40)
    ..leaf(copper, [for (final y in const [-2.0, 2.0]) [hub + s * 40 + V.up * y - d * 5, hub + s * 28 + V.up * y - d * 3, hub + s * 18 + V.up * y - d * 4.4]], .6);
  k('house', 'علبة الترس', 'تحمي الترس من ماي الجامة.', 'يدخلها ماي فتصدي.', Role.seal, cut: 150).turn(alloy, const [(-20, 5), (-20, 32), (0, 32), (0, 29), (-17, 29), (-17, 5)], at: hub, sides: 44, soft: .8);
  k('crank', 'الذراع الدوّار', 'يدفع ويسحب العمود.', 'صامولته ترتخي فالموتور يلف والمسّاحة واقفة.', Role.friction, motion: Spin(hub, d, .6))
    ..box(steel, hub + V.up * 12 + d * 14, const V(12, 36, 4), axes: axes, cut: 1.4)
    ..ball(steel, hub + V.up * 26 + d * 19, 6, sides: 18)
    ..nut(steel, 16, 21, 8, at: hub, axis: d);
  const from = -110.0, to = 110.0, top = 6.0;
  final rods = k('rods', 'أعمدة النقل', 'توصّل الحركة للجهتين.', 'مفاصلها البلاستك تطلع من مكانها: مسّاحة وحدة توقف.', Role.pins);
  for (final x in const [from, to]) {
    rods
      ..rod(iron, hub + V.up * 26 + d * 19, p(x, top - 26, 19), 4, sides: 12)
      ..ball(white, p(x, top - 26, 19), 7, sides: 18);
  }
  final pivots = k('pivots', 'المحاور', 'تعبر من البدي ويركب عليها الذراع.', 'تصدي وتثقل فالموتور يحترق.', Role.bearing);
  final arms = k('arms', 'أذرع المسّاحة', 'بيها سبرنگ يضغط على الجامة.', 'سبرنگها يضعف فتترك خطوط.', Role.spring, motion: Sway(p(from, top), d, -1.1, speed: .6)), blades = k('blades', 'مطاط المسّاحة', 'يمسح الماي بحافته.', 'يتشقق من الشمس: خطوط وصوت.', Role.move, motion: Sway(p(from, top), d, -1.1, speed: .6));
  for (final (i, x) in const [from, to].indexed) {
    final at = p(x, top), motion = Sway(at, d, -1.1, speed: .6), way = V.up.turned(d, 1.45), t = d.cross(way);
    pivots
      ..rod(alloy, at - d * 10, at + d * 24, 9, sides: 24)
      ..rod(steel, at - d * 14, at + d * 36, 5, sides: 16)
      ..box(steel, p(x, top - 13, 12), const V(10, 34, 4), axes: axes, cut: 1.2);
    (i == 0 ? arms : k.more('arms', motion))
      ..box(dark, at + way * 60 + d * 36, const V(8, 130, 5), axes: (t * -1, way, d), cut: 1.6)
      ..nut(steel, 36, 42, 8, at: at, axis: d)
      ..spring(steel, at + way * 14 + d * 32, at + way * 44 + d * 32, 3, .7, turns: 10);
    (i == 0 ? blades : k.more('blades', motion))
      ..box(dark, at + way * 124 + d * 32, const V(4, 150, 5), axes: (t * -1, way, d), cut: 1.2)
      ..box(rubber, at + way * 124 + d * 26, const V(1.6, 148, 8), axes: (t * -1, way, d), cut: .3);
  }
  k('pump', 'مضخة ماي الجامة', 'تدفع الماي للرشاشات.', 'تنحرق إذا اشتغلت والخزان فارغ.', Role.passage)
    ..rod(dark, p(-150, -90, 0), p(-150, -56, 0), 12, sides: 26)
    ..rod(dark, p(-150, -84, 0), p(-128, -84, 0), 4)
    ..pipe(rubber, [p(-150, -56, 0), p(-150, -40, 0), p(-140, -20, 6), p(-134, 20, 10), p(-130, 40, 14)], 3, sides: 10, steps: 16);
  k('jets', 'الرشاشات', 'فتحتها بگد إبرة.', 'تنسد من كلس، نظّفها بدبوس.', Role.filter).box(dark, p(-128, 44, 14), const V(20, 9, 14), axes: axes, cut: 2.4);
  k.plug(p(40, -66, -14), V.up * -1, on: 'house', wiring: 'سرعة بطيئة، سريعة، توقف، وأرضي.', pins: 4, up: s, fall: d);
  for (final (id, x, y, z) in const [('can', -60.0, -50.0, 0.0), ('armature', -20.0, -90.0, 0.0), ('house', 30.0, -110.0, 0.0), ('park', 60.0, -40.0, 0.0), ('wheel', 0.0, -50.0, 30.0), ('crank', 0.0, -14.0, 60.0), ('rods', 0.0, 0.0, 20.0), ('pivots', 0.0, 30.0, 0.0), ('arms', 0.0, 64.0, 0.0), ('blades', 0.0, 100.0, 0.0), ('pump', -40.0, -20.0, 0.0), ('jets', -40.0, 0.0, 0.0), ('plug', 30.0, -124.0, 0.0), ('wires', 30.0, -124.0, 0.0)]) {
    k[id].piece.away = p(x, y, z);
  }
}

void _headlamp(Work k) {
  const s = Work.side, d = Work.near;
  const axes = (s, V.up, d);
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  k
    ..axis = s
    ..grain = .2;
  k('house', 'العلبة', 'تمسك كل شي وتتربط بالبدي.', 'أذنها تنكسر من ضربة خفيفة. تنباع وحدها.', Role.body, cut: 1)
    ..box(dark, p(-20, 66), const V(170, 4, 150), axes: axes, cut: 1.2)
    ..box(dark, p(-20, -66), const V(170, 4, 150), axes: axes, cut: 1.2)
    ..box(dark, p(-20, 0, -74), const V(170, 130, 4), axes: axes, cut: 1.2)
    ..box(dark, p(-104, 40), const V(4, 52, 146), axes: axes, cut: 1.2)
    ..box(dark, p(-104, -46), const V(4, 40, 146), axes: axes, cut: 1.2)
    ..box(dark, p(-20, 0, 74), const V(170, 130, 4), axes: axes, cut: 1.2, gone: true);
  k('lens', 'الزجاجة', 'بلاستك شفاف مطلي ضد الشمس.', 'طلاؤه يخلص فيصفر ويضعف الضوء.', Role.seal, cut: 1)
    ..box(glass, p(68, 0, -40), const V(3, 128, 68), axes: axes, cut: .8)
    ..box(glass, p(68, 0, 34), const V(3, 128, 80), axes: axes, cut: .8, gone: true);
  // the projector
  k('reflector', 'العاكس', 'يجمع ضوء اللمبة باتجاه واحد.', 'يسود أو يتقشر فالضوء يضعف وهو جديد.', Role.magnet, cut: 130)
    .turn(alloy, [(-66, 9), for (var i = 0; i <= 8; i++) (-64.0 + i * 5.4, 12 + 30 * math.sqrt(i / 8)), for (var i = 8; i >= 0; i--) (-61.6 + i * 5.4, 9 + 30 * math.sqrt(i / 8))], at: p(0, 8), sides: 48, soft: 0);
  k('bulb', 'اللمبة', 'هالوجين أو زينون أو LED.', 'تنحرق كل كم سنة. بدّل الاثنين سوية.', Role.heater)
    ..rod(glass, p(-60, 8), p(-30, 8), 5.4, sides: 20)
    ..rod(steel, p(-74, 8), p(-60, 8), 8, sides: 24)
    ..pipe(orange, [p(-58, 5), p(-46, 6), p(-44, 10), p(-42, 6), p(-40, 10), p(-38, 6), p(-36, 10), p(-58, 11)], .8, sides: 6, steps: 24)
    ..disc(steel, -76, -73, 13, at: p(0, 8), sides: 30);
  k('shutter', 'حاجز الواطي والعالي', 'ينزل للعالي ويصعد للواطي.', 'يعلگ فيبقى واطي أو عالي.', Role.move, motion: const Slide(V.up, -10, speed: .5, hard: true))
    ..box(dark, p(-14, -8), const V(3, 26, 60), axes: axes, cut: .8)
    ..rod(copper, p(-14, -46), p(-14, -28), 9, sides: 24);
  k('ball', 'العدسة', 'زجاجة ثخينة تركّز الضوء وتقلبه.', 'تتغبر من جوّا.', Role.passage, cut: 0)
    ..turn(glass, [(12, 0), (12, 33), for (var i = 0; i <= 7; i++) (14 + 20 * math.sin(math.pi / 2 * i / 7), 33 * math.cos(math.pi / 2 * i / 7))], at: p(0, 8), sides: 40, soft: 0)
    ..ring(steel, 6, 14, 33, 38, at: p(0, 8), sides: 44, soft: .6);
  k('level', 'موتور الارتفاع', 'ينزل الضوء من تحمّل السيارة حتى ما يعمي اللي قدامك.', 'ذراعه ينكسر فالضوء يبقى للأرض.', Role.gear, motion: const Slide(s, 5, speed: .4))
    ..rod(white, p(-66, -40), p(-40, -40), 3.4, sides: 12)
    ..ball(white, p(-38, -40), 5, sides: 16);
  k['level'].box(blue, p(-84, -42), const V(34, 30, 34), axes: axes, cut: 2);
  k('drl', 'ضوا النهار', 'LED وراه أنبوب ينشر الضوء.', 'نقاط منه تنطفي، وينبدل كامل.', Role.wire)
    .pipe(lamp, [p(52, 50, -60), p(54, 54, 0), p(54, 50, 50), p(54, 20, 62), p(54, -20, 64)], 4, sides: 12, steps: 26);
  k('turn', 'لمبة الإشارة', 'برتقالية أو LED.', 'ترمش بسرعة يعني محروقة.', Role.contact)
    ..rod(amber, p(16, -46, 38), p(36, -46, 38), 8, sides: 22)
    ..turn(alloy, const [(4, 9), (30, 20), (30, 18.6), (6, 8)], at: p(0, -46, 38), sides: 32, soft: 0);
  final sheet = k('ballast', 'وحدة الزينون أو الـLED', 'تعطي الفولتية اللي تحتاجها اللمبة.', 'تدخلها رطوبة من تحت اللايت.', Role.chip);
  k.circuit(sheet, p(-20, -84, 10), s, d * -1, 64, 50, chips: const [(-12, 4, 14), (16, -8, 8)], seed: 161);
  k('cover', 'الغطاء الخلفي', 'تفتحه حتى تبدّل اللمبة.', 'ما ينركب زين فيدخل ماي وتراب.', Role.filter)
    ..disc(rubber, -112, -104, 24, at: p(0, 4), sides: 40, soft: 1)
    ..disc(rubber, -118, -112, 18, at: p(0, 4), sides: 36, soft: 1);
  k('vent', 'فتحة التنفس', 'تخلي الهواء يطلع والماي ما يدخل.', 'تنسد فيبقى ندى بداخله.', Role.bearing).pipe(rubber, [p(-100, 52, -40), p(-116, 52, -40), p(-120, 40, -40)], 5, sides: 12, steps: 8);
  k('screws', 'براغي العيار', 'ترفع وتنزل وتحرّك الضوء يمين ويسار.', 'تصدي أو تنفلت فيعمي الضوء.', Role.friction)
    ..rod(white, p(-120, 54, 40), p(-60, 30, 30), 3, sides: 10)
    ..cog(white, -4, 4, 9, 14, at: p(-122, 54, 40), hole: 0);
  k.plug(p(-106, -46, -30), s * -1, on: 'house', wiring: 'واطي، عالي، إشارة، ضوا النهار، موتور الارتفاع، وأرضي.', pins: 8);
  for (final (id, x, y, z) in const [('cover', -80.0, 0.0, 0.0), ('vent', -60.0, 40.0, 0.0), ('screws', -40.0, 60.0, 0.0), ('house', 0.0, 0.0, -110.0), ('level', -30.0, -60.0, 30.0), ('bulb', -20.0, 30.0, 70.0), ('reflector', 0.0, 10.0, 40.0), ('shutter', 24.0, -60.0, 40.0), ('ball', 40.0, 10.0, 40.0), ('drl', 70.0, 10.0, 0.0), ('turn', 60.0, -40.0, 20.0), ('lens', 120.0, 0.0, 0.0), ('ballast', 0.0, -60.0, 0.0), ('plug', -40.0, -20.0, -110.0), ('wires', -40.0, -20.0, -110.0)]) {
    k[id].piece.away = p(x, y, z);
  }
}

void _tailLamp(Work k) {
  const s = Work.side, d = Work.near;
  const axes = (s, V.up, d);
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  k
    ..axis = d
    ..grain = .2;
  k('house', 'العلبة', 'بلاستك مقسوم لغرف حتى الألوان ما تختلط.', 'تنشق فيدخلها ماي.', Role.body, cut: 1).crate(grey, p(0, 0, -10), const V(200, 110, 50), 2.6, gone: const [V.right], axes: axes);
  for (final x in const [-34.0, 36.0]) {
    k['house'].box(grey, p(x, 0, -8), const V(2, 106, 42), axes: axes, cut: 0);
  }
  k('mirror', 'العواكس', 'تنشر ضوء اللمبة على كل الغرفة.', 'تسود من لمبة أقوى من المطلوب.', Role.magnet);
  for (final x in const [1.0, 68.0]) {
    k['mirror'].turn(alloy, [(-30, 9), for (var i = 0; i <= 6; i++) (-28 + i * 4.6, 10 + 21 * math.sqrt(i / 6)), for (var i = 6; i >= 0; i--) (-26.6 + i * 4.6, 8 + 21 * math.sqrt(i / 6))], at: p(x, 0), sides: 40, soft: 0, whole: true);
  }
  void bulb(String id, String name, String job, String trouble, double x, Stuff stuff, Role role) => k(id, name, job, trouble, role)
    ..ball(stuff, p(x, 0, -2), 10, sides: 24)
    ..rod(steel, p(x, 0, -26), p(x, 0, -9), 7.4, sides: 22)
    ..pipe(orange, [p(x - 4, 0, -9), p(x - 3, 2, -2), p(x, -1, 0), p(x + 3, 2, -2), p(x + 4, 0, -9)], .7, sides: 6, steps: 16);
  bulb('turn', 'لمبة الإشارة', 'ترمش من تدوّر.', 'محروقة: الجهة كلها ترمش بسرعة.', 1, amber, Role.heater);
  bulb('back', 'لمبة الرجوع', 'تشتغل من تحط على R.', 'محروقة، أو مفتاح وضع الگير.', 68, lamp, Role.move);
  final leds = k('leds', 'لوحة الـLED', 'ضوا التيل ضعيف، وضوا البريك نفسها بقوة أكثر.', 'صف منها يطفي، والكمبيوتر يطلع كود.', Role.chip)..box(board, p(-68, 0, -18), const V(58, 96, 1.6), axes: axes, cut: .3);
  for (var i = 0; i < 4; i++) {
    for (var j = 0; j < 7; j++) {
      leds
        ..box(white, p(-88 + i * 13.4, -39 + j * 13.0, -16.4), const V(6, 6, 1.6), axes: axes, cut: .3)
        ..box(red, p(-88 + i * 13.4, -39 + j * 13.0, -15.2), const V(4, 4, .8), axes: axes, cut: 0);
    }
  }
  k('sockets', 'قواعد اللمبات', 'تنفتل ربع لفة وتطلع.', 'تذوب أو تصدي فالضوا يقطع.', Role.contact);
  for (final x in const [1.0, 68.0]) {
    k['sockets']
      ..rod(dark, p(x, 0, -46), p(x, 0, -34), 13, sides: 26)
      ..box(dark, p(x, 0, -52), const V(16, 12, 14), axes: axes, cut: 1.4);
  }
  k('strip', 'خطوط التوصيل', 'صفيحة نحاس توزع الكهرباء على القواعد.', 'التأريض يصدي: لمبات غريبة تشتغل سوية.', Role.wire)
    ..box(copper, p(0, -22, -37), const V(180, 4, 1.2), axes: axes, cut: 0)
    ..box(copper, p(0, 22, -37), const V(180, 4, 1.2), axes: axes, cut: 0)
    ..box(copper, p(1, 0, -37), const V(4, 44, 1.2), axes: axes, cut: 0)
    ..box(copper, p(68, 0, -37), const V(4, 44, 1.2), axes: axes, cut: 0);
  k('guide', 'ناشر الضوء', 'يخلي الـLED تبين خط واحد مو نقاط.', 'يصفر.', Role.passage).box(white, p(-68, 0, -4), const V(58, 100, 3), axes: axes, cut: .8);
  final lens = k('lens', 'الزجاجة الملوّنة', 'أحمر للبريك، أصفر للإشارة، أبيض للرجوع.', 'شق صغير يدخّل ماي ويصدّي كل شي.', Role.seal, cut: 1);
  for (final (x, wide, stuff) in const [(-68.0, 64.0, red), (1.0, 68.0, amber), (69.0, 62.0, glass)]) {
    lens
      ..box(stuff, p(x, 47, 18), V(wide, 16, 4), axes: axes, cut: 1)
      ..box(stuff, p(x, -8, 18), V(wide, 94, 4), axes: axes, cut: 1, gone: true);
  }
  k('ring', 'جلدة البدي', 'تمنع الماي يدخل للصندوق.', 'تتلف: ماي بمكان السپير.', Role.filter).pipe(rubber, [p(-96, 51, -40), p(96, 51, -40), p(96, -51, -40), p(-96, -51, -40), p(-96, 51, -40)], 3.4, sides: 10, smooth: false);
  k('nuts', 'صواميل التثبيت', 'من داخل الصندوق.', 'الشد الزايد يكسر العلبة.', Role.pins);
  for (final (x, y) in const [(-80.0, 40.0), (86.0, -40.0)]) {
    k['nuts']
      ..rod(steel, p(x, y, -56), p(x, y, -34), 2.6)
      ..nut(steel, -54, -47, 7, at: p(x, y), axis: d);
  }
  k.plug(p(-20, 0, -36), d * -1, on: 'house', wiring: 'تيل، بريك، إشارة، رجوع، وأرضي واحد للكل.', pins: 5, fall: V.up * -1);
  for (final (id, x, z) in const [('ring', -90.0, -90.0), ('nuts', -120.0, -120.0), ('sockets', -70.0, -60.0), ('strip', -46.0, -40.0), ('house', -20.0, -20.0), ('leds', 20.0, 20.0), ('mirror', 36.0, 40.0), ('turn', 60.0, 60.0), ('back', 60.0, 60.0), ('guide', 66.0, 66.0), ('lens', 110.0, 110.0), ('plug', -40.0, -110.0), ('wires', -40.0, -110.0)]) {
    k[id].piece.away = p(x * 1.3, x * -.7, z);
  }
}

void _horn(Work k) {
  const s = Work.side;
  k
    ..axis = s
    ..grain = .2;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + Work.near * z;
  const shake = Slide(s, 1.6, speed: 7);
  k('cup', 'العلبة', 'فولاذ مكبوس تلم الملف.', 'تصدي من مكانها قدام الراديتر.', Role.body, cut: 128).turn(iron, const [(-34, 5), (-34, 36), (-28, 42), (4, 42), (4, 50), (6, 50), (6, 39.6), (-27, 39.6), (-31.6, 34.6), (-31.6, 5)], sides: 48, soft: .6);
  k.coil(-28, -8, 13, 30, job: 'يسحب القلب والصفيحة.', trouble: 'يحترق من ضغطة طويلة.', turns: 8, layers: 7, cut: 124);
  k('core', 'القلب الثابت', 'مغناطيس من يمر التيار.', 'نادراً يخرب.', Role.magnet).disc(steel, -36, -10, 10);
  k('armature2', 'القلب المتحرك', 'مربوط بالصفيحة ويضرب القلب الثابت.', 'يصدي فالصوت ينبح.', Role.move, motion: shake)
    ..disc(steel, -7, 4, 12)
    ..disc(steel, 4, 16, 4);
  k('skin', 'الصفيحة الرنانة', 'فولاذ رفيع يهتز 400 مرة بالثانية.', 'تتشقق أو تصدي فالصوت يضعف.', Role.friction, cut: 122, motion: shake).turn(steel, const [(4.4, 4), (4.4, 20), (6.4, 30), (6.4, 49), (7.4, 49), (7.4, 30), (5.4, 20), (5.4, 4)], sides: 48, soft: 0);
  k('points', 'تماسات القطع', 'تنفتح وتنسد وتخلي الصفيحة تهتز.', 'تحترق وتسود: الهورن يطگ مرة ويسكت.', Role.contact)
    ..box(copper, p(-4, 31, 10), const V(1.4, 20, 7), axes: (s, V.up, Work.near), cut: .2)
    ..rod(gold, p(-3.4, 24, 10), p(-1, 24, 10), 3, sides: 14)
    ..rod(gold, p(-1, 24, 10), p(1.6, 24, 10), 3, sides: 14)
    ..box(copper, p(2.2, 31, 10), const V(1.4, 20, 7), axes: (s, V.up, Work.near), cut: .2);
  k('screw', 'برغي العيار', 'يضبط قوة وصفاء الصوت.', 'لفّه ربع لفة وجرّب، مو أكثر.', Role.gear)
    ..rod(gold, p(-44, 28, 10), p(-4, 28, 10), 2.8, sides: 12)
    ..nut(gold, -44, -39, 6, at: p(0, 28, 10), axis: s);
  k('ring', 'حلقة العزل', 'تفصل الصفيحة عن العلبة وتمنع الماي.', 'تتلف فيدخل ماي ويسكت.', Role.seal, cut: 128).ring(rubber, 2, 4.4, 43, 50, sides: 48, soft: .2);
  k('snail', 'الحلزون', 'يكبّر الصوت، والطويل نغمته أغلظ.', 'يتجمع بيه طين وماي، فتحته لازم لتحت.', Role.passage, cut: 128).turn(dark, const [(8, 6), (8, 50), (24, 48), (30, 30), (30, 4), (28, 4), (28, 28), (22, 45), (10, 47), (10, 6)], sides: 52, soft: .8);
  k['snail'].pipe(dark, [for (var i = 0; i <= 16; i++) p(20 + i * .8, 0) + V.up.turned(s, .4 + i * .27) * (20 + i * 2.2)], 8, sides: 14, steps: 40, radius: (t) => .6 + 1.5 * t * t);
  k('bolts', 'براشيم الجمع', 'تلم العلبتين.', 'ما تنفتح، ينبدل كامل.', Role.pins);
  for (var i = 0; i < 6; i++) {
    final v = V.up.turned(s, i * math.pi / 3 + .4) * 46.6;
    k['bolts'].rod(steel, v + s * -1, v + s * 13, 1.8, sides: 10);
  }
  k('bracket', 'حامل مرن', 'صفايح نابض حتى الاهتزاز ما ينتقل للبدي.', 'ينكسر فيصير الصوت مكتوم.', Role.spring)
    ..box(steel, p(-38, 46), const V(2, 100, 16), axes: (s, V.up, Work.near), cut: .4)
    ..box(steel, p(-41, 46), const V(2, 100, 16), axes: (s, V.up, Work.near), cut: .4);
  k.bolt(k['bracket'], p(-41, 88), s * -1, 4, 14);
  final waves = k('waves', 'الصوت', 'مو قطعة: 110 ديسبل تقريباً من مترين.', 'ضعيف: الفولتية نازلة أو التأريض.', Role.heater);
  for (var i = 0; i < 3; i++) {
    waves.arc(lamp, -.6, .6, 26.0 + i * 11, 27.4 + i * 11, -30, 30, at: p(40, 0), axis: Work.near, soft: .1, sides: 12);
  }
  k.plug(p(-34, -26), s * -1, on: 'cup', wiring: '12 فولت من الريليه وأرضي.');
  k.line(['bracket', 'cup', 'coil', 'core', 'armature2', 'points', 'ring', 'skin', 'snail', 'waves'], gap: 14, stays: 'armature2');
  k['screw'].piece.away = k['cup'].piece.away! + V.up * 40;
  k['bolts'].piece.away = k['snail'].piece.away! + V.up * 0 + s * 24;
  k['plug'].piece.away = k['wires'].piece.away = k['cup'].piece.away! - V.up * 40;
}

void _camera(Work k) {
  const s = Work.side;
  k
    ..axis = s
    ..grain = .2;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + Work.near * z;
  const axes = (s, V.up, Work.near);
  k('glass', 'جامة السيارة', 'الكاميرا تشوف منها.', 'وسخ أو نفس أو ثلج قدامها: توقف.', Role.passage, cut: 1)
    ..box(glass, p(96, 20, -20), const V(4, 150, 60), axes: ((s + V.up * .4).unit, (V.up - s * .4).unit, Work.near), cut: .8)
    ..box(glass, p(96, 20, 40), const V(4, 150, 60), axes: ((s + V.up * .4).unit, (V.up - s * .4).unit, Work.near), cut: .8, gone: true);
  k('hood', 'قمع الظل', 'أسود ومسنّن حتى يمنع اللمعة.', 'يقع من مكانه فتنعمي من الشمس.', Role.friction, cut: 1)
    .box(dark, p(58, -26), const V(48, 2, 70), axes: ((s + V.up * -.1).unit, (V.up + s * .1).unit, Work.near), cut: .3);
  for (var i = 0; i < 6; i++) {
    k['hood'].box(dark, p(40.0 + i * 7.4, -22.0 - i * .8), const V(1.4, 5, 66), axes: axes, cut: 0);
  }
  k('barrel', 'أنبوب العدسات', 'يمسك العدسات بمسافات بالمايكرون.', 'يتحرك من حرارة أو ضربة فتغبّش الصورة.', Role.gear, cut: 124).turn(dark, const [(-8, 12), (-8, 15), (22, 15), (24, 20), (38, 20), (38, 17), (26, 16.4), (24, 12)], sides: 40, soft: .4);
  final lenses = k('lenses', 'العدسات', 'خمس إلى سبع عدسات وراها بعض.', 'تنخدش أو يصير بيها ندى.', Role.magnet, cut: 116);
  for (final (h, r, bend) in const [(33.0, 16.0, 5.0), (24.0, 12.0, -3.0), (16.0, 11.4, 4.0), (8.0, 11.4, -3.0), (0.0, 11.4, 4.0)]) {
    lenses.turn(glass, [(h - 2, 0), for (var i = 0; i <= 5; i++) (h - 2 - bend * .3 * (1 - i * i / 25), r * i / 5), (h + 2, r), for (var i = 5; i >= 0; i--) (h + 2 + bend * (1 - i * i / 25), r * i / 5)], sides: 34, soft: 0);
  }
  k('filter', 'فلتر الأشعة', 'يمنع الأشعة الحمراء تخربط الألوان.', 'يتقشر فالصورة تصير وردية.', Role.filter, cut: 116).disc(red, -6, -5, 11);
  k('chip', 'شريحة الصورة', 'مليونين نقطة أو أكثر تحس بالضوء.', 'تحمى بالصيف فتطفي لحد ما تبرد.', Role.sense)
    ..box(dark, p(-15, 0), const V(3, 22, 26), axes: axes, cut: .4)
    ..box(blue, p(-13, 0), const V(1, 15, 20), axes: axes, cut: 0)
    ..box(green, p(-12.4, 0), const V(.4, 11, 15), axes: axes, cut: 0, lift: .2);
  final sheet = k('board', 'لوحة المعالجة', 'تعرف من الصورة: خط، سيارة، شخص، إشارة.', 'تضيع العيار بعد فصل أو تبديل جامة.', Role.chip);
  k.circuit(sheet, p(-22, 0), Work.near * -1, V.up, 84, 60, chips: const [(-20, 0, 18), (24, 12, 11), (24, -14, 9)], seed: 171);
  k('pad', 'وسادة الحرارة', 'تنقل حرارة المعالج للغلاف.', 'تجف فتحمى وتطفي.', Role.heater).box(white, p(-28, 0, 20), const V(5, 22, 22), axes: axes, cut: 1);
  k('back', 'الغلاف الخلفي', 'ألمنيوم بريش تبريد.', 'ينغطي بأوراق أو جهاز فوق الطبلون فيحمى.', Role.body);
  k['back'].box(alloy, p(-34, 0), const V(5, 68, 92), axes: axes, cut: 1.4);
  for (var i = 0; i < 8; i++) {
    k['back'].box(alloy, p(-42, 0, -38 + i * 11), const V(12, 62, 2.6), axes: axes, cut: .4);
  }
  k('bracket', 'القاعدة على الجامة', 'ملصوقة بالجامة بدقة.', 'ترتخي درجة وحدة: السيارة تشوف الخط غلط.', Role.bearing)
    .box(dark, p(24, 40), const V(110, 4, 80), axes: ((s + V.up * .1).unit, (V.up - s * .1).unit, Work.near), cut: 1.2);
  k('heater', 'سلك تسخين الجامة', 'ينشّف الندى قدام العدسة.', 'ينقطع فتغبّش بالشتا.', Role.wire)
    .pipe(orange, [p(84, -34, -34), p(84, -34, 10), p(80, -26, 10), p(80, -26, -34), p(77, -18, -34), p(77, -18, 10)], .8, sides: 6, smooth: false);
  final view = k('view', 'مجال الرؤية', 'مو قطعة: هذا اللي تشوفه، 50 إلى 120 درجة.', 'أي شي معلّق بالمراية يقطعه.', Role.contact);
  for (final (y, z) in const [(1.0, 1.0), (1.0, -1.0), (-1.0, 1.0), (-1.0, -1.0)]) {
    view.rod(lamp, p(38, y * 10, z * 12), p(170, y * 46, z * 62), .7, sides: 5, cut: 0);
  }
  k.plug(p(-26, -30, -20), V.up * -1, on: 'board', wiring: 'تغذية وشبكة سريعة للبريك والستيرن.', pins: 6, up: s, fall: s * -1);
  k.line(['back', 'pad', 'board', 'chip', 'filter', 'lenses', 'barrel'], gap: 18, stays: 'filter');
  final f = k['barrel'].piece.away!, b = k['board'].piece.away!;
  k['lenses'].piece.away = f + V.up * -60;
  k['bracket'].piece.away = V.up * 40;
  for (final (id, a) in const [('hood', 30.0), ('heater', 60.0), ('glass', 80.0), ('view', 60.0)]) {
    k[id].piece.away = f + s * a;
  }
  k['plug'].piece.away = k['wires'].piece.away = b - V.up * 16;
}

void _sonar(Work k) {
  const s = Work.side;
  k
    ..axis = s
    ..grain = .2;
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + Work.near * z;
  const axes = (s, V.up, Work.near);
  k('bumper', 'الدعامية', 'الحساس يطلع من فتحتها.', 'صبغ ثخين أو كسر حوالينه يخربط القراءة.', Role.body, cut: 124).ring(red, 18, 24, 16, 62, sides: 52, soft: 1);
  k('ring', 'الحلقة المطاط', 'تعزل الاهتزاز عن الدعامية.', 'تطلع من مكانها فيصفّر دايماً.', Role.seal, cut: 122).ring(rubber, 14, 27, 12.6, 15.6, sides: 40, soft: .8);
  const shake = Slide(s, 1, speed: 8);
  k('cup', 'الغشاء', 'كوب ألمنيوم رقيق هو اللي يهتز.', 'ينبعج من حصوة أو يتغطى بطين.', Role.move, cut: 120, motion: shake).turn(alloy, const [(4, 10), (4, 12), (28, 12), (28, 0), (26, 0), (26, 10)], sides: 36, soft: .5);
  k('disc', 'قرص السيراميك', 'الكهرباء تخليه ينبض، والصوت الراجع يخليه يطلع كهرباء.', 'ينشق أو ينفك لصقه: الحساس ساكت.', Role.sense, cut: 0, motion: shake)
    ..disc(gold, 23.4, 25.8, 8, sides: 30)
    ..disc(steel, 22.8, 23.4, 6.4, sides: 28);
  k('foam', 'السيليكون', 'يسكت الاهتزاز بسرعة حتى يسمع الصدى.', 'ييبس فيشوف حاجز ماكو.', Role.filter, cut: 118).disc(white, 6, 21, 9.4, sides: 32);
  k('leads', 'سلكين القرص', 'أرفع من شعرة.', 'ينقطعون من الرجّات.', Role.wire)
    ..pipe(copper, [p(23, 3, 3), p(12, 5, 6), p(0, 4, 4), p(-10, 3, 2)], .6, sides: 6, steps: 14)
    ..pipe(copper, [p(23, -3, 3), p(12, -5, 6), p(0, -4, 4), p(-10, -3, 2)], .6, sides: 6, steps: 14);
  k('coil', 'المحوّلة الصغيرة', 'ترفع الفولتية من 12 إلى أكثر من 100 حتى يهتز القرص.', 'تنحرق فيسكت.', Role.coil)
    ..box(iron, p(-16, 12), const V(12, 10, 14), axes: axes, cut: 1)
    ..rod(copper, p(-16, 12, -9), p(-16, 12, 9), 4.4, sides: 18);
  final sheet = k('board', 'اللوحة', 'تحسب الوقت بين الصوت والصدى: كل ملي ثانية 17 سانتي.', 'رطوبة تاكلها من فيشتها.', Role.chip);
  k.circuit(sheet, p(-14, 0), s, V.up, 40, 44, chips: const [(-6, -4, 10), (12, -12, 6)], seed: 181, thick: 1.2);
  k('house', 'جسم الحساس', 'بلاستك مليان سيليكون ضد الماي.', 'مشبكه ينكسر فينزل من مكانه.', Role.friction, cut: 1).crate(dark, p(-16, 0), const V(48, 54, 26), 2, gone: const [V.right, V.front], axes: axes);
  final waves = k('waves', 'الصوت الرايح', 'مو قطعة: 40 ألف هزة بالثانية، ما تسمعها.', 'هواء قوي أو مطر يشتته.', Role.passage), back = k('echo', 'الصدى الراجع', 'مو قطعة: كل ما تأخر فالحاجز أبعد.', 'حاجز رفيع أو مايل ما يرجّعه.', Role.contact);
  for (var i = 0; i < 4; i++) {
    waves.arc(lamp, -.5, .5, 14.0 + i * 13, 15.2 + i * 13, -26, 26, at: p(26, 0), axis: Work.near, soft: .1, sides: 12);
  }
  for (var i = 0; i < 3; i++) {
    back.arc(green, -.5, .5, 12.0 + i * 13, 13.2 + i * 13, 154, 206, at: p(112, 0), axis: Work.near, soft: .1, sides: 12);
  }
  k('wall', 'الحاجز', 'أي شي: حايط، سيارة، طفل.', 'حديدة رفيعة أو رصيف واطي ما ينشاف. لا تعتمد عليه وحده.', Role.magnet).box(grey, p(120, -4), const V(8, 90, 60), axes: axes, cut: 2);
  k.plug(p(-40, 0), s * -1, on: 'board', wiring: '12 فولت، أرضي، وإشارة وحدة رايح جاي.', pins: 3);
  k.line(['board', 'foam', 'disc', 'cup', 'ring', 'bumper'], gap: 14, stays: 'disc');
  final b = k['board'].piece.away!, f = k['bumper'].piece.away!;
  k['house'].piece.away = b - V.up * 70;
  k['coil'].piece.away = b + V.up * 30;
  k['leads'].piece.away = k['foam'].piece.away! + V.up * 24;
  for (final id in ['waves', 'echo', 'wall']) {
    k[id].piece.away = f;
  }
  k['plug'].piece.away = k['wires'].piece.away = b - s * 14;
}

void _rainSensor(Work k) {
  const s = Work.side, d = Work.near;
  const axes = (s, V.up, d);
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  k('glass', 'الجامة', 'الضوء ينعكس من وجهها الخارجي.', 'خدش أو جامة تجارية تغيّر القراءة.', Role.body).box(glass, p(0, 34), const V(190, 7, 90), axes: axes, cut: .8);
  final drops = k('drops', 'قطرات المطر', 'مو قطعة: كل قطرة تطلّع جزء من الضوء لبرّا.', 'حشرة أو وسخ يحسبها مطر.', Role.passage), dice = math.Random(12);
  for (var i = 0; i < 16; i++) {
    drops.ball(blue, p(-80 + dice.nextDouble() * 160, 38, -30 + dice.nextDouble() * 66), 3 + dice.nextDouble() * 4, flat: .5, sides: 14);
  }
  k('gel', 'طبقة الجل', 'تلزگه على الجامة بدون هواء بينهم.', 'فقاعة وحدة تخليه يمسح وحده.', Role.seal).box(lamp, p(0, 29), const V(120, 2, 60), axes: axes, cut: .6);
  k('prism', 'العدسة المشتركة', 'توجّه الضوء بزاوية 45 حتى ينعكس كله.', 'تنخدش من فك غلط.', Role.magnet)
    ..box(glass, p(0, 24), const V(116, 6, 56), axes: axes, cut: 1)
    ..plate(glass, [p(-56, 21), p(-24, 21), p(-44, 4), p(-56, 12)], d * 40)
    ..plate(glass, [p(56, 21), p(24, 21), p(44, 4), p(56, 12)], d * 40);
  k('senders', 'مرسلات الضوء', 'LED أشعة تحت الحمراء، ما تشوفها العين.', 'تضعف فيصير بطيء.', Role.heater);
  k('receivers', 'المستقبلات', 'تقيس شگد رجع من الضوء.', 'تنعمي من شمس قوية لحظة.', Role.sense);
  for (final z in const [-14.0, 14.0]) {
    k['senders']
      ..rod(red, p(-48, -4, z), p(-46, 3, z), 5, sides: 20)
      ..ball(red, p(-46, 3, z), 5, sides: 18);
    k['receivers']
      ..rod(dark, p(48, -4, z), p(46, 3, z), 5, sides: 20)
      ..ball(dark, p(46, 3, z), 5, sides: 18);
  }
  final beams = k('beams', 'مسار الضوء', 'مو قطعة: يصعد، يضرب وجه الجامة، ويرجع.', 'ينقص الراجع كل ما زاد المطر.', Role.wire);
  for (final z in const [-14.0, 14.0]) {
    beams
      ..rod(orange, p(-46, 6, z), p(-12, 37, z), .9, sides: 6, cut: 0)
      ..rod(orange, p(-12, 37, z), p(20, 8, z), .9, sides: 6, cut: 0)
      ..rod(orange, p(20, 8, z), p(46, 6, z), .9, sides: 6, cut: 0);
  }
  k('light', 'حساس الضوا', 'يشغّل الإنارة وية المغرب والأنفاق.', 'ملصق على الجامة فوقه: الضوا شغّال بالنهار.', Role.contact)
    ..rod(gold, p(0, -4), p(0, 6), 7, sides: 24)
    ..ball(white, p(0, 6), 6.4, flat: .7, sides: 20);
  final sheet = k('board', 'اللوحة', 'تحسب السرعة المطلوبة وتخبر المسّاحة على سلك LIN.', 'رطوبة من ندى الجامة.', Role.chip);
  k.circuit(sheet, p(0, -6), s, d * -1, 112, 52, chips: const [(-22, 6, 10), (24, -4, 8)], seed: 191);
  k('spring', 'مشبك الضغط', 'يكبسه على الجامة.', 'يرتخي فيدخل هواء بين الجل والجامة.', Role.spring)
    .pipe(steel, [p(-70, 24, 36), p(-66, -10, 36), p(-30, -22, 36), p(0, -26, 36), p(30, -22, 36), p(66, -10, 36), p(70, 24, 36)], 1.6, sides: 8, steps: 30);
  k('case', 'الغلاف', 'يحميه ويثبته ورا المراية.', 'مشبكه ينكسر.', Role.friction, cut: 1).crate(dark, p(0, -8), const V(130, 24, 62), 2, gone: const [V.right, V.up], axes: axes);
  k.plug(p(65, -8), s, on: 'case', wiring: '12 فولت، أرضي، وسلك LIN.', pins: 3);
  for (final (id, x, y) in const [('drops', 0.0, 84.0), ('glass', 0.0, 66.0), ('beams', 0.0, 10.0), ('gel', 0.0, 46.0), ('prism', 0.0, 28.0), ('senders', 0.0, 8.0), ('receivers', 0.0, 8.0), ('light', 0.0, 8.0), ('board', 0.0, -8.0), ('case', 0.0, -36.0), ('spring', 0.0, -60.0), ('plug', 10.0, -36.0), ('wires', 10.0, -36.0)]) {
    k[id].piece.away = p(x, y);
  }
}

/// Wires that get warm, in a seat or on the [glass] at the back.
void _heating(Work k, bool pane) {
  const s = Work.side, d = Work.near;
  const axes = (s, V.up, d);
  V p(double x, double y, [double z = 0]) => s * x + V.up * y + d * z;
  k.grain = .2;
  if (pane) {
    k('glass', 'الجامة الخلفية', 'الخطوط مطبوعة على وجهها الداخلي.', 'تنكسر فتنبدل وية الخطوط.', Role.body).plate(glass, [p(-120, -64), p(120, -64), p(96, 70), p(-96, 70)], d * 5, soft: true);
    final lines = k('lines', 'خطوط التسخين', 'فضة وسيراميك، كل خط يحمى وحده.', 'خدش يقطع خط واحد، فيبقى مكانه مغبش.', Role.heater);
    for (var i = 0; i < 10; i++) {
      final y = -52 + i * 12.0, w = 110 - (y + 64) * .179;
      if (i == 6) {
        lines
          ..box(orange, p((-w - 8) / 2, y, 3.2), V(w - 8, 1.6, .8), axes: axes, cut: 0, lift: .3)
          ..box(orange, p((w + 8) / 2, y, 3.2), V(w - 8, 1.6, .8), axes: axes, cut: 0, lift: .3);
      } else {
        lines.box(orange, p(0, y, 3.2), V(w * 2, 1.6, .8), axes: axes, cut: 0, lift: .3);
      }
    }
    k('broken', 'مكان القطع', 'مو قطعة: خط مقطوع من مسح قوي أو ملصق.', 'يتصلّح بصبغ فضة خاص، أرخص من الجامة.', Role.contact).rod(red, p(0, 20, 3), p(0, 20, 4.4), 7, sides: 24);
    k('bars', 'العمودين الجانبيين', 'يوزعون التيار على كل الخطوط.', 'ينفك طرفهم فالكل يوقف.', Role.wire);
    for (final a in const [-1.0, 1.0]) {
      k['bars'].pipe(copper, [p(a * 110, -58, 3.4), p(a * 88, 64, 3.4)], 2.2, sides: 8, smooth: false);
    }
    k('tabs', 'أطراف التوصيل', 'ملحومة على العمودين.', 'تنفك من سحب السلك. تنلصق بإيبوكسي ناقل.', Role.pins)
      ..box(gold, p(-101, 0, 8), const V(12, 14, 3), axes: axes, cut: .6)
      ..box(gold, p(101, 0, 8), const V(12, 14, 3), axes: axes, cut: .6);
    k('aerial', 'هوائي الراديو', 'خطوط فوق ما تحمى، بس تستقبل.', 'مقصوصة فالراديو يشوّش.', Role.passage)
      ..box(gold, p(0, 64, 3.2), const V(150, 1.2, .8), axes: axes, cut: 0, lift: .3)
      ..box(gold, p(30, 60, 3.2), const V(1.2, 8, .8), axes: axes, cut: 0, lift: .3);
    k('drops', 'الندى', 'مو قطعة: رطوبة السيارة على الجامة الباردة.', 'شغّل المكيّف وياه حتى ينشف أسرع.', Role.filter);
    final dice = math.Random(8);
    for (var i = 0; i < 30; i++) {
      k['drops'].ball(blue, p(-90 + dice.nextDouble() * 180, 10 + dice.nextDouble() * 18, 4), 1 + dice.nextDouble() * 1.8, sides: 7);
    }
    k('relay', 'ريليه التوقيت', 'يطفي بعد ربع ساعة حتى ما تتعب البطارية.', 'يلزگ أو يحترق.', Role.move)
      ..box(dark, p(150, -40), const V(30, 34, 26), axes: axes, cut: 2)
      ..box(gold, p(142, -62), const V(6, 12, 1.4), axes: axes, cut: .2)
      ..box(gold, p(158, -62), const V(6, 12, 1.4), axes: axes, cut: .2);
    k['relay'].pipe(red, [p(142, -24), p(136, -10, 6), p(108, 0, 10)], 1.8, sides: 8, steps: 12);
    k('ground', 'التأريض', 'الجهة الثانية تروح للبدي.', 'برغي مصدي فالتسخين يضعف.', Role.bearing).pipe(dark, [p(-102, 0, 10), p(-126, -10, 8), p(-138, -50, 4), p(-138, -80, 0)], 1.8, sides: 8, steps: 14);
    for (final (id, z, x) in const [('glass', -60.0, -40.0), ('drops', -30.0, -20.0), ('lines', 0.0, 0.0), ('broken', 20.0, 14.0), ('bars', 30.0, 20.0), ('aerial', 0.0, 0.0), ('tabs', 70.0, 46.0), ('relay', 50.0, 50.0), ('ground', 70.0, 46.0)]) {
      k[id].piece.away = p(x, x * -.4, z);
    }
    // the current comes from the relay, runs through every line, and stops where one is broken
    for (final y in const [-52.0, -28.0, -4.0, 8.0, 44.0]) {
      final w = 110 - (y + 64) * .179;
      k.way('wire', [p(142, -24, 2), p(124, -4, 8), p(103, 0, 6), p(w + 1, y * .5, 5), p(w - 1, y, 5), for (final x in const [.5, 0.0, -.5]) p(w * x, y, 5), p(1 - w, y, 5), p(-w - 1, y * .5, 5), p(-103, 0, 6), p(-126, -10, 8), p(-138, -50, 4), p(-138, -80)]);
    }
    k.way('wire', [p(142, -24, 2), p(124, -4, 8), p(103, 0, 6), p(99, 11, 5), p(94, 20, 5), p(50, 20, 5), p(10, 20, 5)]);
    return;
  }
  k('foam', 'إسفنجة الكرسي', 'تحت الحصيرة.', 'تنهبط فالسلك ينثني.', Role.body).box(amber, p(0, -34), const V(230, 40, 190), axes: axes, cut: 9);
  k('mat', 'الحصيرة', 'قماش يمسك السلك بمكانه.', 'تتجعد فتحمى نقطة وحدة.', Role.friction).box(white, p(0, -12), const V(200, 1.6, 160), axes: axes, cut: .3);
  final way = <V>[];
  for (var i = 0; i < 11; i++) {
    final x = -88.0 + i * 17.6;
    way.addAll(i.isEven ? [p(x, -9.6, -68), p(x, -9.6, 68)] : [p(x, -9.6, 68), p(x, -9.6, -68)]);
  }
  k('wire', 'سلك التسخين', 'كاربون أو نحاس مطلي، يحمى لحد 40 درجة.', 'ينكسر من ركبة أو طفل واقف عليه.', Role.heater).pipe(orange, way, 1.6, sides: 7, smooth: false);
  k('hot', 'النقطة الحارة', 'مو قطعة: مكان سلك نص مقطوع يحمى زيادة.', 'تحرق الجلد. اطفي التسخين فوراً.', Role.contact).ball(red, p(17.6, -9.6, 8), 7, flat: .5, sides: 18);
  k('ntc', 'حساس الحرارة', 'مقاومته تنقص من يحمى، فيفصل التيار.', 'ينقطع: ما يشتغل أبداً، أو يحمى كلش.', Role.sense)
    ..ball(green, p(-26.4, -8.4, -10), 4.6, sides: 16)
    ..pipe(dark, [p(-26.4, -8, -10), p(-20, -7, 30), p(-6, -9, 70), p(20, -20, 100)], 1.2, sides: 6, steps: 14);
  k('cover', 'جلد الكرسي', 'فوق الحصيرة.', 'لا تحط مسامير أو دبابيس بيه.', Role.seal, cut: 1)
    ..box(seat, p(0, 2, -72), const V(236, 6, 50), axes: axes, cut: 2.4)
    ..box(seat, p(0, 2, 24), const V(236, 6, 142), axes: axes, cut: 2.4, gone: true);
  k('fan', 'مروحة التهوية', 'بالكراسي اللي بيها تبريد: تسحب الهواء من ثقوب الجلد.', 'تنسد بوبر وتراب.', Role.move, motion: Spin(p(-40, -74), V.up, 2))
    ..blades(dark, p(-40, -78), V.up, 7, 25, 0, 9, 9, twist: 30, thick: 1.4, steps: 2)
    ..rod(dark, p(-40, -79), p(-40, -67), 7, sides: 20);
  final sheet = k('board', 'وحدة التحكم', 'ثلاث درجات حرارة، وتطفي وحدها بعد مدة.', 'تحترق من تماس بالحصيرة.', Role.chip);
  k.circuit(sheet, p(60, -78), s, d * -1, 60, 46, chips: const [(-10, 4, 12)], seed: 201);
  k('switch', 'مفتاح التسخين', 'لمباته تبين الدرجة.', 'يتوسخ فيقطع.', Role.magnet)
    ..box(dark, p(150, 20, 40), const V(30, 34, 12), axes: axes, cut: 3)
    ..box(red, p(150, 26, 47), const V(14, 3, 1), axes: axes, cut: 0)
    ..box(red, p(150, 20, 47), const V(14, 3, 1), axes: axes, cut: 0)
    ..box(amber, p(150, 14, 47), const V(14, 3, 1), axes: axes, cut: 0);
  k.plug(p(90, -78), s, on: 'board', wiring: 'تيار 5 إلى 8 أمبير، وحساس الحرارة.', pins: 4);
  for (final (id, x, y) in const [('cover', 0.0, 70.0), ('hot', 0.0, 46.0), ('ntc', 0.0, 40.0), ('wire', 0.0, 28.0), ('mat', 0.0, 10.0), ('foam', 0.0, -20.0), ('fan', 0.0, -50.0), ('board', 0.0, -50.0), ('switch', 30.0, 30.0), ('plug', 16.0, -50.0), ('wires', 16.0, -50.0)]) {
    k[id].piece.away = p(x, y);
  }
}
