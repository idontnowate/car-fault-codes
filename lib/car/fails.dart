import '../data/models.dart';

/// The ways a part fails, as they are played on the 3D car, with what the movement means.
enum Fail {
  cut('الدائرة مقطوعة', 'النبضات توقف بنص الطريق: سلك مقطوع أو فيشة مفتوحة، فالإشارة ما توصل.'),
  flat('ماكو إشارة', 'الكمبيوتر ينتظر إشارة القطعة وما يوصله أي تغيير: القطعة تالفة أو سلكها مفصول.'),
  ground('الإشارة واطية', 'النبضات تنزل على حديد السيارة قبل ما توصل: غالباً السلك لامس البدي، أو التغذية ما توصل.'),
  power('الإشارة عالية', 'السلك بيه جهد أعلى من الحد: لامس كهرباء، أو الدائرة مقطوعة، أو القطعة تالفة.'),
  short('تماس كهربائي', 'سلك مجروح لامس البدي أو سلك ثاني، فالتيار يروح بمكان غلط.'),
  load('تيار زايد', 'القطعة تسحب تيار أكثر من المسموح، فالكمبيوتر يفصلها حتى يحميها.'),
  isolation('ضعف عزل', 'جزء من كهرباء الجهد العالي يتسرّب للبدي. لا تلمس الأسلاك البرتقالية.'),
  wire('خلل بالدائرة', 'الإشارة تمشي وتختفي بين الكمبيوتر والقطعة: افحص الفيشة والسلك قبل ما تبدّل القطعة.'),
  noise('الإشارة متقطعة', 'النبضات توصل مرة وتضيع مرة: غالباً فيشة مرخية أو سلك مجروح.'),
  bus('خلل بشبكة الاتصال', 'أسلاك الشبكة بين الكمبيوترات بيها قطع أو تماس، فالرسائل تتخربط.'),
  silent('انقطاع اتصال', 'الشبكة تسأل هذا الكمبيوتر وما يرجع جواب.'),
  wrong('بيانات غلط', 'الجواب يوصل، بس المعلومة اللي بيه غلط أو ما تتطابق وية باقي الكمبيوترات.'),
  value('قراءة غير منطقية', 'الإشارة توصل، بس القراءة طالعة من الحدود الطبيعية (الأخضر).'),
  under('أوطأ من المطلوب', 'المؤشر نازل تحت الحد الطبيعي (الأخضر).'),
  over('أعلى من المطلوب', 'المؤشر صاعد فوق الحد الطبيعي (الأخضر).'),
  differ('قراءتين ما تتطابق', 'السيارة تقارن قراءتين لازم يكونن سوية، وطلعن مختلفات.'),
  calib('يحتاج تعيير', 'نقطة الصفر مالت القطعة مو بمكانها: تحتاج تعيير أو برمجة.'),
  slow('استجابة بطيئة', 'القطعة تستجيب، بس متأخرة عن أمر الكمبيوتر.'),
  lean('الخليط فقير', 'الهواء (الأزرق) أكثر من البنزين (البرتقالي): هواء زايد يدخل، أو البنزين اللي يوصل قليل.'),
  rich('الخليط غني', 'البنزين (البرتقالي) أكثر من الهواء (الأزرق): بنزين زايد يدخل، أو الهواء قليل.'),
  stuck('تعليق', 'القطعة تحاول تتحرك وترجع لمكانها: عالگة.'),
  mech('خلل ميكانيكي', 'الخلل بحركة القطعة نفسها (تآكل أو كسر أو تعليق)، مو بالكهرباء.'),
  leak('تسرّب', 'اللي يطلع من هنا لازم يبقى داخل: دوّر على شق أو وصلة مرخية.'),
  block('الجريان قليل', 'الجريان يوصل لهنا ويتكدّس: الممر مسدود أو الصمام ما يفتح زين.'),
  flood('الجريان زايد', 'يمر من هنا أكثر من المطلوب: الصمام ما يسد زين أو باقي مفتوح.'),
  heat('حرارة زايدة', 'الموج الأحمر هو الحرارة اللي طلعت من الحد المسموح.'),
  cold('ما يحمى بوقته', 'الحرارة تبقى واطية وما توصل للحد الطبيعي (الأخضر): الثرموستات باقي مفتوح والماي يبرّد المحرك طول الوقت.'),
  misfire('تفويت اشتعال', 'كل السلندرات تشتعل بالدور، والسلندر المؤشر يفوّت دوره.'),
  weak('سلندر أضعف', 'السلندرات تشتعل بالدور، والسلندر المؤشر ما يعطي نفس القوة.'),
  knock('طرق بالمحرك', 'موجات الطرق تطلع من السلندر ويسمعها الحساس.'),
  inner('خلل داخلي', 'الخلل داخل القطعة نفسها، مو بالسلك.'),
  slip('انزلاق', 'الجهتين لازم يندارن بنفس السرعة، ووحدة منهن تتأخر.'),
  timing('التوقيت مو مضبوط', 'العلامتين لازم يجن سوية، ووحدة منهن متقدمة أو متأخرة.'),
  worn('الكفاءة ضعيفة', 'القطعة تشتغل، بس أضعف من المطلوب.'),
  plain('عطل مسجّل', 'هنا مكان القطعة اللي يحچي عنها الكود.');

