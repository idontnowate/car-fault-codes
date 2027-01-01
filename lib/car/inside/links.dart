import '../fails.dart';
import '../places.dart';
import 'rest.dart';

/// The parts that open for each component of the database: first the one it is about, then others that belong to the same trouble.
const _partsOf = <String, String>{
  // high voltage
  'hv_isolation': 'hv_plug hv_battery motor',
  'hv_interlock': 'hv_plug hv_battery',
  'hv_contactor': 'contactor hv_battery',
  'hv_cell': 'hv_battery',
  'hv_batt_temp': 'hv_battery',
  'hv_batt_cool': 'hv_battery',
  'hv_current': 'contactor hv_battery',
  'hv_batt': 'hv_battery contactor',
  'charge_port': 'charge_port charger',
  'obc': 'charger charge_port',
  'dcdc': 'charger battery',
  'inverter': 'inverter motor',
  'motor_pos': 'motor inverter',
  'motor_phase': 'motor inverter',
  'hybrid_gen': 'motor inverter',
  'drive_motor': 'motor inverter',
  'hybrid_sys': 'inverter hv_battery motor',
  'fuel_cell': 'fuel_cell',
  // airbags
  'occupant': 'occupant belt',
  'side_airbag': 'airbag airbag_ecu crash',
  'clockspring': 'clockspring airbag airbag_ecu',
  'pass_airbag': 'airbag occupant airbag_ecu',
  'pretensioner': 'belt airbag_ecu',
  'crash_sensor': 'crash airbag_ecu',
  'airbag_mod': 'airbag_ecu airbag clockspring',
  // air into the engine
  'maf': 'maf air_filter',
  'boost_sensor': 'boost turbo intercooler',
  'turbo_sens': 'wastegate turbo',
  'humidity': 'maf',
  'map': 'map',
  'baro': 'baro ecu',
  'cac_temp': 'iat intercooler',
  'iat': 'iat maf',
  'app': 'pedal throttle',
  'intake_flap': 'intake_flaps vacuum',
  'diesel_flap': 'throttle egr',
  'tps': 'throttle pedal',
  'throttle': 'throttle pedal',
  'idle': 'idle_valve throttle',
  'wastegate': 'wastegate turbo vacuum',
  'turbo': 'turbo wastegate intercooler',
  'pcv': 'pcv',
  'air_filter': 'air_filter maf',
  'intake_leak': 'air_filter pcv',
  // fuel
  'icp': 'rail_press injector',
  'rail_sensor': 'rail_press rail',
  'fuel_reg': 'regulator hp_pump',
  'rail_press': 'rail hp_pump fuel_pump regulator',
  'injector': 'injector rail',
  'inj_pump': 'hp_pump regulator',
  'fuel_level': 'fuel_level fuel_pump',
  'fuel_temp': 'fuel_temp',
  'water_fuel': 'fuel_filter',
  'fuel_heater': 'fuel_filter',
  'fuel_comp': 'flex',
  'alt_fuel': 'gas',
  'fuel_pump': 'fuel_pump fuel_filter relay',
  'fuel_cut': 'fuel_cut hp_pump',
  'fuel_door': 'gearmotor lock',
  'mixture': 'o2 maf injector',
  // combustion
  'misfire': 'spark coil injector cylinder',
  'glow': 'glow relay',
  'rough_road': 'yaw wss',
  'knock': 'knock cylinder',
  'crank_cam_corr': 'timing cmp ckp phaser',
  'ckp': 'ckp timing',
  'vvt': 'ocv phaser',
  'cmp': 'cmp timing',
  'cyl_deact': 'lifter',
  'coil': 'coil spark',
  'ignition': 'coil spark',
  'compression': 'cylinder',
  // cooling and oil
  'overheat': 'radiator thermostat fan water_pump',
  'thermostat': 'thermostat ect',
  'ect': 'ect thermostat',
  'grille': 'grille',
  'coolant_level': 'level radiator',
  'coolant_pump': 'water_pump belt_drive',
  'coolant_valve': 'water_valve',
  'fan': 'fan relay',
  'oil_pressure': 'oil_press oil_pump oil_filter',
  'oil_level': 'oil_level',
  'oil_temp': 'oil_temp',
  'oil': 'oil_level oil_pump',
  // exhaust
  'o2_heater': 'o2',
  'nox_sensor': 'nox scr',
  'pm_sensor': 'pm dpf',
  'dpf_sensor': 'dp dpf',
  'dpf': 'dpf dp',
  'scr_level': 'def_tank scr',
  'scr': 'scr def_tank nox',
  'egt': 'egt',
  'cat_heat': 'cat',
  'catalyst': 'cat o2 manifold',
  'egr_temp': 'egt egr',
  'egr_cooler': 'egr_cooler egr',
  'egr': 'egr egr_cooler',
  'sec_air': 'sec_air',
  'evap_pressure': 'dp canister',
  'evap_leak': 'canister purge',
  'purge': 'purge canister',
  'evap': 'canister purge',
  'exh_flap': 'exh_flap',
  'o2_down': 'o2 cat',
  'o2': 'o2',
  // gearbox
  'tft': 'oil_temp valve_body',
  'trans_level': 'valve_body',
  'tcc': 'converter valve_body',
  'gear_ratio': 'gears valve_body',
  'input_speed': 'speed gears',
  'output_speed': 'speed gears',
  'range_switch': 'range_switch',
  'shift_sol': 'shift_sol valve_body',
  'press_sol': 'press_sol valve_body',
  'trans_press': 'press valve_body',
  'transfer': 'transfer',
  'dct': 'dct gears',
  'shift_lock': 'shift_lock switch',
  'trans_pump': 'trans_pump valve_body',
  'cvt': 'cvt valve_body',
  'clutch_sw': 'switch',
  'trans': 'gears valve_body converter',
  // brakes, steering, wheels
  'wheel_speed': 'wss cv_joint abs',
  'abs_pump': 'abs relay',
  'abs_valve': 'abs',
  'brake_press': 'booster brake_press',
  'brake_fluid': 'brake_level caliper',
  'park_brake': 'caliper',
  'brake_sw': 'switch',
  'brakes': 'caliper booster abs',
  'steer_angle': 'clockspring eps',
  'yaw': 'yaw',
  'eps': 'eps',
  'air_susp': 'air_susp',
  'tpms': 'tpms wheel',
  'stability': 'abs yaw wss',
  'abs': 'abs wss',
  'vss': 'speed wss',
  'cruise': 'switch throttle',
  // electricity
  'alternator': 'alternator battery belt_drive',
  'starter': 'starter battery relay',
  'immobilizer': 'key ecu',
  'vref': 'harness ecu',
  'main_relay': 'relay harness',
  'batt12': 'battery alternator harness',
  'mil': 'cluster',
  'ecu_out': 'ecu relay',
  'ecu_mem': 'ecu',
  'coding': 'ecu',
  'torque': 'ecu throttle',
  'ecu_temp': 'ecu',
  'network': 'network ecu',
  // heating and cooling the cabin
  'blower': 'blower',
  'ac_press': 'gas_press compressor condenser',
  'ac_comp': 'compressor gas_press relay',
  'evap_temp': 'iat hvac',
  'cabin_temp': 'iat hvac',
  'blend': 'blend hvac',
  'hvac': 'hvac blend blower',
  // body
  'sliding': 'gearmotor lock',
  'trunk': 'lock gearmotor',
  'defog': 'defog relay',
  'window': 'window',
  'door_lock': 'lock',
  'door': 'lock',
  'mirror': 'mirror',
  'seat_heat': 'seat_heat',
  'seat': 'seat',
  'rain': 'rain wiper',
  'wiper': 'wiper relay',
  'headlamp': 'headlamp relay',
  'turn': 'tail headlamp',
  'tail': 'tail',
  'int_light': 'tail',
  'horn': 'horn relay',
  'sunroof': 'gearmotor',
  'keyless': 'key lock',
  'alarm': 'horn key',
  'cluster': 'cluster',
  'audio': 'speaker',
  'display': 'cluster',
  'driver_assist': 'camera sonar',
  'adj_pedal': 'gearmotor',
  'column': 'gearmotor eps',
  'mileage': 'cluster',
  'pto': 'transfer',
  'mount': 'mount',
  // whatever the title does not name
  'g_temp': 'temp',
  'g_press': 'press',
  'g_pos': 'gearmotor',
  'g_sol': 'valve',
  'g_relay': 'relay',
  'g_motor': 'gearmotor',
  'g_switch': 'switch',
  'g_heater': 'glow',
  'g_speed': 'speed',
  'g_sensor': 'harness ecu',
  'g_module': 'ecu harness',
  'g_vac': 'vacuum',
  'other': 'ecu harness',
};

