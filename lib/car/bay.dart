import 'dart:math' as math;

import 'kit.dart';
import 'model.dart';
import 'shape.dart';

/// Cooling, battery, computers and the outer half of the air conditioning.
void engineBay(Kit kit, {required bool twin, required bool hybrid}) {
  // ---- cooling
  kit
    ..hub = const V(1.70, .475, 0)
    ..base = const V(.70, .12, 0)
    ..spread = 1.0;
  final radiator = kit('radiator');
  radiator.of(Stuff.alloy).box(const V(1.945, .475, 0), const V(.026, .390, .610), cut: .003);
  for (final s in [-1.0, 1.0]) {
    radiator.of(Stuff.dark).box(V(1.945, .475, .335 * s), const V(.050, .420, .060), cut: .012);
  }
  radiator.of(Stuff.steel).cylinder(const V(1.945, .680, .325), const V(1.945, .708, .325), .024, sides: 14);
  for (var i = 0; i < 11; i++) {
    radiator.of(Stuff.steel, .04).box(V(1.930, .300 + i * .035, 0), const V(.006, .006, .600), cut: .001);
  }
  final shroud = kit('fan_shroud');
  for (final z in [-.165, .165]) {
    shroud.of(Stuff.dark)
      ..turned(V(1.922, .475, z), const V(-1, 0, 0), const [(0, .158), (0, .168), (.044, .168), (.044, .158), (0, .158)], sides: 26, sharp: .5)
      ..cylinder(V(1.880, .475, z), V(1.850, .475, z), .036, sides: 14);
    for (var k = 0; k < 3; k++) {
      final a = math.pi / 2 + k * 2 * math.pi / 3, d = V(0, math.sin(a), math.cos(a));
      shroud.of(Stuff.dark).box(V(1.880, .475, z) + d * .098, const V(.006, .130, .014), axes: (V.front, d, d.cross(V.front)), cut: .002);
    }
  }
  for (final (id, z) in [('fan_1', -.165), ('fan_2', .165)]) {
    final at = V(1.900, .475, z), fan = kit(id, motion: Spin(at, V.front, 1.3));
    fan.of(Stuff.steel).cylinder(at - V.front * .012, at + V.front * .012, .040, sides: 14);
    for (var k = 0; k < 7; k++) {
      final a = k * 2 * math.pi / 7, d = V(0, math.cos(a), math.sin(a)), w = V.front.cross(d);
      fan.of(Stuff.steel).plate([at + d * .036 - w * .014, at + d * .150 - w * .026 + V.front * .006, at + d * .150 + w * .026 - V.front * .006, at + d * .036 + w * .016], V.front * .003);
    }
  }
  final tank = kit('coolant_tank', away: const V(.45, .55, .45));
  tank.of(Stuff.lamp).box(const V(1.700, .690, .590), const V(.160, .130, .095), cut: .02);
  tank.of(Stuff.blue).cylinder(const V(1.690, .752, .590), const V(1.690, .782, .590), .026, sides: 14);
  kit.sensor('coolant_level', const V(1.760, .650, .540), const V(.2, 0, -1), size: .85, away: const V(.45, .55, .40));
  final top = kit('hose_top'), bottom = kit('hose_bottom'), heater = kit('heater_hose', away: const V(.30, .55, 0));
  final hot = twin
      ? const [V(1.798, .640, .062), V(1.850, .680, .130), V(1.900, .690, .250), V(1.940, .640, .325)]
      : const [V(1.588, .660, -.060), V(1.660, .690, -.100), V(1.800, .690, -.190), V(1.880, .670, -.280), V(1.938, .640, -.330)];
  final cold = twin
      ? const [V(1.812, .424, -.082), V(1.845, .370, -.140), V(1.880, .310, -.250), V(1.935, .310, -.330)]
      : const [V(1.664, .562, -.055), V(1.735, .500, -.110), V(1.800, .390, -.190), V(1.870, .320, -.270), V(1.935, .310, -.330)];
  top.of(Stuff.rubber).pipe(hot, .020, sides: 10);
  bottom.of(Stuff.rubber).pipe(cold, .020, sides: 10);
  final back = twin ? const V(1.300, .660, .050) : const V(1.530, .660, .010);
  final warm = [back, V(back.x - .10, .660, .060), const V(1.080, .600, .080), const V(.975, .570, .085)];
  heater.of(Stuff.rubber)
    ..pipe(warm, .0115, sides: 8)
    ..pipe([const V(.975, .570, .035), const V(1.080, .590, .030), V(back.x - .14, .620, .020), V(back.x - .02, .560, -.010)], .0115, sides: 8);
  kit.valve('coolant_valve', const V(1.060, .604, .082), V.up, size: 1.0);
  kit.ways['water'] = [
    hot,
    [const V(1.945, .640, .30), const V(1.945, .475, 0), const V(1.945, .310, -.30)],
    cold,
    warm,
  ];

  // ---- the front of the car: condenser, horn, crash sensors, radar
  final condenser = kit('condenser');
  condenser.of(Stuff.steel).box(const V(1.988, .465, 0), const V(.012, .350, .600), cut: .002);
  condenser.of(Stuff.alloy)
    ..cylinder(const V(1.988, .285, .305), const V(1.988, .645, .305), .012, sides: 8)
    ..cylinder(const V(1.988, .285, -.305), const V(1.988, .645, -.305), .012, sides: 8);
  for (var i = 0; i < 9; i++) {
    condenser.of(Stuff.alloy, .04).box(V(1.997, .305 + i * .040, 0), const V(.008, .010, .600), cut: .002);
  }
  final horn = kit('horn', away: const V(.85, -.10, -.10));
  for (final (z, r) in [(-.235, .048), (-.345, .042)]) {
    horn.of(Stuff.red)
      ..turned(V(2.030, .600, z), V.front, [(0, 0), (0, r * .8), (.010, r), (.020, r), (.024, r * .8), (.024, 0)], sides: 18, sharp: .6)
      ..turned(V(2.052, .600, z), V.front, [(0, r * .35), (.018, r * .62), (.022, r * .62), (.010, r * .30)], sides: 14, sharp: .4);
    horn.of(Stuff.dark).cylinder(V(2.030, .600, z), V(2.008, .600, z), r * .4, sides: 12);
  }
  for (final (id, s) in [('crash_fl', -1.0), ('crash_fr', 1.0)]) {
    final p = kit(id, away: V(.70, .10, .15 * s));
    p.of(Stuff.amber).box(V(2.010, .570, .430 * s), const V(.030, .044, .060), cut: .006);
    p.of(Stuff.dark).box(V(1.990, .570, .430 * s), const V(.020, .030, .030), cut: .003);
  }
  final radar = kit('radar', away: const V(.95, 0, 0));
  radar.of(Stuff.dark).box(const V(2.140, .400, 0), const V(.030, .080, .100), cut: .010);
  radar.of(Stuff.blue, .03).box(const V(2.156, .400, 0), const V(.008, .060, .080), cut: .003);
  final ambient = kit.sensor('ambient', const V(2.030, .370, .280), const V(.4, -1, 0), size: .8);
  ambient.away = const V(.85, -.05, .1);
  final siren = kit('siren', away: const V(.40, .60, -.30));
  siren.of(Stuff.dark).turned(const V(1.830, .620, -.585), V.up, const [(0, 0), (0, .036), (.040, .040), (.060, .046), (.066, .040), (.050, .020), (.050, 0)], sides: 16, sharp: .4);

  // ---- pump that blows air into the exhaust while the engine is cold
  final smog = kit('smog_pump', only: Extra.smog, away: const V(.55, .30, .45));
  smog.of(Stuff.dark)
    ..cylinder(const V(1.810, .455, .565), const V(1.810, .555, .565), .046, sides: 18)
    ..cylinder(const V(1.810, .425, .565), const V(1.810, .455, .565), .034, sides: 16);
  smog.of(Stuff.steel, .02).cylinder(const V(1.810, .500, .565), const V(1.810, .516, .565), .048, sides: 18);
  smog.of(Stuff.rubber).pipe(const [V(1.810, .550, .565), V(1.780, .610, .540), V(1.660, .625, .440), V(1.500, .610, .330), V(1.385, .575, .250)], .014, sides: 9);

  // ---- box with the air filter
  kit
    ..hub = const V(1.55, .60, -.30)
    ..base = const V(.45, .85, -.40)
    ..spread = 1.1;
  final box = kit('air_box');
  box.of(Stuff.dark)
    ..box(const V(1.745, .655, -.390), const V(.205, .085, .195), cut: .016)
    ..box(const V(1.745, .740, -.390), const V(.205, .070, .195), cut: .016)
    ..pipe(const [V(1.835, .735, -.380), V(1.900, .745, -.360), V(1.975, .735, -.330), V(2.030, .720, -.310)], .034, sides: 10, steps: 8);
  final filter = kit('air_filter', inside: true);
  filter.of(Stuff.lamp).box(const V(1.745, .698, -.390), const V(.190, .030, .180), cut: .004);
  for (var i = 0; i < 11; i++) {
    filter.of(Stuff.amber).box(V(1.660 + i * .017, .698, -.390), const V(.006, .036, .172), cut: .001);
  }

  // ---- battery or the inverter of a hybrid, fuses, computers
  if (hybrid) {
    _inverter(kit);
    _battery(kit, const V(-1.72, .480, .520));
  } else {
    _battery(kit, V(1.500, .705, twin ? -.435 : -.390));
  }
  final fuses = kit('fuse_box');
  fuses.of(Stuff.dark)
    ..box(const V(1.600, .725, -.590), const V(.210, .075, .110), cut: .008)
    ..box(const V(1.600, .775, -.590), const V(.200, .024, .100), cut: .006);
  final relay = kit('main_relay');
  relay.of(Stuff.amber, .03).box(const V(1.545, .800, -.590), const V(.032, .036, .032), cut: .003);
  relay.of(Stuff.dark, .02)
    ..box(const V(1.590, .795, -.600), const V(.030, .026, .030), cut: .003)
    ..box(const V(1.632, .795, -.600), const V(.030, .026, .030), cut: .003);
  final ecu = kit('ecu', away: const V(.10, .95, .35));
  ecu.of(Stuff.alloy).box(const V(1.045, .790, .245), const V(.030, .150, .220), cut: .004);
  for (var i = 0; i < 9; i++) {
    ecu.of(Stuff.steel, .05).box(V(1.064, .790, .160 + i * .0212), const V(.012, .130, .005), cut: .001);
  }
  ecu.of(Stuff.dark)
    ..box(const V(1.050, .700, .195), const V(.036, .034, .080), cut: .004)
    ..box(const V(1.050, .700, .295), const V(.036, .034, .080), cut: .004);
  final tcu = kit('tcu');
  tcu.of(Stuff.dark).box(const V(1.330, .700, -.310), const V(.030, .110, .140), cut: .006);
  tcu.of(Stuff.steel, .04).box(const V(1.348, .710, -.310), const V(.006, .070, .100), cut: .001);
  final harness = kit('harness');
  void loom(List<V> way, [double r = .010]) => harness.of(Stuff.rubber).pipe(way, r, sides: 6);
  loom(const [V(1.055, .690, .195), V(1.090, .640, .16), V(1.120, .640, -.05), V(1.200, .650, -.22), V(1.330, .640, -.300)]);
  loom(const [V(1.330, .645, -.305), V(1.420, .600, -.480), V(1.520, .680, -.560)], .011);
  loom(const [V(1.055, .690, .295), V(1.070, .660, .36), V(1.040, .600, .43), V(1.090, .600, .520)], .008);
  if (!twin) loom(const [V(1.090, .640, .16), V(1.260, .770, .14), V(1.420, .800, .26), V(1.560, .800, .43)], .008);

  // ---- pipes of the air conditioning
  final pipes = kit('ac_lines', away: const V(.35, .55, .30));
  final from = twin ? const V(1.660, .330, .250) : const V(1.735, .352, .315);
  pipes.of(Stuff.alloy)
    ..pipe([from, V(from.x + .06, .400, from.z + .10), const V(1.900, .560, .430), const V(1.985, .620, .315)], .0075, sides: 7)
    ..pipe(const [V(1.985, .300, .315), V(1.910, .330, .440), V(1.800, .600, .500), V(1.500, .800, .540), V(1.180, .800, .540), V(1.020, .700, .330), V(.960, .640, .140)], .0065, sides: 7)
    ..pipe([const V(.960, .610, .165), const V(1.040, .680, .360), const V(1.200, .770, .510), const V(1.500, .770, .510), const V(1.640, .640, .470), V(from.x - .03, .400, from.z + .08), V(from.x - .03, from.y, from.z)], .0105, sides: 7);
  kit.sensor('ac_sensor', const V(1.785, .640, .505), const V(.3, 1, .1), size: 1.05, away: const V(.45, .60, .32));
}

