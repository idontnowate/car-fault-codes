import '../fails.dart';
import 'work.dart';

/// What breaks inside each part, by the kind of fault. "w" are its wires and plug where they are called something else,
/// "e" is what the electrical faults point to besides them, and "*" stands for every kind that is not listed.
/// A component of the database that opens the part of another one can have a line of its own.
const _guilty = <String, String>{
  // fuel
  'injector': 'e: coil | stuck mech slow: needle spring core | leak rich over flood: seat needle seal_low | block lean under weak: plate filter seat | calib value: plate needle seat | *: coil needle plate',
  'hp_pump': 'e: coil plunger | timing: cam roller piston | stuck mech: plunger spring piston | under lean: seal inlet piston | over: inlet plunger spring | leak: seal body | value differ calib: inlet plunger seal | *: piston inlet coil',
  'regulator': 'e: coil | stuck slow mech: ball plunger mesh | under leak lean: seat mesh seal_a | over rich: ball spring seal_b | *: ball seat coil',
  'rail': 'e: sensor | leak: cups rings injectors | over: relief sensor | under: injectors relief cups | *: sensor relief injectors',
  'press': 'e: board membrane | leak: seal shell | inner: board legs | calib: gauge board | *: membrane gauge legs',
  'rail_press': 'e: board membrane | leak: seal shell | inner: board legs | calib: gauge board | *: membrane gauge legs',
  'oil_press': 'e: board membrane | leak: seal shell | inner: board legs | calib: gauge board | *: membrane gauge legs',
  'gas_press': 'e: board membrane | leak: seal shell | inner: board legs | calib: gauge board | *: membrane gauge legs',
  'brake_press': 'e: board membrane | leak: seal shell | inner: board legs | calib: gauge board | *: membrane gauge legs',
  'fuel_pump': 'e: armature brushes | block under lean: sock filter wheel | over: regulator filter | stuck mech: wheel armature sock | heat: sock armature brushes | *: armature brushes sock',
  'fuel_level': 'e: card wiper | stuck mech: arm float hub | *: card wiper float',
  'fuel_filter': 'e: sensor heater | block under lean: element bowl gasket | *: sensor element bowl',
  'water_fuel': 'e: sensor | *: bowl sensor drain',
  'fuel_heater': 'e: heater | *: heater element',
  'flex': 'e: board inner | *: inner board outer',
  'gas': 'e: coil | leak: seat diaphragm gasin | block under lean: filter seat lever | over rich: seat lever load | stuck slow mech: lever plunger filter | heat cold: water | *: coil filter seat',
  // the engine itself
  'coil': 'e: igniter second first | timing knock: igniter boot second | over: igniter first | value: igniter spring boot | *: second boot igniter',
  'spark': 'e: terminal resistor | *: ground centre ceramic',
  'glow': 'w: cable | e: heat module | heat: heat control | inner wrong: module | *: heat module cable',
  'cylinder': 'weak under: rings exhaust gasket | over knock: piston plug | stuck mech: shell rings crank | misfire: rings injector plug | *: rings exhaust gasket',
  'lifter': 'e: coil | stuck mech: pins_lock valve plunger | value slow calib under over: valve gallery pins_lock | *: pins_lock coil gallery',
  'knock': 'e: crystal | knock: crystal block bolt | value over under: bolt crystal washers | *: crystal bolt washers',
  'timing': '*: chain tpiston guide',
  'ckp': 'e: coil | over: - | timing mech calib: wheel pole | value differ wrong: wheel pole coil | *: coil wheel pole',
  'cmp': 'e: chip | timing differ calib mech: wheel chip | *: chip wheel cap',
  'speed': 'e: chip | over: - | mech: wheel magnet | *: chip wheel cap',
  'ocv': 'e: coil | stuck mech: spool mesh return | timing value slow under over: spool mesh sleeve | *: coil spool mesh',
  'phaser': '*: lock tips spiral',
  'oil_pump': 'under weak: screen relief pockets | over: relief spring | stuck mech: relief screen outer | leak: outlet seal cover | heat: screen pockets | *: relief screen outer',
  'trans_pump': 'e: stator board | leak: volute seal | under: outer inner volute | stuck mech: outer shaft rotor | heat: shaft stator | over: board | *: stator board outer',
  'mount': 'e: coil | *: rubber track coil',
  'pcv': 'e: heater | block under stuck: shuttle hose seat | leak lean: grommet hose clip | *: shuttle hose grommet',
  // air
  'maf': 'e: film board | leak: seal tube | differ: film temp | value over under lean rich plain: film mesh seal | *: film board mesh',
  'map': 'e: asic die | block under over value: port_a die | leak: port_a seal | *: die port_a asic',
  'boost': 'e: asic die | block under over value: port_a die | leak: port_a seal | *: die port_a asic',
  'baro': 'e: asic die | block under over value: port_a die | leak: port_a seal | *: die port_a asic',
  'dp': 'e: asic die | block value over under: port_a port_b die | leak: port_a port_b box | *: die port_a asic',
  'iat': 'e: bead legs | *: bead legs cage',
  'throttle': 'e: armature board brushes | block lean rich stuck slow under over flood: carbon plate return | leak: body carbon | mech: sector middle plate | calib: board carbon plate | value: carbon board armature | *: board armature carbon',
  'idle_valve': 'e: coil coil_b | leak over flood: seat pintle seal | *: pintle seat bearing',
  'pedal': 'e: board | stuck mech: spring arm shoe | *: board magnet kick',
  'intake_flaps': 'e: actuator sensor | stuck mech block: carbon flaps rod | value calib: sensor link carbon | leak: flange runners | *: actuator flaps carbon',
  'air_filter': 'e: maf | leak lean flood: hose clamp box | block under: element snorkel dust | *: element hose maf',
  'turbo': 'under block worn flat: vanes turbine shaft | over: vanes | stuck slow mech calib value: vanes shaft bearings | leak: seals oil | heat: oil bearings shaft | *: vanes shaft bearings',
  'wastegate': 'e: coil | stuck mech slow: rod gate diaphragm | under: diaphragm hoses gate | over: rod gate hoses | heat load: coil | *: diaphragm hoses gate',
  // exhaust
  'o2': 'w: cable plug | e: element heater | slow: element shield electrode | lean: gasket element shield | rich: element shield | heat: heater element | *: element shield air',
  'o2_heater': 'w: cable plug | e: heater | *: heater contacts',
  'nox': 'w: cable plug | e: board heater | block: shield | heat: heater board | *: second first shield',
  'pm': 'w: cable plug | e: heater board | *: electrode soot shield',
  'egt': 'w: cable plug | e: bead joint | *: bead tip joint',
  'manifold': 'leak: gasket studs bellows | *: gasket studs bellows',
  'muffler': 'block: mesh walls inlet | leak: shell joint | *: shell walls joint',
  'cat': 'w: - | e: grid sensors | heat: brick cell | leak: shell mat | *: cell brick sensors',
  'cat_heat': 'w: - | e: grid | *: grid cell',
  'dpf': 'w: taps heat | e: heat | block over under value: brick soot taps | heat: soot heat brick | worn: brick soot cell | *: soot brick doc',
  'scr': 'w: - | e: coil nozzle | block: nozzle line mixer | stuck: needle nozzle | leak: line nozzle | over under value: nozzle spray slip | worn: brick spray | *: nozzle brick line',
  'def_tank': 'e: armature level heater | heat cold: heater fluid | under: fluid level filter | stuck mech: pump filter armature | *: level fluid pump',
  'egr': 'e: armature sensor | block under: carbon body valve | flood over leak: valve seat carbon | stuck slow mech: carbon valve spring | value calib differ: sensor carbon valve | *: carbon sensor armature',
  'egr_cooler': 'w: - | e: actuator sensor | worn block under: soot tubes fins | stuck mech: flap spring soot | leak: tubes ends | *: soot tubes sensor',
  'exh_flap': 'e: armature sensor | stuck mech: plate bushes shaft | leak: bushes pipe | *: plate sensor armature',
  'sec_air': 'e: armature brushes | block under: filter disc wheel | flood: disc spring | leak: hose gasket body | stuck mech: disc diaphragm wheel | heat: armature | *: armature disc filter',
  'canister': 'e: coil | leak: hoses vent lid | block: vent sponge coal | stuck mech: plunger spring sponge | flood: coal hoses | *: vent hoses lid',
  'purge': 'e: coil | stuck mech: plunger seat spring | block slow: screen plunger | flood leak: seat pad plunger | *: coil plunger seat',
  'valve': 'e: coil | stuck mech: plunger seat spring | block slow: screen plunger | flood leak: seat pad plunger | *: coil plunger seat',
  'vacuum': 'e: coil | stuck mech: plunger seat spring | block slow: screen plunger | flood leak: seat pad hoses | *: coil plunger hoses',
  'fuel_cut': 'e: coil | stuck mech: plunger seat spring | block slow: screen plunger | flood leak: seat pad plunger | *: coil plunger seat',
  // cooling
  'thermostat': 'w: - | e: heater | cold under stuck mech: plate spring capsule | *: capsule plate heater',
  'temp': 'e: bead legs | *: bead legs paste',
  'ect': 'e: bead legs | *: bead legs paste',
  'oil_temp': 'e: bead legs | *: bead legs paste',
  'fuel_temp': 'e: bead legs | *: bead legs paste',
  'water_pump': 'e: stator board | stuck mech: impeller shaft rotor | under block: impeller shaft volute | over: board | heat: shaft stator | leak: seal volute hoses | *: stator impeller board',
  'water_valve': 'e: armature sensor | stuck mech: drum sector seals | leak: seals top house | *: drum sensor armature',
  'radiator': 'leak under: low tank tubes | *: tubes fins cap',
  'intercooler': 'leak under: clamps pipe_in seal | e: sensor | *: fins inner clamps',
  'belt_drive': 'stuck: arm base tension | *: arm coil tension',
  'oil_filter': 'leak: gasket can plate | under stuck: paper anti bypass | *: paper gasket anti',
  'fan': 'e: armature relay module | stuck mech heat: bearing blades armature | under: brushes armature module | over: module relay | *: armature relay module',
  'grille': 'e: armature board | stuck mech: slats gears link | heat: armature gears | *: armature link gears',
  'level': 'e: reed | leak: seal bottle | *: fluid reed float',
  'oil_level': 'e: reed | leak: seal | *: fluid reed float',
  'brake_level': 'e: reed | leak: seal bottle | *: fluid reed float',
  // gearbox
  'converter': 'slip: lockup oneway | heat: lockup oneway stator | stuck: lockup damper | mech: oneway stator turbine | *: lockup turbine oneway',
  'gears': 'slip: frictions piston band | slow: piston springs frictions | stuck: band piston frictions | mech inner: planets sun ring | heat: frictions steels | *: frictions piston planets',
  'dct': 'e: actuator sensor | slip heat: k1 k2 piston1 | slow under: piston1 piston2 k1 | stuck: fork sync actuator | mech: sync fork springs | calib: sensor piston1 k1 | *: sensor fork actuator',
  'shift_sol': 'e: coil | stuck mech value: ball screens plunger | *: coil ball screens',
  'press_sol': 'e: coil | stuck mech: spool screens plunger | under over value: spool feedback screens | *: coil spool screens',
  'valve_body': 'e: sols board press | block worn under slow: filter lanes spools | over: spools springs press | heat: lanes filter | inner calib wrong: board sols | *: sols spools press',
  'range_switch': 'e: tracks wipers | stuck mech: rotor shaft roller | calib: comb rotor | *: wipers tracks rotor',
  'transfer': 'e: armature sensor | slip heat: pack press pump | mech: chain front ramp | stuck: ramp armature pack | *: armature sensor pack',
  'cvt': 'slip: belt cylinder1 cylinder2 | *: sensor belt cylinder1',
  'shift_lock': 'e: coil sensor | stuck mech: plunger latch detent | *: sensor coil latch',
  // brakes, steering, wheels
  'wss': 'w: cable plug | e: chip | mech: balls gap ring | value differ wrong: ring gap chip | *: chip ring gap',
  'abs': 'e: coils armature board | leak: lanes pistons | slow stuck: inlet outlet pistons | heat: board armature | inner wrong calib: board press | value: coils press armature | *: coils armature board',
  'abs_pump': 'e: armature brushes | leak: pistons lanes | stuck: cam pistons armature | heat: armature brushes pistons | *: armature pistons board',
  'abs_valve': 'e: coils | *: inlet outlet coils',
  'booster': 'e: level press | leak under: diaphragm check cups | mech stuck: hub cups push | over: cups tank | *: diaphragm check press',
  'caliper': 'e: armature wear | heat: piston pins2 pad1 | stuck: screw piston pins2 | leak: square hose | slow: hose piston | worn under over: pad1 pad2 wear | *: pad1 armature piston',
  'eps': 'e: torque armature board | stuck mech: rack worm_ring yoke | inner wrong calib: board torque | heat: armature board | *: torque board armature',
  'clockspring': 'w: ribbon plug | e: traces | calib differ wrong value: board small ring | mech: ribbon rotor | *: ribbon traces board',
  'steer_angle': 'w: wires plug | e: board | *: board small ring',
  'air_susp': 'e: height pump valve | heat: pump | leak under: bellows line dryer | mech: rod tube | *: height pump bellows',
  'wheel': 'e: valve | under leak: valve rim liner | *: tread valve weight',
  'cv_joint': 'e: ring | leak: boot clamps seal | *: ring boot balls',
  'arm': '*: bush ball boot',
  'tpms': 'w: - | e: cell board aerial | under: core stem rim | inner: board press | *: cell press stem',
  'yaw': 'e: chip board | calib: board mass | *: chip fingers mass',
  'crash': 'e: chip board | calib: board mass | *: chip fingers mass',
  // airbags
  'airbag': 'e: squib bridge | over: plug squib | under short: short squib | block: filter squib | *: squib plug short',
  'belt': 'e: gas switch | over: plug gas | under: gas plug | *: gas switch plug',
  'occupant': 'e: sheet cells | *: cells sheet board',
  'airbag_ecu': 'e: driver caps | inner: cpu memory caps | value: memory accel | *: memory cpu accel',
  // electricity
  'battery': 'e: clamps sensor | under weak flat: clamps plus minus | over: sensor acid | differ: sensor clamps | noise: clamps salt straps | *: plus minus clamps',
  'alternator': 'e: regulator brushes terminal | over: regulator | heat: diodes bearing coils | mech stuck: bearing bearing2 pulley | *: brushes regulator diodes',
  'starter': 'e: coil disc | stuck mech: lever plunger clutch | value under: brushes disc armature | *: disc brushes coil',
  'relay': 'w: legs | e: coil no fuse | stuck: no arm spring | *: coil no fuse',
  'harness': 'w: - | cut: lines pins wound | flat: pins lines sockets | ground: wound ground lines | power short: wound lines pins | noise: pins rust sockets | value under over: ground rust pins | *: lines rust ground',
  'network': 'w: - | silent: stub gateway high | cut: high low ends | ground power short: high low stub | bus noise: ends high low | wrong calib: gateway engine | inner: engine gateway | *: high low ends',
  'ecu': 'e: board drivers power | heat: drivers paste | inner calib wrong: cpu flash board | leak: seal vent | under over value: power caps cpu | *: cpu flash board',
  'ecu_out': 'e: drivers board | *: drivers board',
  'key': 'e: ring chip | silent flat: chip ring cell | wrong calib: chip reader | inner: reader chip | *: chip ring reader',
  'keyless': 'e: board cell | silent flat: cell board | *: cell board buttons',
  'cluster': 'e: lights board | inner calib wrong: memory board | *: lights board motors',
  'display': 'e: screen board | *: screen board',
  'mileage': 'e: board memory | *: memory board',
  'speaker': 'w: leads plug | e: coil terminals | *: coil cone leads',
  'switch': 'e: two one | stuck mech: plunger stopper spring | *: two bridge plunger',
  // heating and cooling the cabin
  'condenser': 'leak: rings tubes | over heat: fins fan tubes | under: tubes rings drier | *: fins fan rings',
  'compressor': 'e: coil control | load: coil plate bearing | heat: oil pistons bearing | stuck mech: pistons swash bearing | leak: seal | value over under differ: control relief valves | *: coil control plate',
  'hvac': 'e: servos probe | worn block: filter evap valve | value: probe servos valve | *: servos blend probe',
  'blower': 'e: power armature fuse | *: power armature brushes',
  'blend': 'e: armature board | stuck mech: gear1 gear3 lever | value differ calib: board wiper | leak: lid | *: armature board gear1',
  'gearmotor': 'e: armature board | stuck mech: gear1 gear3 lever | value differ calib: board wiper | leak: lid | *: armature board gear1',
  // body
  'lock': 'e: switch armature | stuck mech: claw pawl springs | *: switch armature claw',
  'door_lock': 'e: armature switch2 | stuck mech: claw pawl springs | *: armature switch2 wheel',
  'window': 'e: armature switch | stuck mech value over: seal rope carriers | *: armature hall rope',
  'mirror': 'e: motors heat sensor | stuck mech: ball screws unit | *: motors sensor heat',
  'seat': 'e: flex armature switch | stuck mech: screws sliders lift | *: armature hall screws',
  'wiper': 'e: armature park | stuck mech: rods pivots wheel | *: armature park pump',
  'headlamp': 'e: bulb ballast | *: bulb ballast level',
  'tail': 'w: strip plug | e: sockets leds | *: sockets strip leds',
  'turn': 'w: strip plug | e: turn sockets | *: turn sockets strip',
  'horn': 'e: coil points | *: points coil skin',
  'camera': 'e: chip heater | *: glass chip pad',
  'radar': 'calib: screws bracket cover | block weak: cover | heat: ribs wave_chip | e: board wave_chip | *: cover screws board',
  'sonar': 'e: disc board | *: disc ring board',
  'rain': 'e: receivers board | *: gel receivers senders',
  'seat_heat': 'e: wire hot ntc | *: wire hot switch',
  'defog': 'w: tabs bars | e: broken relay | *: broken tabs relay',
  // high voltage
  'hv_battery': 'w: taps cables | e: board cells | block heat cold slow: filter fan duct | stuck: relays fan | worn under: cells bars | differ: cells ntc | leak: case | isolation: cells case cables | value: cells current ntc | *: cells board ntc',
  'hv_batt_temp': 'w: taps cables | e: ntc board | heat: filter fan ntc | *: ntc board fan',
  'hv_batt_cool': 'w: cables taps | e: fan board | *: fan filter duct',
  'contactor': 'e: coil hall | stuck mech: bridge fixed plunger | slow: charge plunger | value over differ: hall bridge | *: bridge coil hall',
  'hv_current': 'w: bus base | e: hall | *: hall bus',
  'hv_plug': 'w: cores lock | isolation: jacket cores seals | *: lock lever pins',
  'charge_port': 'w: cables plug | e: talk ntc actuator | stuck mech: bolt actuator | heat: ac dc ntc | *: talk bolt ac',
  'charger': 'e: board fuse hv | heat: water sinks switches | short: switches bridge | inner: board switches | *: switches caps board',
  'dcdc': 'e: out12 fuse | heat: water sinks out12 | *: out12 switches board',
  'inverter': 'w: dc out | e: driver hall | heat: power water cooler | inner calib wrong: brain driver | over under: cap hall | *: power driver hall',
  'motor': 'w: phases | e: hairpins resolver ntc | heat: hairpins ports ntc | mech stuck: bearings rotor magnets | value differ calib: resolver target | *: hairpins resolver magnets',
  'motor_pos': 'w: phases | e: resolver target | *: resolver target',
  'fuel_cell': 'w: cables plug | e: board collectors | *: membranes plates hydrogen',
};