/// What works by electricity in parts that are opened without it.
const _byWire = {'turbo': 'wastegate turbo', 'tcc': 'press_sol converter', 'trans': 'valve_body gears', 'gear_ratio': 'valve_body gears'};

/// Where it depends on what is wrong.
const _byFail = <(String, Fail), String>{
  ('mixture', Fail.lean): 'maf injector air_filter fuel_pump',
  ('mixture', Fail.rich): 'injector purge maf o2',
  ('mixture', Fail.weak): 'injector cylinder o2',
  ('mixture', Fail.over): 'injector maf',
  ('mixture', Fail.under): 'injector maf',
  ('vvt', Fail.timing): 'ocv phaser timing',
  ('vvt', Fail.mech): 'phaser ocv',
  ('vvt', Fail.under): 'oil_pump ocv',
  ('oil_pressure', Fail.under): 'oil_pump oil_press oil_filter',
  ('oil_pressure', Fail.over): 'oil_pump oil_press',
  ('oil', Fail.heat): 'radiator oil_pump oil_temp',
  ('oil_temp', Fail.heat): 'radiator oil_pump oil_temp',
  ('tft', Fail.heat): 'converter radiator valve_body',
  ('rail_press', Fail.under): 'hp_pump fuel_filter fuel_pump rail',
  ('rail_press', Fail.over): 'regulator rail hp_pump',
  ('trans_press', Fail.under): 'valve_body trans_pump press',
  ('trans_press', Fail.over): 'press_sol valve_body press',
  ('batt12', Fail.over): 'alternator battery',
};

