import '../data/database.dart';
import '../data/models.dart';
import 'build.dart';
import 'names.dart';

/// Where a code points to in the 3D car.
class Place {
  const Place(this.pieces, this.layout, {this.exact = false, this.vague = false, this.where});

  /// the pieces in question, the most important one first
  final List<String> pieces;

  /// the engine that has them
  final Layout layout;

  /// The title names the very piece: a cylinder, a wheel, a side. Otherwise it is the usual place of the part.
  final bool exact;

  /// The title names no piece at all, so [pieces] is only the computer that stores the code.
  final bool vague;

  /// where to look for it, when the piece alone does not say it
  final String? where;

  /// The name of the piece, with its cylinder or side when the code names one.
  String get name {
    final id = pieces.first, same = pieces.where((p) => kindOf(p) == kindOf(id)).length;
    return same > 1 && kindOf(id) != id ? pieceNames[kindOf(id)]!.$1 : nameOf(id, twin: isTwin(layout));
  }

  /// Where to look for it, in a sentence.
  String get text => where ?? whereOf(pieces.first);
}

// In the table below a sign stands for one of a row of pieces, and the title of the code says which one:
// # the cylinder, & the bank, @ the wheel or the door, % the side, ? the letter of a solenoid, ^ intake or exhaust cam,
// ~ the oxygen sensor before or after the catalyst.
const _parts = <String, String>{
  // high voltage
  'hv_isolation': 'hv_cable motor_cable|كل كيبلات الجهد العالي البرتقالية. لا تلمسها.',
  'hv_interlock': 'hv_plug|يمر بفيشة الأمان وبكل الفيش البرتقالية.',
  'hv_contactor': 'hv_relay',
  'hv_cell': 'hv_battery',
  'hv_batt_temp': 'hv_temp hv_battery',
  'hv_batt_cool': 'hv_fan hv_battery',
  'hv_current': 'hv_relay|داخل بطارية الجهد العالي يم الكونتاكتورات.',
  'hv_batt': 'hv_battery',
  'charge_port': 'charge_port',
  'obc': 'charger',
  'dcdc': 'dcdc',
  'inverter': 'inverter',
  'motor_pos': 'motor motor_rotor|براس عمود محرك الدفع، داخل گير الهايبرد.',
  'motor_phase': 'motor_cable motor',
  'hybrid_gen': 'generator generator_rotor',
  'drive_motor': 'motor motor_rotor',
  'hybrid_sys': 'inverter motor hv_battery|موزّع: الإنفرتر قدام، ومحرك الدفع داخل الگير، والبطارية الكبيرة ورا.',
  'fuel_cell': 'block gas_tank|خلية الوقود مكان المحرك، وخزان الهيدروجين ورا.',
  // airbags
  'occupant': 'occupant',
  'side_airbag': 'airbag_side_%',
  'clockspring': 'airbag_driver clockspring|بنص المقود، وسلكها يمر بشريط المقود ورا الستيرن. لا تفتحها بنفسك.',
  'pass_airbag': 'airbag_pass',
  'pretensioner': 'belt_f%',
  'crash_sensor': 'crash_f%',
  'airbag_mod': 'airbag_ecu',
  // air into the engine
  'maf': 'maf',
  'boost_sensor': 'boost_sensor',
  'turbo_sens': 'turbo_speed turbo|على التيربو وعلى مجرى الهواء بعده.',
  'humidity': 'maf|داخل حساس تدفق الهواء، بعد الفلتر مباشرة.',
  'map': 'map',
  'baro': 'ecu|غالباً داخل كمبيوتر المحرك نفسه.',
  'cac_temp': 'cac_temp',
  'iat': 'iat',
  'app': 'app pedal_gas',
  'intake_flap': 'intake_flap intake',
  'diesel_flap': 'throttle throttle_plate|على مجرى الهواء قبل مجمّع السحب.',
  'tps': 'tps',
  'throttle': 'throttle throttle_motor throttle_plate',
  'idle': 'idle_valve',
  'wastegate': 'wastegate',
  'turbo': 'turbo',
  'pcv': 'pcv',
  'air_filter': 'air_filter air_box',
  'intake_leak': 'duct intake|كل المجرى من فلتر الهواء لحد راس المحرك.',
  // fuel
  'icp': 'rail_sensor_&',
  'rail_sensor': 'rail_sensor_&',
  'fuel_reg': 'regulator_&',
  'rail_press': 'rail_&',
  'injector': 'injector_#',
  'inj_pump': 'hp_pump',
  'fuel_level': 'fuel_level',
  'fuel_temp': 'fuel_pump|غالباً داخل الخزان وية الطرمبة، وبالديزل على البمب.',
  'water_fuel': 'fuel_filter|بأسفل فلتر الوقود.',
  'fuel_heater': 'fuel_filter|على فلتر الوقود، بسيارات الديزل.',
  'fuel_comp': 'flex_sensor',
  'alt_fuel': 'gas_tank gas_regulator|الخزان بالصندوق، والمنظّم والبخاخات بغرفة المحرك.',
  'fuel_pump': 'fuel_pump',
  'fuel_cut': 'hp_pump|على البمب، ويقطع الوقود من تطفي المحرك.',
  'fuel_door': 'fuel_door',
  'mixture': 'o2_&_1 injector_#|ماكو قطعة وحدة: الهواء والوقود يختلطون يم النوزلات، وحساس الأوكسجين الأمامي هو اللي يبلّغ عن الخلل.',
  // combustion
  'misfire': 'cylinder_# piston_# plug_#',
  'glow': 'glow_#',
  'rough_road': 'yaw|بأرضية السيارة أو على البدي.',
  'knock': 'knock_&',
  'crank_cam_corr': 'timing crankshaft cam_in_1',
  'ckp': 'ckp reluctor',
  'vvt': 'vvt_^_& phaser_^_&',
  'cmp': 'cmp_^_&',
  'cyl_deact': 'valve_in_# valve_ex_#|على صمامات السلندر داخل راس المحرك.',
  'coil': 'coil_#',
  'ignition': 'coil_# plug_#',
  'compression': 'cylinder_# piston_#',
  // cooling and oil
  'overheat': 'radiator ect',
  'thermostat': 'thermostat',
  'ect': 'ect',
  'grille': 'grille',
  'coolant_level': 'coolant_level coolant_tank',
  'coolant_pump': 'water_pump water_pulley',
  'coolant_valve': 'coolant_valve',
  'fan': 'fan_1 fan_2',
  'oil_pressure': 'oil_sensor',
  'oil_level': 'oil_level',
  'oil_temp': 'oil_level|على حوض الزيت أو يم فلتر الزيت.',
  'oil': 'oil_pan',
  // exhaust
  'o2_heater': 'o2_&_~',
  'nox_sensor': 'nox_1',
  'pm_sensor': 'pm_sensor',
  'dpf_sensor': 'dpf_sensor',
  'dpf': 'dpf',
  'scr_level': 'def_tank',
  'scr': 'scr def_injector',
  'egt': 'egt',
  'cat_heat': 'cat_&',
  'catalyst': 'cat_&',
  'egr_temp': 'egr_temp',
  'egr_cooler': 'egr_cooler',
  'egr': 'egr',
  'sec_air': 'smog_pump',
  'evap_pressure': 'evap_sensor',
  'evap_leak': 'fuel_cap canister evap_line|أول شي غطا البنزين، وبعده علبة الكربون والأنابيب بينها وبين المحرك.',
  'purge': 'purge',
  'evap': 'canister evap_vent',
  'exh_flap': 'exhaust_flap',
  'o2_down': 'o2_&_2',
  'o2': 'o2_&_~',
  // gearbox
  'tft': 'valve_body|داخل الگير وية السولينويدات.',
  'trans_level': 'trans_pan',
  'tcc': 'converter',
  'gear_ratio': 'gears_1 gears_2 gears_3',
  'input_speed': 'input_speed',
  'output_speed': 'output_speed',
  'range_switch': 'range_switch',
  'shift_sol': 'solenoid_?',
  'press_sol': 'solenoid_?',
  'trans_press': 'valve_body',
  'transfer': 'transfer transfer_motor',
  'dct': 'clutch gears_1',
  'shift_lock': 'shifter',
  'trans_pump': 'trans_pump',
  'cvt': 'gears_1 gears_2',
  'clutch_sw': 'clutch_switch pedal_clutch',
  'trans': 'gearbox',
  // brakes, steering, suspension
  'wheel_speed': 'wss_@ tone_@',
  'abs_pump': 'abs_pump',
  'abs_valve': 'abs_valves',
  'brake_press': 'brake_press booster',
  'brake_fluid': 'brake_tank brake_level',
  'park_brake': 'park_motor_rl park_motor_rr',
  'brake_sw': 'brake_switch pedal_brake',
  'brakes': 'caliper_@ disc_@',
  'steer_angle': 'steer_angle',
  'yaw': 'yaw',
  'eps': 'eps',
  'air_susp': 'strut_@ height_@|يم كل عجلة، بين العجلة والبدي.',
  'tpms': 'tpms_@',
  'stability': 'abs yaw|كمبيوتره وية وحدة الـABS بغرفة المحرك، وحساسه بين المقعدين.',
  'abs': 'abs',
  'vss': 'output_speed|غالباً على الگير، وبهواي سيارات السرعة تنحسب من حساسات العجلات.',
  'cruise': 'cruise',
  // electricity and computers
  'alternator': 'alternator',
  'starter': 'starter',
  'immobilizer': 'immobilizer',
  'vref': 'ecu harness|تطلع من كمبيوتر المحرك وتروح لكل الحساسات.',
  'main_relay': 'main_relay fuse_box',
  'batt12': 'battery battery_posts',
  'mil': 'mil',
  'ecu_out': 'ecu',
  'ecu_mem': 'ecu',
  'coding': 'ecu',
  'torque': 'ecu',
  'pto': 'gearbox|على الگير، بسيارات الشغل.',
  'mount': 'mount_%',
  // air conditioning
  'blower': 'blower',
  'ac_press': 'ac_sensor',
  'ac_comp': 'compressor ac_clutch',
  'evap_temp': 'evap_temp evaporator',
  'cabin_temp': 'cabin_sensor',
  'blend': 'blend blend_door',
  'hvac': 'hvac',
  // body
  'sliding': 'lock_@ door_@',
  'trunk': 'trunk_lock',
  'defog': 'defog',
  'window': 'window_motor_@',
  'door_lock': 'lock_@',
  'door': 'lock_@|المفتاح داخل قفل الباب نفسه.',
  'mirror': 'mirror_%',
  'seat_heat': 'seat_heat_f%',
  'seat': 'seat_f%',
  'rain': 'rain_sensor',
  'wiper': 'wiper',
  'headlamp': 'headlamp_%',
  'turn': 'turn_@',
  'tail': 'tail_%',
  'int_light': 'dome',
  'horn': 'horn',
  'sunroof': 'sunroof',
  'keyless': 'keyless',
  'alarm': 'siren',
  'cluster': 'cluster',
  'audio': 'radio',
  'display': 'screen',
  'driver_assist': 'radar camera',
  'adj_pedal': 'pedal_gas pedal_brake|تحت الدشبول، وموتورها يحرك الدواسات.',
  'column': 'column',
  'mileage': 'cluster',
  'ecu_temp': 'ecu',
};