  const Fail(this.label, this.meaning);
  final String label, meaning;

  /// Something is wrong with the signal, so its shape can be drawn.
  bool get electric => const {cut, flat, ground, power, short, wire, noise, value, under, over, differ, slow, lean, rich}.contains(this);

  /// The wire between the part and its control unit is shown.
  bool get wired => electric || const {load, isolation, bus, silent, wrong, calib}.contains(this);
}

const _byFault = {
  'open': Fail.cut, 'nosig': Fail.flat, 'noact': Fail.flat, 'low': Fail.ground, 'short_gnd': Fail.ground, 'isolation': Fail.isolation, //
  'high': Fail.power, 'short_bat': Fail.power, 'short': Fail.short, 'overload': Fail.load,
  'circuit': Fail.wire, 'erratic': Fail.noise, 'invalid': Fail.wrong, 'incompat': Fail.wrong, 'lost': Fail.silent, 'bus': Fail.bus,
  'range': Fail.value, 'perf': Fail.value, 'corr': Fail.differ, 'calib': Fail.calib, 'toolow': Fail.under, 'toohigh': Fail.over, 'lean': Fail.lean, 'rich': Fail.rich,
  'slow': Fail.slow, 'stuck_off': Fail.stuck, 'stuck_on': Fail.stuck, 'stuck_open': Fail.stuck, 'stuck_closed': Fail.stuck, 'stuck': Fail.stuck, 'mech': Fail.mech,
  'leak': Fail.leak, 'overflow': Fail.flood, 'noflow': Fail.block, 'blocked': Fail.block, 'hot': Fail.heat, 'thermostat': Fail.cold,
  'misfire': Fail.misfire, 'balance': Fail.weak, 'knock': Fail.knock,
  'internal': Fail.inner, 'slip': Fail.slip, 'timing': Fail.timing, 'eff': Fail.worn, 'fault': Fail.plain, 'generic': Fail.plain,
};

/// Parts whose own work is what fails, even when the code only says "malfunction".
const _byPart = {
  'misfire': Fail.misfire, 'compression': Fail.weak, 'overheat': Fail.heat, 'evap_leak': Fail.leak, 'intake_leak': Fail.leak, //
  'crank_cam_corr': Fail.timing, 'tcc': Fail.slip, 'gear_ratio': Fail.slip, 'catalyst': Fail.worn,
};

