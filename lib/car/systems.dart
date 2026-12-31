import 'build.dart';
import 'fails.dart';

/// The car sorted by what the pieces do together, for looking around in it.
enum CarSystem {
  all('الكل', 'اضغط على أي قطعة حتى تعرف اسمها ومكانها وكوداتها.', {}),
  engine(
    'المحرك من داخل',
    'الاحتراق يدفع البستم، والبستم يدوّر الكرنك. جنزير التايمن يربط الكرنك بالكامات اللي تفتح الصمامات بوقتها.',
    {'piston', 'rod', 'cylinder', 'crankshaft', 'cam_in', 'cam_ex', 'valve_in', 'valve_ex', 'plug', 'coil', 'phaser_in', 'phaser_ex', 'timing', 'oil_pump', 'vvt_in', 'vvt_ex', 'cmp_in', 'cmp_ex', 'ckp', 'reluctor', 'knock', 'oil_sensor', 'oil_level', 'oil_control', 'oil_filter', 'oil_pan', 'pcv'},
  ),
  air(
    'الهواء',
    'الهواء يدخل من الفلتر، يقيسه حساس الـMAF، ويمر بالثروتل لمجمّع السحب. من هالقياس يعرف الكمبيوتر شگد وقود يرش.',
    {'air_box', 'air_filter', 'maf', 'iat', 'duct', 'throttle', 'throttle_plate', 'throttle_motor', 'tps', 'idle_valve', 'intake', 'intake_flap', 'map', 'pcv'},
    ways: {'air': Medium.air},
  ),
  turbo(
    'التيربو',
    'غازات العادم تدوّر التيربو، والتيربو يكبس الهواء. الانتركولر يبرّده قبل ما يدخل للمحرك.',
    {'turbo', 'wastegate', 'turbo_speed', 'intercooler', 'turbo_pipe', 'boost_sensor', 'cac_temp', 'exhaust', 'intake', 'throttle', 'map', 'air_box'},
  ),
  fuel(
    'الوقود',
    'الطرمبة تدفع الوقود من الخزان للنوزلات. أبخرة الخزان تنجمع بعلبة الكربون وبعدها يسحبها المحرك.',
    {'fuel_tank', 'fuel_pump', 'fuel_level', 'fuel_line', 'fuel_filter', 'rail', 'rail_sensor', 'regulator', 'injector', 'fuel_neck', 'fuel_cap', 'fuel_door', 'canister', 'evap_vent', 'evap_switch', 'evap_line', 'evap_sensor', 'purge', 'purge_hose'},
    ways: {'fuel': Medium.fuel, 'vapour': Medium.vapour},
  ),
  spark(
    'الإشعال',
    'الكمبيوتر يعرف مكان كل بستم من حساس الكرنك وحساس الكامة، ويأمر كويل كل سلندر يعطي شرارة للبلك بوقتها.',
    {'coil', 'plug', 'ckp', 'reluctor', 'cmp_in', 'cmp_ex', 'phaser_in', 'phaser_ex', 'knock', 'ecu', 'harness', 'battery', 'fuse_box', 'main_relay'},
  ),
  exhaust(
    'العادم',
    'الغازات تطلع من المحرك وتمر بالكتلايزر اللي ينظفها. حساس الأوكسجين اللي قبله يضبط الخليط، واللي بعده يراقب الكتلايزر.',
    {'exhaust', 'cat', 'o2_1', 'o2_2', 'exhaust_pipe', 'exhaust_mid', 'resonator', 'muffler', 'tailpipe', 'egr', 'egr_pipe', 'egr_temp', 'exhaust_flap'},
    ways: {'exhaust': Medium.exhaust},
  ),
  cooling(
    'التبريد',
    'مضخة الماي تدوّر الماي بالمحرك. الثرموستات يفتح من يحمى، فيروح الماي للراديتر يبرد ويرجع.',
    {'radiator', 'fan_shroud', 'fan', 'coolant_tank', 'coolant_level', 'hose_top', 'hose_bottom', 'heater_hose', 'thermostat', 'water_outlet', 'ect', 'water_pump', 'water_pulley', 'belt', 'crank_pulley', 'heater_core', 'coolant_valve'},
    ways: {'water': Medium.water},
  ),
  drive(
    'الگير والدفع',
    'محوّل العزم ينقل دوران المحرك للگير، والسولينويدات تختار السرعة، وبعدها الدفرنس يوزع القوة على العجلات.',
    {'converter', 'trans_pump', 'gears', 'clutch', 'diff_gear', 'valve_body', 'solenoid', 'trans_pan', 'input_speed', 'output_speed', 'range_switch', 'shift_cable', 'shifter', 'axle', 'wheel', 'tcu', 'transfer', 'transfer_motor', 'driveshaft', 'rear_diff'},
  ),
  brakes(
    'الفرامل',
    'الدواسة تضغط الزيت لكل عجلة. حساس السرعة ورا كل عجلة يخلي الـABS يعرف إذا العجلة قفلت، فيرخي الضغط ويرجعه بسرعة.',
    {'disc', 'caliper', 'park_motor', 'tone', 'wss', 'booster', 'master', 'brake_tank', 'brake_press', 'brake_level', 'abs', 'abs_pump', 'abs_valves', 'abs_ecu', 'brake_lines', 'pedal_brake', 'brake_switch', 'park_lever', 'park_cable'},
  ),
  steering(
    'المقود والتعليق',
    'المقود يحرّك الجريدة، وموتور صغير يساعدك. الدبلات والسبرنگات تمسك العجلة على الشارع.',
    {'wheel', 'strut', 'spring', 'arm', 'hub', 'rack', 'column', 'eps', 'torque_sensor', 'steering_wheel', 'steer_angle', 'tpms', 'yaw'},
  ),
  electric(
    'الكهرباء',
    'البطارية تشغّل السلف، وبعد التشغيل الدينمو يغذي السيارة ويشحن البطارية. كل شي يمر بعلبة الفيوزات.',
    {'battery', 'battery_posts', 'battery_sensor', 'battery_cable', 'fuse_box', 'main_relay', 'alternator', 'alternator_pulley', 'belt', 'crank_pulley', 'starter', 'harness'},
    ways: {'charge': null},
  ),
  network(
    'الكمبيوترات',
    'كل نظام إله كمبيوتر، وكلهم يحچون وية بعض على سلكين (شبكة CAN). إذا واحد سكت، الباقين يسجلون كود يبدي بحرف U.',
    {'ecu', 'tcu', 'abs_ecu', 'bcm', 'gateway', 'airbag_ecu', 'cluster', 'mil', 'door_ecu', 'seat_ecu', 'screen', 'radio', 'bus'},
    ways: {'bus': null},
  ),
  climate(
    'المكيّف',
    'الكمبروسر يضغط الغاز، يبرد بالكوندنسر قدام الراديتر، ويتمدد بالمبخّر ورا الدشبول فيبرّد هواء المقصورة.',
    {'compressor', 'ac_clutch', 'ac_valve', 'compressor_pulley', 'belt', 'condenser', 'ac_lines', 'ac_sensor', 'evaporator', 'heater_core', 'blend_door', 'blend', 'blower_fan', 'evap_temp', 'cabin_sensor', 'ambient'},
  ),
  safety(
    'الإيرباگ',
    'حساسات التصادم تبلّغ كمبيوتر الإيرباگ، وخلال أجزاء من الثانية يفتح الوسائد ويشد الأحزمة. لا تشتغل عليه بنفسك.',
    {'airbag_driver', 'airbag_pass', 'airbag_side', 'airbag_curtain', 'airbag_ecu', 'belt_f', 'crash_f', 'crash_s', 'occupant', 'clockspring', 'steering_wheel'},
  ),
  hybrid(
    'الهايبرد',
    'البطارية الكبيرة تغذي محرك الدفع عن طريق الإنفرتر، ومن تبرّك يرجع المحرك يشحنها. الكيبلات البرتقالية جهدها خطر.',
    {'hv_battery', 'hv_relay', 'hv_plug', 'hv_fan', 'hv_temp', 'hv_cable', 'inverter', 'dcdc', 'motor_cable', 'motor', 'motor_rotor', 'generator', 'generator_rotor', 'charger', 'charge_port'},
    ways: {'power': null},
    layout: Layout.hybrid,
  ),
  diesel(
    'الديزل',
    'البمب يرفع ضغط الديزل، وشمعات التسخين تساعد التشغيل البارد. فلتر العادم يصيد الدخان، واليوريا تعالج الغازات.',
    {'glow', 'hp_pump', 'rail', 'rail_sensor', 'injector', 'dpf', 'dpf_sensor', 'pm_sensor', 'nox', 'scr', 'def_injector', 'def_tank', 'egr', 'egr_cooler', 'egr_pipe', 'egt', 'fuel_filter', 'fuel_line', 'fuel_tank'},
    layout: Layout.inline,
  ),
  body(
    'البدي والأضوية',
    'موتورات الزجاج والأقفال والمرايات والأضوية، ويتحكم بيها كمبيوتر البدي.',
    {'window_motor', 'lock', 'door_ecu', 'speaker', 'mirror', 'wiper', 'rain_sensor', 'camera', 'dome', 'sunroof', 'defog', 'trunk_lock', 'rear_camera', 'sonar', 'keyless', 'amplifier', 'headlamp', 'turn', 'tail', 'horn', 'siren', 'radar', 'bcm', 'fuel_door'},
  );

  const CarSystem(this.label, this.works, this.kinds, {this.ways = const {}, this.layout});
  final String label;

  /// how it works, in a sentence or two
  final String works;

  /// kinds of its pieces, see [pieceNames] in names.dart
  final Set<String> kinds;

  /// what runs through it: name of the way in the model, and what it is, or null for a current
  final Map<String, Medium?> ways;

  /// the only car that has it
  final Layout? layout;
}