/// The part of the database that a kind of piece belongs to: the table above, read the other way around.
final Map<String, String> partOfKind = () {
  final out = {
    // pieces that stand for several parts, or for a part under another name
    'o2_1': 'o2', 'o2_2': 'o2_down', 'ecu': 'ecu_out', 'maf': 'maf', 'cat': 'catalyst', 'valve_body': 'trans_press', 'yaw': 'yaw', 'gearbox': 'trans', 'hv_battery': 'hv_batt', //
    'motor': 'drive_motor', 'motor_rotor': 'drive_motor', 'coil': 'coil', 'plug': 'ignition', 'cylinder': 'misfire', 'piston': 'compression', 'rod': 'compression', 'injector': 'injector',
    'fuel_pump': 'fuel_pump', 'fuel_filter': 'water_fuel', 'fuel_tank': 'fuel_level', 'gas_tank': 'alt_fuel', 'gas_regulator': 'alt_fuel', 'throttle': 'throttle', 'canister': 'evap', 'evap_vent': 'evap',
    'evap_switch': 'evap_leak', 'intake': 'intake_leak', 'duct': 'intake_leak', 'air_box': 'air_filter', 'turbo_pipe': 'turbo', 'intercooler': 'cac_temp', 'solenoid': 'shift_sol', 'clutch': 'dct', 'gears': 'gear_ratio',
    'disc': 'brakes', 'caliper': 'brakes', 'strut': 'air_susp', 'spring': 'air_susp', 'rack': 'eps', 'torque_sensor': 'eps', 'steering_wheel': 'column', 'fuse_box': 'main_relay', 'bus': 'network', 'gateway': 'network',
    'bcm': 'network', 'tcu': 'trans', 'abs_ecu': 'abs', 'airbag_driver': 'clockspring', 'airbag_curtain': 'side_airbag', 'crash_s': 'crash_sensor', 'compressor': 'ac_comp', 'ac_valve': 'ac_comp', 'condenser': 'hvac',
    'evaporator': 'hvac', 'heater_core': 'hvac', 'blower_fan': 'blower', 'ambient': 'cabin_temp', 'mount': 'mount', 'exhaust_pipe': 'catalyst', 'radiator': 'overheat', 'hose_top': 'overheat', 'hose_bottom': 'overheat',
    'water_outlet': 'thermostat', 'timing': 'crank_cam_corr', 'crankshaft': 'crank_cam_corr', 'cam_in': 'crank_cam_corr', 'cam_ex': 'crank_cam_corr', 'valve_in': 'cyl_deact', 'valve_ex': 'cyl_deact',
    'oil_pan': 'oil', 'oil_pump': 'oil_pressure', 'oil_filter': 'oil', 'oil_control': 'oil_pressure', 'driveshaft': 'transfer', 'rear_diff': 'transfer', 'sonar': 'driver_assist', 'camera': 'driver_assist', 'rear_camera': 'driver_assist',
    'radar': 'driver_assist', 'speaker': 'audio', 'amplifier': 'audio', 'seat_ecu': 'seat', 'door': 'door', 'window': 'window', 'hood': 'trunk', 'trunk': 'trunk', 'battery_sensor': 'batt12', 'battery_cable': 'batt12',
  };
  for (final MapEntry(key: part, value: row) in _parts.entries) {
    for (final piece in row.split('|').first.split(' ')) {
      for (final cam in const ['in', 'ex']) {
        out.putIfAbsent(kindOf(piece.replaceAll('^', cam).replaceAll(RegExp('[#&~]'), '1').replaceAll('@', 'fl').replaceAll('%', 'l').replaceAll('?', 'a')), () => part);
      }
    }
  }
  return out;
}();