final _aboutWire = RegExp('دائرة|تغذية|سلك|أسلاك|فيشة|خط البيانات'), _aboutSignal = RegExp('إشارة|قراءة|قيمة');

/// Titles where not the signal is low or high, but what is measured.
final _aboutAmount = RegExp('^(انخفاض|ارتفاع) (ضغط|مستوى|عزم|تيار)|الفاكيوم ضعيف');

Fail failOf(String part, FaultKind fault, String title) {
  final f = _byFault[fault.id] ?? Fail.plain;
  if (f == Fail.ground || f == Fail.power) {
    if (_aboutAmount.hasMatch(title)) return f == Fail.ground ? Fail.under : Fail.over;
    // so little resistance means that the current has found a shorter way
    if (title.contains('مقاومة منخفضة')) return Fail.short;
  }
  if (title.contains('عزل') && (part.startsWith('hv_') || f == Fail.plain)) return Fail.isolation;
  // the voltage of the car itself
  if (part == 'batt12' && f == Fail.ground) return Fail.under;
  if (part == 'batt12' && f == Fail.power) return Fail.over;
  if (part == 'network' && (f == Fail.plain || f == Fail.wire)) return Fail.silent;
  if (f == Fail.plain || (f == Fail.value || f == Fail.differ) && _byPart.containsKey(part)) {
    return _byPart[part] ?? (_aboutWire.hasMatch(title) ? Fail.wire : (_aboutSignal.hasMatch(title) ? Fail.value : f));
  }
  return f;
}

/// What flows through a piece, for leaks and blockages.
enum Medium { air, exhaust, fuel, vapour, water, oil, gas }

Medium mediumOf(String part) => switch (part) {
      'evap' || 'evap_leak' || 'evap_pressure' || 'purge' || 'g_vac' => Medium.vapour,
      'injector' || 'fuel_reg' || 'rail_press' || 'rail_sensor' || 'fuel_pump' || 'inj_pump' || 'icp' || 'fuel_cut' || 'water_fuel' || 'fuel_level' => Medium.fuel,
      'coolant_pump' || 'coolant_valve' || 'thermostat' || 'ect' || 'coolant_level' || 'overheat' || 'hv_batt_cool' || 'fan' => Medium.water,
      'egr' || 'egr_cooler' || 'dpf' || 'dpf_sensor' || 'scr' || 'catalyst' || 'exh_flap' || 'o2' || 'o2_down' || 'egt' => Medium.exhaust,
      'oil' || 'oil_pressure' || 'oil_level' || 'trans_level' || 'trans_pump' || 'trans_press' || 'press_sol' || 'shift_sol' || 'tcc' || 'trans' || 'brake_press' || 'brake_fluid' || 'abs_pump' || 'vvt' => Medium.oil,
      'ac_comp' || 'ac_press' || 'hvac' || 'alt_fuel' => Medium.gas,
      _ => Medium.air,
    };

/// The control unit that talks to a part.
String unitOf(String part, String code) => switch (part) {
      'tft' || 'trans_level' || 'tcc' || 'gear_ratio' || 'input_speed' || 'output_speed' || 'range_switch' || 'shift_sol' || 'press_sol' || 'trans_press' || 'dct' || 'trans_pump' || 'cvt' || 'trans' || 'transfer' || 'shift_lock' => 'tcu',
      'network' => 'gateway',
      _ when part.startsWith('hv_') || part == 'charge_port' || part == 'obc' || part == 'dcdc' || part == 'motor_pos' || part == 'motor_phase' || part == 'hybrid_gen' || part == 'drive_motor' => 'inverter',
      'occupant' || 'side_airbag' || 'clockspring' || 'pass_airbag' || 'pretensioner' || 'crash_sensor' => 'airbag_ecu',
      _ => switch (code.isEmpty ? '' : code[0]) { 'B' => 'bcm', 'C' => 'abs_ecu', 'U' => 'gateway', _ => 'ecu' },
    };