/// Words of a title that name an inner piece, and what that piece may be called.
final _named = <(RegExp, String)>[
  (RegExp('سخّان|تسخين|المسخّن'), 'heater grid hot heat'),
  (RegExp('غسّال|رشاش|ماء المسّاحات'), 'pump jets'),
  (RegExp('حساس (تيار|التيار)'), 'current hall'),
  (RegExp('حرارة (دخول )?محفّز'), 'brick'),
  (RegExp('حساس (حرارة|الحرارة)|حرارة خلايا|حرارة البطارية'), 'ntc temp bead probe'),
  (RegExp('حساس (موضع|الموضع|مكان|زاوية)|موضع'), 'sensor resolver board'),
  (RegExp('حساس (ضغط|الضغط)'), 'press membrane die'),
  (RegExp('مستوى'), 'level reed'),
  (RegExp('الزينون|HID'), 'ballast'),
  (RegExp('انعطاف|غمّاز|إشارة (اليمين|اليسار)'), 'turn'),
  (RegExp('الرجوع'), 'back'),
  (RegExp('ريليه'), 'relay relays'),
  (RegExp('مروحة'), 'fan'),
  (RegExp('بطارية (الريموت|المفتاح|الحساس)'), 'cell'),
  (RegExp('مفتاح|حساس حزام'), 'switch'),
  (RegExp('ذاكرة|EEPROM|ROM|RAM'), 'flash memory'),
  (RegExp('سولينويد'), 'coil sols coils'),
  (RegExp('موتور|مضخة'), 'armature stator pump'),
  (RegExp('تآكل'), 'wear'),
];