/// Words of a title that name another piece than the usual one of its part.
final _special = <(Set<String>, RegExp, String)>[
  ({'g_motor', 'vref'}, RegExp('التحكم بالموتور [AB]'), 'abs_pump|المواصفة ما تسمّي الموتور. هذي الكودات وية كودات الفرامل، فأقرب مكان هو وحدة الـABS.'),
  ({'throttle'}, RegExp('حساس'), 'tps'),
  ({'throttle'}, RegExp('موتور|محرك الثروتل'), 'throttle_motor throttle_plate'),
  ({'turbo_sens'}, RegExp('حرارة'), 'turbo_pipe turbo'),
  ({'turbo_sens', 'turbo', 'wastegate'}, RegExp('موضع|ويستگيت|Wastegate'), 'wastegate'),
  ({'turbo'}, RegExp('الانتركولر'), 'intercooler'),
  ({'driver_assist'}, RegExp('اصطفاف|باركن|تراسونيك|جانبي'), 'sonar'),
  ({'driver_assist'}, RegExp('كاميرا|صورة|المسار'), 'camera'),
  ({'driver_assist'}, RegExp('رادار|مسافة|ليزر'), 'radar'),
  ({'evap', 'evap_leak'}, RegExp('مضخة|LDP|DM-TL|كشف'), 'evap_switch canister'),
  ({'evap', 'evap_leak'}, RegExp('تنفيس|تهوية|Vent'), 'evap_vent canister'),
  ({'brake_press'}, RegExp('بوستر|فاكيوم|سيرفو'), 'booster'),
  ({'cabin_temp'}, RegExp('الجو|الخارج|المحيط|خارج'), 'ambient'),
  ({'audio'}, RegExp('سماع'), 'speaker_@'),
  ({'audio'}, RegExp('مضخّم|مضخم'), 'amplifier'),
  ({'trunk'}, RegExp('البنيد|بونيت|البونيت|غطاء المحرك'), 'hood'),
  ({'fan'}, RegExp('المروحة 1'), 'fan_1'),
  ({'fan'}, RegExp('المروحة 2'), 'fan_2'),
  ({'wheel_speed'}, RegExp('ترس'), 'tone_@ wss_@'),
  ({'air_susp'}, RegExp('كمبروسر|كمبريسر|مضخة'), 'air_pump_level'),
  ({'air_susp'}, RegExp('ارتفاع|مستوى'), 'height_@'),
  ({'air_susp'}, RegExp('هواء|هوائي'), 'air_spring_@'),
  ({'crash_sensor'}, RegExp('جانب'), 'crash_s%'),
  ({'side_airbag'}, RegExp('ستارة|ستائر'), 'airbag_curtain_%'),
  ({'side_airbag'}, RegExp('حساس'), 'crash_s%'),
  ({'side_airbag'}, RegExp('حزام'), 'belt_f%'),
  ({'ac_comp'}, RegExp('كلتش'), 'ac_clutch compressor'),
  ({'ac_comp'}, RegExp('صمام|سولينويد'), 'ac_valve compressor'),
  ({'nox_sensor'}, RegExp('حساس 2|بنك 1، حساس 2'), 'nox_2'),
  ({'egt'}, RegExp('حساس [2-8]'), 'egt_2'),
  ({'hvac'}, RegExp('كوندنسر'), 'condenser'),
  ({'hvac'}, RegExp('السخّان|سخّان|الهيتر'), 'heater_core heater_hose'),
  ({'park_brake'}, RegExp('مفتاح'), 'park_lever'),
  ({'seat'}, RegExp('ذاكرة|وحدة'), 'seat_ecu'),
  ({'transfer'}, RegExp('الدفرنس الخلفي|دفرنس خلفي'), 'rear_diff'),
  ({'coolant_pump', 'coolant_valve', 'ect'}, RegExp('هايبرد|الجهد العالي|إلكترونيات|البطارية'), 'inverter'),
  ({'injector'}, RegExp('اليوريا'), 'def_injector'),
  ({'injector'}, RegExp('البارد'), 'injector_#'),
  ({'fuel_level'}, RegExp('الغاز'), 'gas_tank'),
  ({'clutch_sw'}, RegExp('مشغّل|حرارة الكلتش'), 'clutch'),
];