/// Where the title of a code says more than its component.
final _byTitle = <(Set<String>, RegExp, String)>[
  ({'mixture', 'vvt'}, RegExp('EGR'), 'egr'),
  ({'mixture'}, RegExp('بعد الكتلايزر'), 'o2 cat injector'),
  ({'nox_sensor'}, RegExp('محفّز'), 'scr nox def_tank'),
  ({'mixture'}, RegExp('اليوريا'), 'scr def_tank'),
  ({'mixture'}, RegExp('الهواء الثانوي'), 'sec_air'),
  ({'mixture', 'fuel_cut'}, RegExp('حساس الأوكسجين'), 'o2'),
  ({'mixture'}, RegExp('دورة الوقود'), 'rail_press'),
  ({'mixture'}, RegExp('ريليه'), 'relay fuel_pump'),
  ({'vvt'}, RegExp('VVL|رفعة|أذرع'), 'lifter ocv'),
  ({'vvt'}, RegExp('حساس'), 'cmp phaser'),
  ({'hybrid_sys'}, RegExp('فاصل صيانة'), 'hv_battery hv_plug'),
  ({'hybrid_sys'}, RegExp('حساس حرارة'), 'temp inverter'),
  ({'compression'}, RegExp('حساس ضغط'), 'press cylinder'),
  ({'turbo_sens'}, RegExp('سرعة'), 'speed turbo'),
  ({'turbo'}, RegExp('مروحة الانتركولر'), 'fan intercooler'),
  ({'turbo'}, RegExp('تحويلة الانتركولر'), 'throttle intercooler'),
  ({'turbo'}, RegExp('كفاءة الانتركولر'), 'intercooler turbo'),
  ({'coolant_pump'}, RegExp('الانتركولر'), 'water_pump intercooler'),
  ({'hybrid_gen'}, RegExp('شدّاد قايش'), 'belt_drive motor'),
  ({'hvac'}, RegExp('كوندنسر'), 'condenser fan hvac'),
  ({'cruise'}, RegExp('رادار|حساس المسافة|حساس وضعية مسافة'), 'radar switch'),
  ({'network'}, RegExp('رادار|حساس المسافة|حساس وضعية المسافة'), 'network radar'),
  ({'turbo'}, RegExp('Bypass'), 'wastegate turbo'),
  ({'tcc'}, RegExp('سولينويد|صمام'), 'press_sol converter'),
  ({'driver_assist'}, RegExp('ماء المسّاحات'), 'wiper camera'),
  ({'driver_assist'}, RegExp('نافخ'), 'blower camera'),
  ({'driver_assist', 'g_sensor'}, RegExp(r'باركنگ|المسافة|رجوع|الحساس \((خلف|أمام)'), 'sonar camera'),
  ({'brake_press'}, RegExp('حساس ضغط|الهيدروليكي|مفتاح ضغط'), 'brake_press booster'),
  ({'brake_fluid'}, RegExp('بطانات|تآكل'), 'caliper'),
  ({'brakes', 'trans'}, RegExp('قفل ذراع'), 'shift_lock switch'),
  ({'brakes'}, RegExp('تسرّب'), 'brake_level caliper booster'),
  ({'abs', 'stability', 'brakes', 'brake_fluid', 'other', 'oil', 'air_susp', 'tpms', 'cruise', 'eps', 'transfer', 'battery'}, RegExp('لمبة'), 'cluster'),
  ({'abs', 'stability', 'g_sol', 'int_light', 'other'}, RegExp('ريليه'), 'relay'),
  ({'stability', 'trans', 'eps', 'air_susp', 'transfer', 'cvt'}, RegExp('مفتاح|زر'), 'switch'),
  ({'int_light'}, RegExp('العدّادات|الشاشة'), 'cluster'),
  ({'trans'}, RegExp('مبرمج|كمبيوتر|معالج|وحدة'), 'valve_body ecu'),
  ({'trans', 'g_speed'}, RegExp('دوران المحرك'), 'ckp'),
  ({'g_speed'}, RegExp('العجلة'), 'wss'),
  ({'ckp', 'vss', 'g_speed'}, RegExp('المروحة'), 'fan'),
  ({'oil'}, RegExp('البستم|المكبس|صمام'), 'valve oil_pump cylinder'),
  ({'g_pos'}, RegExp('دواسة'), 'pedal'),
  ({'g_pos'}, RegExp('علبة التوزيع'), 'transfer'),
  ({'g_pos'}, RegExp('السحب'), 'intake_flaps'),
  ({'g_sensor', 'other'}, RegExp('مضخة الديزل|توقيت الوقود'), 'hp_pump'),
  ({'g_motor'}, RegExp('سائل الإضافة'), 'def_tank'),
  ({'g_motor'}, RegExp('الانتركولر|مبرّد'), 'water_pump'),
  ({'g_motor'}, RegExp('الخطوي'), 'idle_valve'),
  ({'g_temp'}, RegExp('الراديتر|المحرك'), 'ect'),
  ({'g_press'}, RegExp('هواء السحب'), 'map'),
  ({'g_press', 'g_sol', 'other'}, RegExp('فاكيوم|VSV'), 'vacuum'),
  ({'g_press'}, RegExp('سولينويد|صمام'), 'valve'),
  ({'g_press'}, RegExp('الفرامل'), 'brake_press'),
  ({'g_sol'}, RegExp('المقود'), 'eps'),
  ({'g_sol'}, RegExp('إطفاء|الحقن|ضغط الوقود'), 'fuel_cut hp_pump'),
  ({'g_sol'}, RegExp('مجمّع السحب'), 'intake_flaps vacuum'),
  ({'g_vac'}, RegExp('خزان الوقود'), 'canister purge'),
  ({'other'}, RegExp('بخاخات'), 'injector'),
  ({'other'}, RegExp('الباب'), 'gearmotor lock'),
  ({'other'}, RegExp('الكمبروسر'), 'compressor'),
  ({'other'}, RegExp('الدفع الثنائي'), 'transfer'),
  ({'other'}, RegExp('لم يشتغل|إعادة تشغيل'), 'starter battery fuel_pump spark'),
  ({'other'}, RegExp('CAN|الاتصال|البيانات'), 'network ecu'),
];