/// The control units on the network, by the words of a title.
final _units = <(RegExp, String)>[
  (RegExp('فرامل|ABS|الثبات|الانزلاق'), 'brakes'),
  (RegExp('كمبيوتر المحرك|ECM|PCM'), 'engine'),
  (RegExp('البدي|البدن|BCM'), 'body'),
  (RegExp('البوابة|Gateway', caseSensitive: false), 'gateway'),
];

/// Which wires come first in each electrical fault.
const _electric = <Fail, List<int>>{
  Fail.cut: [0, 1], Fail.ground: [0, 1], Fail.power: [1, 0], Fail.wire: [1, 0], Fail.noise: [1, 0], Fail.flat: [1, 0], Fail.bus: [0, 1], Fail.silent: [1, 0], Fail.short: [0, 1], Fail.load: [0, 1], //
};

// what the causes of a code say, in the order of the page
final _sayWire = RegExp('سلك|ضفيرة'), _sayPlug = RegExp('فيشة'), _sayOther = RegExp('الكمبيوتر|التغذية|تغذية|الأرضي|بطارية|شغل سابق|فيوز|ماي|ماء');

List<String>? _pick(String who, Fail fail) {
  final line = _guilty[who];
  if (line == null) return null;
  List<String>? named, electric, rest;
  for (final part in line.split(' | ')) {
    final at = part.indexOf(': '), kinds = part.substring(0, at).split(' '), ids = part.substring(at + 2).split(' ')..remove('-');
    if (kinds.contains(fail.name)) named = ids;
    if (kinds.contains('e')) electric = ids;
    if (kinds.contains('*')) rest = ids;
  }
  return named ?? (_electric.containsKey(fail) ? electric : null) ?? rest ?? const [];
}