/// Control units and systems by the words of a title: for the network, and for codes with no part of their own.
final _words = <(RegExp, String)>[
  // high voltage first: its names contain the words of ordinary parts
  (RegExp('الشاحن|الشحن اللاسلكي لبطارية|منفذ الشحن'), 'charger'),
  (RegExp('DC/DC|AC/DC|محوّل AC'), 'dcdc'),
  (RegExp('DC/AC|إنفرتر|الإنفرتر|إلكترونيات (الهايبرد|الجهد)'), 'inverter'),
  (RegExp('بطارية الجهد العالي|طاقة البطارية|BMS|عزل البطارية'), 'hv_battery'),
  (RegExp('محرك الدفع|محرك الجر|كلتش محرك'), 'motor'),
  (RegExp('الهايبرد|HCU|خلية الوقود'), 'inverter motor'),
  // airbags and seats
  (RegExp('حساس نظام الوسائد'), 'crash_f%'),
  (RegExp('شدّاد|حزام'), 'belt_f%'),
  (RegExp('الراكب \\(OCS|تصنيف الراكب|وجود الراكب'), 'occupant'),
  (RegExp('الوسائد|SRS|SDM|إيرباگ|إيرباك|التصادم|أنظمة الأمان'), 'airbag_ecu'),
  (RegExp('مفتاح التحكم بالمقعد|مفاتيح المقعد|المقعد|المقاعد|ذاكرة إعدادات|الذاكرة الشخصية'), 'seat_ecu seat_f%'),
  // steering before the gearbox, brakes before the engine
  (RegExp('زاوية المقود'), 'steer_angle'),
  (RegExp('المقود المعزّز|الباور|جهد المقود|VAPS|المقود المتغيّر'), 'eps'),
  (RegExp('عمود المقود|تدفئة المقود|المقود'), 'column steering_wheel'),
  (RegExp('فرامل اليد|البريك اليدوي'), 'park_motor_rl park_motor_rr'),
  (RegExp('سيرفو|البوستر|الفرامل المدمجة'), 'booster'),
  (RegExp('الدوران \\(Yaw|معدل الدوران|التسارع الجانبي|التسارع متعدد|حساس التسارع|حركة السيارة|الميلان'), 'yaw'),
  (RegExp('ABS|الفرامل|EBTCM|الثبات|ESP|الانزلاق|TCS|الشاصي|ريليه الصمامات'), 'abs_ecu abs'),
  (RegExp('الإطارات|TPMS'), 'tpms_@'),
  (RegExp('العجلات|العجلة'), 'wss_@'),
  (RegExp('التعليق|الاهتزاز|ارتفاع السيارة|ELC'), 'strut_@'),
  // cameras and distance
  (RegExp('كاميرا \\(خلفي|الكاميرا \\(خلفي|الرجوع'), 'rear_camera'),
  (RegExp('الكاميرا|كاميرا|معالجة الصورة|الرؤية الليلية|مراقبة السائق'), 'camera'),
  (RegExp('الاصطفاف|كشف العوائق|كشف الأجسام|الرادار \\(خلفي'), 'sonar'),
  (RegExp('الرادار|المسافة|القيادة الآلية|V2X|حاجز الهواء'), 'radar'),
  // gearbox and drive
  (RegExp('علبة التوزيع|الدفع الرباعي|Encoder Motor|على الطرق الوعرة'), 'transfer transfer_motor'),
  (RegExp('الدفرنس \\(خلفي|الدفرنس'), 'rear_diff'),
  (RegExp('مضخة زيت ناقل'), 'trans_pump'),
  (RegExp('نصف المحور|عمود الدفع|عمود الدوران'), 'driveshaft'),
  (RegExp('الوقوف|وضعية ناقل|وضع القيادة|مفتاح P|\\(P\\)|اختيار الأداء'), 'range_switch shifter'),
  (RegExp('عمود الدخول'), 'input_speed'),
  (RegExp('الگير|ناقل الحركة|TCM|التعشيق|التروس|الضغط الثانوي|كلتش فصل'), 'tcu gearbox'),
  // body
  (RegExp('موتور زجاج|الزجاج الكهربائي|عن الزجاج|منع الانحشار'), 'window_motor_@'),
  (RegExp('أقفال|قفل الباب'), 'lock_@'),
  (RegExp('الباب|الأبواب|عتبات'), 'door_ecu_@ lock_@'),
  (RegExp('المرآة|المرايا'), 'mirror_%'),
  (RegExp('المطر'), 'rain_sensor'),
  (RegExp('المسّاحات|المساحات'), 'wiper'),
  (RegExp('الزجاج الأمامي|إزالة الضباب'), 'windshield'),
  (RegExp('الإضاءة الداخلية|المصابيح الداخلية'), 'dome'),
  (RegExp('خلفي\\)?.*الإضاءة|الإضاءة \\(خلفي'), 'tail_%'),
  (RegExp('المصابيح|الإضاءة'), 'headlamp_%'),
  (RegExp('السقف'), 'sunroof'),
  (RegExp('الصندوق'), 'trunk_lock'),
  (RegExp('الريموت|المفتاح \\(|دخل المفتاح|الملحقات عن بُعد|التشغيل عن بُعد|التحكم عن بعد'), 'keyless'),
  (RegExp('الإيموبلايزر|مانع التشغيل|حماية السيارة|SKIM|قفل عمود|توثيق|شهادة'), 'immobilizer'),
  (RegExp('مضخّم الصوت'), 'amplifier'),
  (RegExp('التنبيه الصوتي|التنبيهات الصوتية|تنبيه المشاة|صوت المحرك'), 'horn'),
  (RegExp('الراديو|الصوت|الأقراص|الترفيه|الترفيهي|البث|الشريط|الكاسيت|الأنتينا|الهوائي \\(|التلفزيون|معالجة الإشارة'), 'radio'),
  (RegExp('الطبلون|العدّادات|العدادات|IPC|EIC|لمبات التنبيه|عدّاد|التاكوغراف|لمبة فحص|سرعة السيارة'), 'cluster'),
  (RegExp('شاشة|الشاشة|الملاحة|GPS|الهاتف|Telematics|الاتصالات|البوصلة|الموقع|المرور|الموبايل|الكمبيوتر الشخصي|الشاشات|HUD'), 'screen'),
  (RegExp('MAF'), 'maf'),
  // air conditioning
  (RegExp('كمبريسر المكي|كمبروسر المكي|كمبريسر|كمبروسر'), 'compressor ac_clutch'),
  (RegExp('غاز المكي'), 'ac_sensor ac_lines'),
  (RegExp('توزيع الهواء|سحب الهواء|قطع هواء|مشغّل الحرارة|الهواء ذاكرة'), 'blend'),
  (RegExp('المكي|التكييف|تدفق الهواء|حرارة السيارة'), 'hvac'),
  (RegExp('السخّان الإضافي|سخّان سائل'), 'heater_core'),
  (RegExp('الصدمة'), 'crash_f%'),
  (RegExp('الوسادة|بيانات الحوادث'), 'airbag_ecu'),
  (RegExp('دوبلر|دائرة الحساس \\((خلف|أمام)'), 'sonar'),
  (RegExp('مسند الرأس'), 'seat_f%'),
  (RegExp('الطوارئ|TrafficMaster|VICS\\) \\(غير|وحدة VICS'), 'screen'),
  (RegExp('المحور الخلفي'), 'rear_diff'),
  (RegExp('خط الدفع|الدفع الثنائي'), 'transfer transfer_motor'),
  (RegExp('الحياد|الوضع العادي'), 'range_switch shifter'),
  // engine: the special parts before the engine as a whole
  (RegExp('مصاريع|الراديتر من العبث|هواء الراديتر|الأجزاء الهوائية'), 'grille'),
  (RegExp('NOx|النيتروجين|NH3|الأمونيا'), 'nox_1 nox_2'),
  (RegExp('EGT|حرارة غازات العادم'), 'egt'),
  (RegExp('PM\\)|جزيئات العادم'), 'pm_sensor'),
  (RegExp('DPF|فلتر الجزيئات'), 'dpf_sensor'),
  (RegExp('اليوريا'), 'def_tank def_injector'),
  (RegExp('EGR|تدوير العادم'), 'egr'),
  (RegExp('الكتلايزر|الأوزون'), 'cat_&'),
  (RegExp('العادم'), 'exhaust_flap exhaust_mid'),
  (RegExp('شمعات'), 'glow_#'),
  (RegExp('البخاخات|IDM|للبخاخات|الحقن'), 'injector_#'),
  (RegExp('الأيوني'), 'plug_#'),
  (RegExp('بوابة التصريف'), 'wastegate'),
  (RegExp('الانتركولر'), 'intercooler'),
  (RegExp('التيربو'), 'turbo'),
  (RegExp('الثروتل|TAC|EML'), 'throttle'),
  (RegExp('دواسة'), 'app pedal_gas'),
  (RegExp('الكامات|أذرع الصمامات|VVL'), 'vvt_in_1 cam_in_1'),
  (RegExp('IAT|هواء السحب|الرطوبة'), 'iat'),
  (RegExp('MAP|ضغط المجمّع|ممرات مجمّع|الفاكيوم|الضغط المنخفض لهواء|سحب الديزل|التحكم بالسحب'), 'map intake'),
  (RegExp('الضغط الجوي'), 'ecu'),
  (RegExp('مضخة الوقود'), 'fuel_pump'),
  (RegExp('العوّامة|مستوى الوقود|استهلاك الوقود'), 'fuel_level'),
  (RegExp('أبخرة|نظام الأبخرة|فاكيوم'), 'canister evap_switch'),
  (RegExp('مسطرة الوقود|ضغط الوقود'), 'rail_sensor_1'),
  (RegExp('سخّان الوقود|حرارة الوقود'), 'fuel_filter'),
  (RegExp('الوقود البديل|إضافة الوقود|نظام الوقود|دورة الوقود|تبخير الوقود'), 'fuel_tank fuel_line'),
  (RegExp('مضخة سائل|بالمضخة لسائل|مضخة تبريد'), 'water_pump'),
  (RegExp('حرارة سائل تبريد|سائل التبريد|سائل تبريد|حرارة المحرك|الراديتر|ECT'), 'ect'),
  (RegExp('المروحة|بالمروحة'), 'fan_1 fan_2'),
  (RegExp('مستوى زيت|حرارة زيت|ضغط زيت|زيت المحرك'), 'oil_sensor'),
  (RegExp('علبة الكرنك'), 'pcv'),
  (RegExp('الدينمو|الشحن'), 'alternator'),
  (RegExp('السلف|السويچ'), 'starter'),
  (RegExp('مراقبة البطارية|الطاقة الكهربائية|البطارية'), 'battery battery_sensor'),
  (RegExp('PTO'), 'gearbox'),
  (RegExp('مثبّت السرعة|التحكم بسرعة'), 'cruise'),
  (RegExp('عزم المحرك|سرعة دوران'), 'ckp ecu'),
  (RegExp('ريليه'), 'fuse_box main_relay'),
  (RegExp('مبرّد الوقود'), 'fuel_line'),
  (RegExp('مجمّع السحب'), 'intake_flap intake'),
  (RegExp('الوقود'), 'injector_#'),
  (RegExp('حساس [12]\\)'), 'o2_&_~'),
  (RegExp('بالكلتش'), 'clutch_switch'),
  (RegExp('Gateway|بوابة الشبكة'), 'gateway bus'),
  (RegExp('BCM|بالهيكل|البدي|الإلكترونية المركزية|أزرار التحكم'), 'bcm bus'),
  (RegExp('كمبيوتر المحرك|ECM|PCM|المحرك|الانبعاثات'), 'ecu bus'),
  (RegExp('شبكة|الشبكة'), 'bus gateway bcm ecu'),
];