const _wireFails = {Fail.cut, Fail.flat, Fail.ground, Fail.power, Fail.short, Fail.wire, Fail.noise, Fail.load};

/// The parts to look into for a code of the component [comp], the most important one first.
List<String> partsFor(String comp, {Fail fail = Fail.plain, String title = ''}) {
  for (final (comps, words, parts) in _byTitle) {
    if (comps.contains(comp) && words.hasMatch(title)) return parts.split(' ');
  }
  return (_byFail[(comp, fail)] ?? (_wireFails.contains(fail) ? _byWire[comp] : null) ?? _partsOf[comp]!).split(' ');
}

/// The components that open the part [id] first.
Iterable<String> compsOf(String id) => _partsOf.entries.where((e) => e.value.split(' ').first == id).map((e) => e.key);

/// The component that the part [id] stands for: the one with the same name, or else the one that has the most codes.
/// Some parts have none, as the wheel.
String? compOf(String id, int Function(String comp) codes) {
  if (_partsOf.containsKey(id)) return id;
  if (restParts.any((p) => p.id == id)) return null;
  final first = compsOf(id).toList(), all = first.isEmpty ? [for (final e in _partsOf.entries) if (e.value.split(' ').contains(id)) e.key] : first;
  // the ones for titles that name no part come last
  int weight(String comp) => comp.startsWith('g_') || comp == 'other' ? 0 : 1 + codes(comp);
  return all.reduce((a, b) => weight(b) > weight(a) ? b : a);
}