List<String> _wires(String who, String part) {
  for (final line in [_guilty[who], _guilty[part]]) {
    if (line == null) continue;
    for (final part in line.split(' | ')) {
      if (part.startsWith('w: ')) return part.substring(3).split(' ')..remove('-');
    }
  }
  return const ['wires', 'plug'];
}

/// The numbers of the inner pieces of [part] that a code points to, the most likely one first. [comp] is the component
/// the code is about, [title] its title, and [causes] are its causes in the order of the page.
List<int> suspects(String part, List<Bit> bits, Fail fail, {String comp = '', String title = '', Iterable<String> causes = const [], int most = 3}) {
  int? find(String id) {
    final i = bits.indexWhere((b) => b.id == id);
    return i < 0 ? null : i;
  }

  // the line of the component counts only in a part that has all its pieces
  var own = comp == part ? null : _pick(comp, fail);
  if (own != null && (own.isEmpty || !own.every((id) => find(id) != null))) own = null;
  final list = own ?? _pick(part, fail) ?? const <String>[];
  if (list.isEmpty) return const [];
  final hearts = [...list];
  void first(String ids) {
    final id = ids.split(' ').where((id) => find(id) != null).firstOrNull;
    if (id == null) return;
    hearts
      ..remove(id)
      ..insert(0, id);
  }

  final electric = _electric[fail], direct = _guilty[own == null ? part : comp]!.split(' | ').any((p) => p.substring(0, p.indexOf(': ')).split(' ').contains(fail.name));
  if (part == 'network') {
    for (final (words, id) in _units) {
      if (words.hasMatch(title)) {
        first(id);
        break;
      }
    }
  } else if (own == null && (electric != null || const {Fail.plain, Fail.value, Fail.differ, Fail.calib, Fail.inner, Fail.under, Fail.over}.contains(fail))) {
    for (final (words, ids) in _named) {
      if (words.hasMatch(title) && ids.split(' ').any((id) => find(id) != null)) {
        first(ids);
        break;
      }
    }
  }
  final out = <String>[];
  void add(String? id) {
    if (id != null && find(id) != null && !out.contains(id)) out.add(id);
  }

  final wires = _wires(comp, part);
  if (electric != null && !direct && wires.isNotEmpty && fail != Fail.load && fail != Fail.short) {
    final wire = wires.first, plug = wires.last;
    // as the causes on the page have it, and then as usual
    for (final c in causes) {
      final heating = c.contains('سلك التسخين');
      if (_sayWire.hasMatch(c) && !heating) add(wire);
      if (_sayPlug.hasMatch(c)) add(plug);
      if (heating || !_sayWire.hasMatch(c) && !_sayPlug.hasMatch(c) && !_sayOther.hasMatch(c)) add(hearts.first);
    }
    for (final i in electric) {
      add(i == 0 ? wire : plug);
    }
    // what the part itself has must be among them
    if (out.length >= most && !out.take(most).contains(hearts.first)) out.insert(most - 1, hearts.first);
  }
  hearts.forEach(add);
  if (electric != null && !direct) wires.forEach(add);
  return [for (final id in out.take(most)) find(id)!];
}

/// For the tests: every line of the table with the ids it names.
Iterable<(String, List<String>)> get guiltyLines => _guilty.entries.map((e) => (e.key, [for (final part in e.value.split(' | ')) ...part.substring(part.indexOf(': ') + 2).split(' ').where((id) => id != '-')]));