final _cylinder = RegExp(r'سلندر\D{0,2}(\d{1,2})'), _coil = RegExp(r'كويل الإشعال (?:رقم )?([A-L])(?![A-Za-z])'), _bank = RegExp('بنك ([12])');
final _sensor = RegExp(r'حساس(?: رقم)? (\d)'), _letter = RegExp(r' ([A-T])\d?(?![A-Za-z])'), _coilNumber = RegExp(r'(?:الإشعال|كويل|\(الإگنيتر\)) (\d{1,2})(?!\d)');
final _left = RegExp('يسار|يسرى|أيسر|الأيسر|السائق'), _right = RegExp('يمين|يمنى|أيمن|الأيمن|الراكب');
final _front = RegExp('أمام|الأمامي|السائق|الراكب|الصف الأول'), _rear = RegExp('خلف|الخلفي|الصف الث');

/// Only the hybrid car has these.
bool _isHybrid(String id) => id.startsWith('hv_') || const {'generator', 'generator_rotor', 'motor', 'motor_rotor', 'motor_cable', 'inverter', 'dcdc', 'charger', 'charge_port'}.contains(id);

int cylindersOf(Layout l) => switch (l) { Layout.v6 => 6, Layout.v8 => 8, Layout.v12 => 12, _ => 4 };
bool isTwin(Layout l) => l == Layout.v6 || l == Layout.v8 || l == Layout.v12;