/// Pieces of the car that open something else than the first part of their component. A dash: there is nothing to open.
final _ofPiece = {
  for (final MapEntry(key: part, value: kinds) in const {
    'cylinder': 'block head cylinder crankshaft', 'spark': 'plug', 'phaser': 'phaser_in phaser_ex', 'timing': 'timing_cover', 'lifter': 'cover', 'oil_pump': 'oil_pump', 'valve': 'oil_control', 'ect': 'ect', //
    'turbo': 'turbo', 'speed': 'turbo_speed', 'intake_flaps': 'intake', 'egr': 'egr_pipe', 'purge': 'purge_hose', 'fan': 'fan_shroud', 'alternator': 'alternator_pulley', 'compressor': 'compressor_pulley',
    'converter': 'bell', 'gears': 'diff_gear', 'valve_body': 'valve_body', 'transfer': 'front_diff front_shaft', 'ecu': 'tcu bcm door_ecu seat_ecu', 'air_susp': 'air_spring air_pump_level height', 'wss': 'hub',
    'brake_press': 'brake_press', 'booster': 'master', 'sonar': 'sonar', 'lock': 'lock handle', 'clockspring': 'steering_wheel', 'defog': 'rear_glass',
    'wheel': 'wheel', 'cv_joint': 'axle', 'arm': 'arm', 'belt_drive': 'belt tensioner crank_pulley', 'oil_filter': 'oil_filter', 'intercooler': 'intercooler turbo_pipe', 'condenser': 'condenser ac_lines', //
    'manifold': 'exhaust exhaust_pipe', 'muffler': 'exhaust_mid resonator muffler tailpipe', 'radar': 'radar', 'speaker': 'radio amplifier',
  }.entries)
    for (final kind in kinds.split(' ')) kind: part,
};

/// The kind of piece in the car that stands for the part [id], where no component does.
String? pieceOf(String id) => _ofPiece.entries.where((e) => e.value == id).map((e) => e.key).firstOrNull;

/// The part that opens for a piece of the car of this [kind], or null.
String? insideOf(String kind) {
  final comp = partOfKind[kind], part = _ofPiece[kind] ?? (comp == null ? '-' : partsFor(comp).first);
  return part == '-' ? null : part;
}