void _battery(Kit kit, V at) {
  final p = kit('battery');
  p.of(Stuff.dark)
    ..box(at, const V(.175, .160, .245), cut: .006)
    ..box(at + const V(0, .088, 0), const V(.165, .020, .235), cut: .004);
  p.of(Stuff.blue, .04).box(at + const V(.0885, -.010, 0), const V(.002, .080, .170), cut: .0005);
  final posts = kit('battery_posts');
  posts.of(Stuff.red, .03).cylinder(at + const V(.050, .095, -.085), at + const V(.050, .122, -.085), .017, sides: 12);
  posts.of(Stuff.steel, .03).cylinder(at + const V(.050, .095, .085), at + const V(.050, .118, .085), .010, sides: 10);
  final sensor = kit('battery_sensor');
  sensor.of(Stuff.blue, .03).box(at + const V(.015, .112, .085), const V(.050, .020, .036), cut: .004);
  final cables = kit('battery_cable'), plus = at + const V(.050, .12, -.085);
  // from the fuses to the computer of the engine
  const inside = [V(1.520, .690, -.560), V(1.420, .600, -.480), V(1.330, .645, -.305), V(1.200, .650, -.22), V(1.120, .640, -.05), V(1.090, .640, .16), V(1.055, .700, .195)];
  if (at.x < 0) {
    final long = [plus, at + const V(.12, .14, -.10), const V(-1.30, .22, .33), const V(.80, .20, .33), const V(1.04, .48, .12), const V(1.40, .60, -.46), const V(1.52, .72, -.56)];
    cables.of(Stuff.red).pipe(long, .0085, sides: 7);
    kit.ways['charge'] = [long, inside];
    cables.of(Stuff.dark).pipe([at + const V(.015, .11, .085), at + const V(-.09, .08, .15), const V(-1.86, .36, .52)], .0085, sides: 7);
  } else {
    final engine = kit['alternator'].centre, back = engine + (engine.z > 0 ? const V(0, .02, -.075) : const V(-.075, .02, 0));
    final charge = [back, V.mix(back, plus, .35) + const V(.075, -.095, 0), V.mix(back, plus, .75) + const V(.075, -.060, 0), plus];
    final fuses = [plus, at + const V(.075, .135, -.14), const V(1.590, .800, -.545)];
    final start = [plus, at + const V(.110, .05, -.02), const V(1.640, .55, -.26), const V(1.700, .450, -.150)];
    for (final way in [charge, fuses, start]) {
      cables.of(Stuff.red).pipe(way, .0085, sides: 7);
    }
    kit.ways['charge'] = [charge, fuses, start, inside];
    cables.of(Stuff.dark).pipe([at + const V(.015, .11, .085), at + const V(-.09, .08, .10), const V(1.420, .50, -.240)], .0085, sides: 7);
  }
}

/// The high voltage side of a hybrid under the bonnet.
void _inverter(Kit kit) {
  final p = kit('inverter');
  p.of(Stuff.alloy)
    ..box(const V(1.500, .690, -.385), const V(.260, .130, .260), cut: .012)
    ..box(const V(1.500, .765, -.385), const V(.230, .030, .230), cut: .008);
  for (var i = 0; i < 7; i++) {
    p.of(Stuff.steel, .04).box(V(1.410 + i * .030, .784, -.385), const V(.008, .014, .210), cut: .002);
  }
  p.of(Stuff.orange, .04).box(const V(1.500, .690, -.2535), const V(.150, .060, .004), cut: .001);
  final dcdc = kit('dcdc');
  dcdc.of(Stuff.alloy).box(const V(1.340, .690, -.440), const V(.060, .100, .130), cut: .008);
  final phase = kit('motor_cable');
  for (var i = 0; i < 3; i++) {
    phase.of(Stuff.orange).pipe([V(1.450 + i * .045, .665, -.262), V(1.470 + i * .040, .600, -.215), V(1.500 + i * .035, .520, -.200), V(1.510 + i * .035, .460, -.200)], .0105, sides: 8, steps: 9);
  }
}
