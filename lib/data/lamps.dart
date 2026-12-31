import 'arabic.dart';
import 'models.dart';

/// Colour of a lamp on the dashboard. Makers follow the same order: red, yellow, then green and blue.
enum LampLight { red, amber, green, blue }

/// One lamp of the dashboard.
class Lamp {
  const Lamp(this.id, this.name, this.light, {this.severity, required this.drive, required this.meaning, required this.todo, this.blink, this.codes = const [], this.words = ''});

  /// also names the drawing in ui/lamp_picture.dart
  final String id;
  final String name;
  final LampLight light;

  /// null for a lamp that only says something is switched on
  final Severity? severity;

  /// answer to "can I drive?"
  final String drive;
  final String meaning;
  final String todo;

  /// what it means when the lamp flashes, for lamps where that is something else
  final String? blink;

  /// standard codes that go with the lamp
  final List<String> codes;

  /// other names people use, for the search
  final String words;
}

/// The lamps people ask about, the dangerous ones first.
const lamps = [
  Lamp(
    'oil',
    'ضغط الزيت',
    LampLight.red,
    severity: Severity.critical,
    drive: 'لا، وقّف حالاً',
    meaning: 'ضغط زيت المحرك نزل. الزيت يمنع الحديد يحك ببعضه، وبدونه المحرك يتلف خلال دقايق.',
    todo: 'وقّف بمكان أمين وطفّي المحرك. انتظر عشر دقايق وقيس الزيت بالسيخ، وكمّله إذا ناقص. إذا بقت شاعلة بعد التشغيل، لا تسوق واسحب السيارة للفيتر.',
    codes: ['P0524', 'P0520', 'P0521', 'P0522'],
    words: 'دهن المحرك ابريق oil',
  ),
  Lamp(
    'heat',
    'حرارة المحرك',
    LampLight.red,
    severity: Severity.critical,
    drive: 'لا، وقّف حالاً',
    meaning: 'مي التبريد صار حار أكثر من الحد. إذا تكمّل السواقة، راس المحرك يلتوي وتصليحه غالي.',
    todo: 'وقّف وطفّي المحرك وانتظر نص ساعة على الأقل. لا تفتح غطا الراديتر وهو حار، البخار يحرگ. من يبرد شوف مستوى المي والمروحة، ودوّر على تسريب.',
    codes: ['P0217', 'P0480', 'P0118', 'P0117'],
    words: 'تحمي حارة راديتر مي محرار temperature',
  ),
  Lamp(
    'brake',
    'البريك',
    LampLight.red,
    severity: Severity.critical,
    drive: 'لا، إلا إذا كان الهاندبريك',
    meaning: 'يا إما الهاندبريك مرفوع، يا إما دهن البريك ناقص، أو اكو عطل بالبريك نفسه.',
    todo: 'نزّل الهاندبريك للأخير. إذا بقت شاعلة، وقّف وشوف مستوى دهن البريك. إذا ناقص أو الدوسة تنزل لجوه، لا تسوق السيارة.',
    codes: ['P0504', 'P0571', 'C0131'],
    words: 'فرامل هاندبريك جلنط brake',
  ),
  Lamp(
    'battery',
    'شحن البطارية',
    LampLight.red,
    severity: Severity.high,
    drive: 'لأقرب فيتر، ولا تطفي المحرك',
    meaning: 'الدينمو ما ديشحن. السيارة هسه تمشي على البطارية وحدها، وتطفي من تخلص.',
    todo: 'طفّي المكيف والراديو والشواحن، وروح لأقرب فيتر. إذا حرارة المحرك صعدت وياها أو الستيرن صار ثگيل، يمكن القايش مگطوع: وقّف حالاً.',
    codes: ['P0562', 'P0620', 'P0621', 'P0622'],
    words: 'باتري دينمو كهرباء battery',
  ),
  Lamp(
    'airbag',
    'الإيرباگ',
    LampLight.red,
    severity: Severity.high,
    drive: 'إي، بس صلّحها قريب',
    meaning: 'اكو عطل بمنظومة الإيرباگ. ممكن ما يفتح وقت الحادث.',
    todo: 'السيارة تمشي عادي، بس افحصها عند مختص بأقرب وقت. لا تشتغل عليها بنفسك ولا تفتح الستيرن، لأن الإيرباگ ممكن ينفجر.',
    codes: ['B0001', 'B0010', 'B0020'],
    words: 'وسادة هوائية ايرباك srs airbag',
  ),
  Lamp(
    'belt',
    'حزام الأمان',
    LampLight.red,
    severity: Severity.low,
    drive: 'بعد ما تربط الحزام',
    meaning: 'السايق أو الراكب ما رابط الحزام. ببعض السيارات تشعل إذا حطيت حمل على الكرسي.',
    todo: 'اربط الحزام قبل لا تمشي. إذا مربوط وبقت شاعلة، فالعطل بقفل الحزام أو بحساس الكرسي.',
    codes: ['B0050'],
    words: 'belt seat',
  ),
  Lamp(
    'steering',
    'الستيرن الكهربائي',
    LampLight.red,
    severity: Severity.high,
    drive: 'لأقرب فيتر وبهدوء',
    meaning: 'مساعد الستيرن وقف أو حمى. الستيرن يبقى يشتغل، بس يصير ثگيل.',
    todo: 'خفف السرعة وامسك الستيرن زين، خصوصاً باللفّات. وقّف وطفّي السيارة ورجّع شغلها. إذا بقت، روح للفيتر.',
    codes: ['U0131', 'P0551'],
    words: 'مقود باور eps steering',
  ),
  Lamp(
    'door',
    'باب مفتوح',
    LampLight.red,
    severity: Severity.medium,
    drive: 'بعد ما تسده',
    meaning: 'واحد من الأبواب أو البنيد أو الصندوگ مو مسدود زين.',
    todo: 'وقّف وسد الأبواب كلها. البنيد المفتوح يطلع على الجامة بالسرعة. إذا كلها مسدودة، فالعطل بسويچ الباب.',
    words: 'صندوق بنيد door',
  ),
  Lamp(
    'engine',
    'التشيك (المحرك)',
    LampLight.amber,
    severity: Severity.medium,
    drive: 'إي، بهدوء',
    meaning: 'كمبيوتر المحرك لگه عطل وخزّن إله كود. ممكن شي بسيط مثل غطا البنزين، وممكن عطل بالاشتعال أو العادم.',
    todo: 'اقرا الكود من صفحة «قراءة السيارة» حتى تعرف السبب، وصلّحه قبل لا يكبر.',
    blink: 'المحرك ديقطّع، والبنزين يحترگ جوه الكتلايزر ويتلفه. خفف السرعة، ووقّف إذا السيارة تنتع، ولا تكمّل سفر.',
    codes: ['P0300', 'P0171', 'P0420', 'P0442'],
    words: 'جيك انجن check engine mil',
  ),
  Lamp(
    'abs',
    'ABS',
    LampLight.amber,
    severity: Severity.medium,
    drive: 'إي، بحذر',
    meaning: 'منظومة منع قفل العجلات وقفت. البريك العادي باقي يشتغل، بس العجلات ممكن تقفل بالبريك القوي.',
    todo: 'خلي مسافة أكبر، وخصوصاً بالمطر. إذا شعلت سوا ويا لمبة البريك الحمرة، وقّف ولا تسوق.',
    codes: ['U0121', 'C0110', 'C0060', 'C0121'],
    words: 'بريك فرامل عجلات',
  ),
  Lamp(
    'skid',
    'مانع الانزلاق',
    LampLight.amber,
    severity: Severity.medium,
    drive: 'إي، بحذر',
    meaning: 'منظومة ثبات السيارة مطفية أو بيها عطل. إذا مكتوب وياها OFF، فهي مطفية من الزر.',
    todo: 'اضغط زر OFF مرة، أو طفّي السيارة ورجّع شغلها. إذا بقت شاعلة، سوق بهدوء واقرا الكودات.',
    blink: 'هذا مو عطل. العجلات دتنزلق والمنظومة تشتغل حتى تثبّت السيارة. خفف رجلك من البنزين.',
    codes: ['C0196', 'C0186'],
    words: 'ثبات esp vsc traction تراكشن',
  ),
  Lamp(
    'tyre',
    'ضغط التايرات',
    LampLight.amber,
    severity: Severity.medium,
    drive: 'بعد ما تشوف التايرات',
    meaning: 'واحد من التايرات ضغطه واطي.',
    todo: 'وقّف وشوف التايرات بعينك. إذا واحد نازل واضح، بدّله. غير هيچ، قيس الضغط بأقرب محطة، والرقم الصحيح مكتوب على حافة باب السايق.',
    blink: 'إذا تغمز حوالي دقيقة وبعدين تثبت، فالعطل بحساس التاير نفسه، مو بالهوا.',
    codes: ['C0750'],
    words: 'اطار عجلة بنچر هوا tpms tire',
  ),
  Lamp(
    'gearbox',
    'الگير',
    LampLight.amber,
    severity: Severity.high,
    drive: 'لأقرب فيتر وبدون حمل',
    meaning: 'كمبيوتر الگير لگه عطل، أو دهن الگير صار حار هواية.',
    todo: 'وقّف وخلي الگير على P والمحرك شغال خمس دقايق حتى يبرد الدهن. إذا بقت، أو الگير ينتع وما يبدّل، روح للفيتر على مهلك.',
    codes: ['P0218', 'P0700', 'P0730'],
    words: 'ناقل كير قير gear transmission',
  ),
  Lamp(
    'fuel',
    'البنزين قليل',
    LampLight.amber,
    severity: Severity.low,
    drive: 'إي، لأقرب محطة',
    meaning: 'الخزان قرب يفرغ. المسافة الباقية تختلف من سيارة لسيارة.',
    todo: 'عبّي بنزين. لا تتعود تمشي على آخر الخزان، لأن مضخة البنزين تبرد بالبنزين نفسه.',
    codes: ['P0460', 'P0461', 'P0462'],
    words: 'بانزين وقود خزان fuel',
  ),
  Lamp(
    'pads',
    'فحمات البريك',
    LampLight.amber,
    severity: Severity.medium,
    drive: 'إي، بس لا تأجل',
    meaning: 'فحمات البريك قربت تخلص.',
    todo: 'بدّلها بأقرب وقت. إذا تسمع صوت حديد يحك من تدوس بريك، روح للفيتر نفس اليوم.',
    words: 'سفايف قماش فرامل دسكات pads',
  ),
  Lamp(
    'key',
    'المفتاح',
    LampLight.amber,
    severity: Severity.medium,
    drive: 'إذا اشتغل المحرك',
    meaning: 'السيارة ما تعرفت على المفتاح، فالمحرك ما يشتغل.',
    todo: 'قرّب المفتاح من زر التشغيل وجرّب. بدّل بطارية المفتاح، أو جرّب المفتاح السبير.',
    blink: 'إذا تغمز والسيارة مطفية ومقفولة، فالحماية شغالة. هذا شي طبيعي.',
    codes: ['P0513', 'U0167'],
    words: 'حماية بصمة سويچ ايموبلايزر key immobilizer',
  ),
  Lamp(
    'glow',
    'شمعات التسخين',
    LampLight.amber,
    severity: Severity.low,
    drive: 'إي، بعد ما تطفي',
    meaning: 'تطلع بسيارات الديزل. الشمعات دتسخّن المحرك قبل التشغيل.',
    todo: 'انتظر لحد ما تطفي اللمبة، وبعدها شغّل المحرك.',
    blink: 'إذا تغمز والمحرك شغال، اكو عطل بالمحرك أو بالشمعات. اقرا الكود.',
    codes: ['P0380', 'P0670', 'P0671'],
    words: 'ديزل كاز بلكات glow',
  ),
  Lamp(
    'filter',
    'فلتر الدخان',
    LampLight.amber,
    severity: Severity.medium,
    drive: 'إي، ويفضّل خط سريع',
    meaning: 'تطلع بسيارات الديزل. فلتر العادم امتلى سخام ويحتاج ينظف نفسه.',
    todo: 'سوق على خط سريع حوالي 20 دقيقة بدون توقف حتى يحترگ السخام. إذا بقت، أو شعلت وياها لمبة التشيك، روح للفيتر قبل لا ينسد.',
    codes: ['P2463', 'P2002', 'P2452'],
    words: 'ديزل عادم سخام dpf',
  ),
  Lamp(
    'warning',
    'تحذير عام',
    LampLight.amber,
    severity: Severity.medium,
    drive: 'حسب الرسالة',
    meaning: 'اكو تنبيه ثاني مكتوب بشاشة الطبلون.',
    todo: 'اقرا الرسالة بالشاشة، هي تگول شنو المشكلة. إذا المثلث أحمر، وقّف أول وبعدين اقراها.',
    words: 'مثلث warning',
  ),
  Lamp(
    'service',
    'الصيانة',
    LampLight.amber,
    severity: Severity.low,
    drive: 'إي',
    meaning: 'وصل موعد الصيانة أو تبديل زيت المحرك. هذا تذكير، مو عطل. بس بسيارات فورد ممكن تعني عطل بالمحرك أو الگير.',
    todo: 'بدّل الزيت والفلتر، وخلي الفيتر يصفّر التذكير. إذا سيارتك فورد، اقرا الكود أول.',
    words: 'سبانة مفتاح تبديل دهن service',
  ),
  Lamp(
    'bulb',
    'گلوب محترگ',
    LampLight.amber,
    severity: Severity.low,
    drive: 'إي، بالنهار',
    meaning: 'واحد من لايتات السيارة الخارجية ما ديشتغل.',
    todo: 'شغّل اللايتات ودور حول السيارة وشوف ياهو الطافي، وبدّل الگلوب قبل الليل.',
    words: 'لايت ضوه مصباح bulb',
  ),
  Lamp(
    'washer',
    'مي الماسحات',
    LampLight.amber,
    severity: Severity.low,
    drive: 'إي',
    meaning: 'خزان مي تنظيف الجامة قرب يفرغ.',
    todo: 'عبّي الخزان بمي نظيف ومحلول تنظيف الجام. مكانه جوه البنيد، وعلى غطاه رسمة الماسحة.',
    words: 'جامة زجاج washer',
  ),
  Lamp(
    'cold',
    'المحرك بارد',
    LampLight.blue,
    drive: 'إي، بهدوء',
    meaning: 'المحرك بعده بارد. تطفي وحدها خلال دقايق.',
    todo: 'سوق بدون دورات عالية لحد ما تطفي. إذا ما تطفي أبد، يمكن الثرموستات بقى مفتوح.',
    codes: ['P0128'],
    words: 'زرگة حرارة ثرموستات cold',
  ),
  Lamp(
    'high',
    'اللايت العالي',
    LampLight.blue,
    drive: 'إي',
    meaning: 'اللايت العالي شغال.',
    todo: 'نزّله من تجي سيارة بوجهك أو تمشي ورا سيارة، حتى ما تعمي السايق.',
    words: 'هاي ضوه عالي زرگة high beam',
  ),
  Lamp(
    'low',
    'اللايتات',
    LampLight.green,
    drive: 'إي',
    meaning: 'لايتات السيارة شغالة.',
    todo: 'طفّيها قبل لا تنزل إذا سيارتك ما تطفيها وحدها، حتى ما تخلص البطارية.',
    words: 'ضوه مصابيح lights',
  ),
  Lamp(
    'signal',
    'الإشارة',
    LampLight.green,
    drive: 'إي',
    meaning: 'إشارة اللفّة أو الفلشر شغال.',
    todo: 'إذا صارت تغمز أسرع من العادة، اكو گلوب إشارة محترگ.',
    words: 'فلشر غماز اشارات signal',
  ),
  Lamp(
    'fog',
    'لايت الضباب',
    LampLight.green,
    drive: 'إي',
    meaning: 'لايت الضباب شغال.',
    todo: 'طفّيه من يروح الضباب، لأن الخلفي منه يعمي السايق اللي وراك.',
    words: 'ضوه fog',
  ),
  Lamp(
    'cruise',
    'مثبّت السرعة',
    LampLight.green,
    drive: 'إي',
    meaning: 'مثبّت السرعة شغال.',
    todo: 'لا تستخدمه بالمطر أو الزحمة. ينطفي من تدوس بريك.',
    codes: ['P0565', 'P0581'],
    words: 'كروز cruise',
  ),
  Lamp(
    'ready',
    'جاهزة (هايبرد)',
    LampLight.green,
    drive: 'إي',
    meaning: 'تطلع بسيارات الهايبرد والكهرباء. السيارة جاهزة تمشي، حتى لو المحرك ساكت.',
    todo: 'قبل لا تنزل، خلي الگير على P وطفّي السيارة. هي تمشي بدون صوت إذا أحد داس بنزين.',
    words: 'ready hybrid كهربائية ريدي',
  ),
];

final _keys = [for (final l in lamps) normalize('${l.name} ${l.words}').toLowerCase()];
final _fillers = {for (final w in const ['لمبة', 'لمبه', 'اللمبة', 'لمبات', 'ضوه', 'علامة', 'رمز', 'الطبلون', 'طبلون', 'شاعلة', 'شعلت']) normalize(w)};

/// Lamps whose names contain every word that was typed. "لمبة الزيت" finds the oil lamp.
List<Lamp> searchLamps(String typed) {
  final all = normalize(typed).toLowerCase().split(RegExp(r'\s+')).where((w) => w.length > 1).toList();
  final asked = all.any(_fillers.contains);
  final words = [
    for (final w in all)
      if (!_fillers.contains(w)) w.startsWith('ال') && w.length > 4 ? w.substring(2) : w,
  ];
  if (words.isEmpty) return asked ? lamps.take(4).toList() : const [];
  return [
    for (final (i, l) in lamps.indexed)
      if (words.every(_keys[i].contains)) l,
  ];
}