/// The place of a code: the usual one of its part, and the exact cylinder, wheel or side when the title says it.
Place placeOf(CodeDatabase db, CodeEntry e) => placeIn(db.parts[e.comp].id, e.ar, e.code);

Place placeIn(String part, String title, String code) {
  final row = _parts[part];
  var found = row;
  for (final (parts, words, pieces) in _special) {
    if (parts.contains(part) && words.hasMatch(title)) {
      found = pieces;
      break;
    }
  }
  if (found == null) {
    for (final (words, pieces) in _words) {
      if (words.hasMatch(title)) {
        found = pieces;
        break;
      }
    }
  }
  final sure = found != null;
  found ??= switch (code.isEmpty ? '' : code[0]) { 'B' => 'bcm', 'C' => 'abs_ecu', 'U' => 'bus gateway bcm ecu', _ => 'ecu' };
  final note = found.indexOf('|'), where = !sure ? 'الكود ما يسمّي قطعة معينة، فالمجسم يأشر على الكمبيوتر اللي خزّنه.' : (note < 0 ? null : found.substring(note + 1));
  final wants = (note < 0 ? found : found.substring(0, note)).split(' ');
  bool uses(String sign) => wants.any((w) => w.contains(sign));

  // the numbers in the title
  int? read(RegExp r) => switch (r.firstMatch(title)) { final m? => int.parse(m.group(1)!), _ => null };
  var cylinder = uses('#') ? read(_cylinder) : null;
  if (cylinder == null && uses('#') && (part == 'coil' || part == 'ignition')) {
    final m = _coil.firstMatch(title);
    cylinder = m == null ? read(_coilNumber) : m.group(1)!.codeUnitAt(0) - 64;
  }
  if (cylinder != null && (cylinder < 1 || cylinder > 12)) cylinder = null;
  final sensor = read(_sensor);
  var bank = uses('&') || uses('#') ? read(_bank) : null;
  if (part == 'knock' && bank == null && sensor == 2) bank = 2;

  final hybrid = wants.any(_isHybrid);
  final layout = hybrid
      ? Layout.hybrid
      : cylinder != null && cylinder > 8
          ? Layout.v12
          : cylinder != null && cylinder > 6
              ? Layout.v8
              : cylinder != null && cylinder > 4 || bank == 2
                  ? Layout.v6
                  : Layout.inline;
  final twin = isTwin(layout);

  // the sides
  var left = _left.hasMatch(title), right = _right.hasMatch(title), front = _front.hasMatch(title), rear = _rear.hasMatch(title);
  if (rear && !title.contains('أمام')) front = false; // the seat behind the driver
  if (left == right) left = right = true;
  if (front == rear) front = rear = true;
  final sides = [if (left) 'l', if (right) 'r'];
  final corners = [for (final f in [if (front) 'f', if (rear) 'r']) for (final s in sides) '$f$s'];
  final banks = bank != null ? [bank] : (cylinder != null && twin ? [2 - cylinder % 2] : [1, if (twin) 2]);
  final cylinders = cylinder != null
      ? [cylinder]
      : [for (var i = 1; i <= cylindersOf(layout); i++) if (!twin || bank == null || (i.isOdd ? 1 : 2) == bank) i];
  final letter = _letter.firstMatch(title)?.group(1);
  final cam = title.contains('العادم') || RegExp('كامات B| B').hasMatch(title) ? 'ex' : 'in';
  final probe = (sensor ?? 1) >= 2 ? 2 : 1;

  final out = <String>{};
  for (final want in wants) {
    var all = [want];
    void fill(String sign, Iterable<Object> by) {
      if (want.contains(sign)) all = [for (final a in all) for (final b in by) a.replaceAll(sign, '$b')];
    }

    fill('#', cylinders);
    fill('&', banks);
    fill('@', corners);
    fill('%', sides);
    fill('^', [cam]);
    fill('~', [probe]);
    fill('?', letter == null ? const ['a', 'b', 'c', 'd', 'e', 'f'] : ['abcdef'[(letter.codeUnitAt(0) - 65) % 6]]);
    out.addAll(all);
  }
  final exact = sure && (uses('#') ? cylinder != null : uses('@') || uses('%') ? sides.length == 1 && (corners.length == 1 || !uses('@')) : uses('&') ? bank != null : !uses('?') && row != null);
  return Place(out.toList(), layout, exact: exact, vague: !sure, where: where);
}
