import 'dart:math' as math;

import 'kit.dart';
import 'model.dart';
import 'shape.dart';

/// The automatic gearbox next to an engine that lies across the car, with the shafts to the front wheels.
void transaxle(Kit kit, {required bool hybrid}) {
  kit
    ..hub = const V(1.50, .36, -.02)
    ..base = const V(.70, .10, -.30)
    ..spread = 1.35;
  const c = V(1.56, .345, 0), way = V(0, 0, -1), diff = V(1.36, .300, 0);
  final bell = kit('bell');
  bell.of(Stuff.alloy).turned(c + const V(0, 0, .028), way, const [(0, .150), (0, .170), (.010, .170), (.012, .160), (.056, .148), (.064, .140)], sides: 26, sharp: .5);
  for (var i = 0; i < 9; i++) {
    final a = i * 2 * math.pi / 9 + .2, at = c + V(math.cos(a), math.sin(a), 0) * .163;
    bell.of(Stuff.steel).cylinder(at + const V(0, 0, .032), at + const V(0, 0, .012), .008, cut: 0, sides: 6);
  }
  final box = kit('gearbox');
  box.of(Stuff.alloy)
    ..turned(c + const V(0, 0, -.036), way, const [(0, .138), (.060, .132), (.070, .124), (.190, .116), (.246, .100), (.262, .080), (.262, 0)], sides: 24, sharp: .6)
    ..turned(diff + const V(0, 0, .002), way, const [(0, 0), (0, .046), (.020, .096), (.120, .096), (.165, .070), (.200, .042), (.224, .040), (.224, 0)], sides: 20, sharp: .6)
    ..box(const V(1.455, .318, -.075), const V(.15, .150, .110), cut: .02);
  for (var i = 0; i < 5; i++) {
    final a = .35 + i * .55;
    box.of(Stuff.alloy).box(c + V(math.cos(a) * .124, math.sin(a) * .124, -.160), const V(.018, .010, .170), axes: (V(math.cos(a), math.sin(a), 0), V(-math.sin(a), math.cos(a), 0), V.right), cut: .002);
  }

  // ---- inside: converter, pump, planet gears, clutches and the ring of the differential
  if (!hybrid) {
    final converter = kit('converter', inside: true, motion: const Spin(c, V.right));
    converter.of(Stuff.copper).turned(c + const V(0, 0, .022), way, const [(0, 0), (0, .03), (.004, .085), (.014, .112), (.030, .120), (.044, .112), (.054, .085), (.058, .03), (.058, 0)], sides: 22, sharp: -1);
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      converter.of(Stuff.steel).box(c + V(math.cos(a) * .078, math.sin(a) * .078, .024), const V(.026, .012, .008), axes: (V(math.cos(a), math.sin(a), 0), V(-math.sin(a), math.cos(a), 0), V.right), cut: .001);
    }
  }
  final pump = kit('trans_pump', inside: true, motion: const Spin(c, V.right));
  pump.of(Stuff.gold)
    ..gear(c + const V(0, 0, -.054), V.right, .046, .014, 12, deep: .2)
    ..cylinder(c + const V(0, 0, -.045), c + const V(0, 0, -.070), .026, cut: 0, sides: 12);
  if (hybrid) {
    _motor(kit, 'generator', c + const V(0, 0, -.020), .085, 1.7);
    _motor(kit, 'motor', c + const V(0, 0, -.165), .105, .9);
  }
  for (final (i, (z, r, speed)) in (hybrid ? const [(-.135, .070, .6)] : const [(-.100, .100, .82), (-.158, .096, .55), (-.216, .088, .34)]).indexed) {
    final at = c + V(0, 0, z), g = kit('gears_${i + 1}', inside: true, motion: Spin(c, V.right, speed));
    g.of(Stuff.steel).gear(at, V.right, .026, .022, 14, deep: .16);
    for (var k = 0; k < 4; k++) {
      final a = k * math.pi / 2;
      g.of(Stuff.gold).gear(at + V(math.cos(a), math.sin(a), 0) * (r * .5), V.right, r * .24, .020, 11, deep: .18);
    }
    g.of(Stuff.steel).turned(at - const V(0, 0, .012), V.right, [(0, r * .80), (0, r), (.024, r), (.024, r * .80), (0, r * .80)], sides: 24, sharp: .5);
  }
  if (!hybrid) {
    final clutch = kit('clutch', inside: true, motion: const Spin(c, V.right, .34));
    for (var i = 0; i < 5; i++) {
      clutch.of(i.isEven ? Stuff.copper : Stuff.steel).turned(c + V(0, 0, -.246 - i * .0075), way, const [(0, .048), (0, .082), (.005, .082), (.005, .048), (0, .048)], sides: 20, sharp: .5);
    }
  }
  final ring = kit('diff_gear', inside: true, motion: const Spin(diff, V.right, -.12));
  ring.of(Stuff.steel).gear(diff + const V(0, 0, -.078), V.right, .088, .026, 36, deep: .08);
  ring.of(Stuff.iron).cylinder(diff + const V(0, 0, -.13), diff + const V(0, 0, -.03), .044, sides: 14);

  // ---- the hydraulic unit under it
  final body = kit('valve_body', inside: true);
  body.of(Stuff.alloy)
    ..box(const V(1.535, .214, -.168), const V(.190, .020, .200), cut: .004)
    ..box(const V(1.525, .194, -.168), const V(.160, .018, .180), cut: .004);
  for (var i = 0; i < 5; i++) {
    body.of(Stuff.dark).cylinder(V(1.455 + i * .032, .180, -.235), V(1.455 + i * .032, .180, -.105), .005, cut: 0, sides: 6);
  }
  for (final (i, name) in ['a', 'b', 'c', 'd', 'e', 'f'].indexed) {
    final s = kit('solenoid_$name', inside: true), at = V(1.632, .204, -.088 - i * .032);
    s.of(Stuff.steel).cylinder(at, at + V.front * .016, .009, cut: 0, sides: 10);
    s.of(i < 4 ? Stuff.green : Stuff.blue).cylinder(at + V.front * .014, at + V.front * .046, .0125, sides: 12);
    s.of(Stuff.dark).box(at + const V(.040, .012, 0), const V(.014, .012, .012), cut: .002);
  }
  final pan = kit('trans_pan');
  pan.of(Stuff.iron)
    ..box(const V(1.560, .228, -.168), const V(.250, .010, .240), cut: .003)
    ..box(const V(1.560, .194, -.168), const V(.224, .064, .214), cut: .016);

  // ---- outside: sensors, the switch that knows the position of the lever, and its cable
  kit
    ..sensor('input_speed', const V(1.602, .466, -.085), const V(.35, 1, 0), size: 1.05)
    ..sensor('output_speed', const V(1.398, .392, -.055), const V(-.45, 1, 0), size: 1.05);
  final range = kit('range_switch');
  range.of(Stuff.dark)
    ..cylinder(const V(1.520, .452, -.205), const V(1.520, .486, -.205), .034, sides: 14)
    ..box(const V(1.566, .474, -.205), const V(.036, .022, .030), cut: .004);
  range.of(Stuff.steel).box(const V(1.500, .494, -.205), const V(.090, .006, .018), cut: .001);
  final cable = kit('shift_cable');
  kit.hose(cable, Stuff.dark, const [V(1.460, .496, -.205), V(1.30, .55, -.20), V(1.05, .50, -.08), V(.80, .36, -.03), V(.40, .36, 0), V(.20, .44, 0)], .006, sides: 6);

  // ---- shafts to the front wheels
  kit
    ..base = const V(.30, -.10, 0)
    ..spread = .2;
  for (final (s, from) in [('l', const V(1.36, .300, -.226)), ('r', const V(1.36, .300, .008))]) {
    final side = s == 'l' ? -1.0 : 1.0;
    _shaft(kit, 'axle_f$s', from, V(1.35, .32, .655 * side), away: V(.30, -.12, .55 * side));
  }
}

void _shaft(Kit kit, String id, V a, V b, {V? away, double boot = .036, Extra? only}) {
  final p = kit(id, away: away, only: only), d = (b - a).unit;
  p.of(Stuff.steel).cylinder(a, b, .013, cut: 0, sides: 9);
  for (final (at, way) in [(a, d), (b, d * -1)]) {
    p.of(Stuff.rubber).turned(at, way, [(0, 0), (0, boot), (.022, boot), (.034, boot * .82), (.040, boot * .88), (.050, boot * .66), (.056, boot * .72), (.066, boot * .5), (.080, .014)], sides: 12, sharp: .3);
  }
}

void _motor(Kit kit, String id, V at, double r, double speed) {
  final p = kit(id, inside: true), turn = kit('${id}_rotor', inside: true, motion: Spin(at, V.right, speed));
  p.of(Stuff.steel).turned(at, const V(0, 0, -1), [(.010, r * .72), (.010, r), (.078, r), (.078, r * .72), (.010, r * .72)], sides: 24, sharp: .5);
  for (var i = 0; i < 12; i++) {
    final a = i * math.pi / 6, o = at + V(math.cos(a), math.sin(a), 0) * (r * .84);
    p.of(Stuff.copper).box(o - const V(0, 0, .044), V(r * .20, r * .30, .090), axes: (V(math.cos(a), math.sin(a), 0), V(-math.sin(a), math.cos(a), 0), V.right), cut: .006);
  }
  turn.of(Stuff.iron).cylinder(at - const V(0, 0, .014), at - const V(0, 0, .074), r * .66, cut: .003, sides: 20);
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4;
    turn.of(Stuff.blue).box(at + V(math.cos(a), math.sin(a), 0) * (r * .62) - const V(0, 0, .044), V(r * .10, r * .34, .050), axes: (V(math.cos(a), math.sin(a), 0), V(-math.sin(a), math.cos(a), 0), V.right), cut: .002);
  }
}

/// The gearbox behind an engine that stands along the car, with the shaft to the back and the transfer case of a 4x4.
void longGearbox(Kit kit, double front) {
  kit
    ..hub = V(front - .30, .34, 0)
    ..base = const V(.15, -.42, 0)
    ..spread = 1.25;
  final c = V(front, .345, 0);
  const way = V(-1, 0, 0);
  V at(double back, [double up = 0, double right = 0]) => c + V(-back, up, right);
  final bell = kit('bell');
  bell.of(Stuff.alloy).turned(c, way, const [(0, .165), (0, .182), (.010, .182), (.014, .172), (.080, .150), (.120, .128)], sides: 26, sharp: .5);
  final box = kit('gearbox');
  box.of(Stuff.alloy)
    ..turned(at(.118), way, const [(0, .128), (.150, .120), (.300, .104), (.330, .090), (.440, .070), (.470, .052), (.480, .052), (.480, 0)], sides: 24, sharp: .6)
    ..box(at(.260, -.075), const V(.300, .060, .230), cut: .02);
  for (var i = 0; i < 4; i++) {
    box.of(Stuff.alloy).turned(at(.150 + i * .060), way, [(0, .100), (0, .128 - i * .006), (.008, .128 - i * .006), (.008, .100)], sides: 24, sharp: .5);
  }
  final converter = kit('converter', inside: true, motion: Spin(c, V.front));
  converter.of(Stuff.copper).turned(at(.012), way, const [(0, 0), (0, .03), (.006, .090), (.020, .126), (.040, .136), (.062, .126), (.078, .090), (.084, .03), (.084, 0)], sides: 22, sharp: -1);
  final pump = kit('trans_pump', inside: true, motion: Spin(c, V.front));
  pump.of(Stuff.gold)
    ..gear(at(.112), V.front, .050, .016, 12, deep: .2)
    ..cylinder(at(.100), at(.130), .028, cut: 0, sides: 12);
  for (final (i, (x, r, speed)) in const [(.170, .102, .82), (.232, .098, .55), (.294, .092, .34)].indexed) {
    final g = kit('gears_${i + 1}', inside: true, motion: Spin(c, V.front, speed)), o = at(x);
    g.of(Stuff.steel).gear(o, V.front, .026, .022, 14, deep: .16);
    for (var k = 0; k < 4; k++) {
      final a = k * math.pi / 2;
      g.of(Stuff.gold).gear(o + V(0, math.cos(a), math.sin(a)) * (r * .5), V.front, r * .24, .020, 11, deep: .18);
    }
    g.of(Stuff.steel).turned(o - V.front * .012, V.front, [(0, r * .80), (0, r), (.024, r), (.024, r * .80), (0, r * .80)], sides: 24, sharp: .5);
  }
  final clutch = kit('clutch', inside: true, motion: Spin(c, V.front, .34));
  for (var i = 0; i < 6; i++) {
    clutch.of(i.isEven ? Stuff.copper : Stuff.steel).turned(at(.325 + i * .0075), way, const [(0, .046), (0, .080), (.005, .080), (.005, .046), (0, .046)], sides: 20, sharp: .5);
  }
  final body = kit('valve_body', inside: true);
  body.of(Stuff.alloy).box(at(.260, -.108), const V(.220, .030, .180), cut: .004);
  for (var i = 0; i < 5; i++) {
    body.of(Stuff.dark).cylinder(at(.180 + i * .040, -.128, -.07), at(.180 + i * .040, -.128, .07), .005, cut: 0, sides: 6);
  }
  for (final (i, name) in ['a', 'b', 'c', 'd', 'e', 'f'].indexed) {
    final s = kit('solenoid_$name', inside: true), o = at(.170 + i * .034, -.104, .088);
    s.of(Stuff.steel).cylinder(o, o + V.right * .016, .009, cut: 0, sides: 10);
    s.of(i < 4 ? Stuff.green : Stuff.blue).cylinder(o + V.right * .014, o + V.right * .042, .0125, sides: 12);
    s.of(Stuff.dark).box(o + const V(0, .012, .038), const V(.012, .012, .014), cut: .002);
  }
  final pan = kit('trans_pan');
  pan.of(Stuff.iron)
    ..box(at(.260, -.112), const V(.320, .010, .270), cut: .003)
    ..box(at(.260, -.142), const V(.290, .056, .240), cut: .016);
  kit
    ..sensor('input_speed', at(.165, .110, -.055), const V(0, 1, -.5), size: 1.05)
    ..sensor('output_speed', at(.440, .058, -.035), const V(0, 1, -.6), size: 1.05);
  final range = kit('range_switch');
  range.of(Stuff.dark)
    ..cylinder(at(.240, -.01, -.112), at(.240, -.01, -.146), .034, sides: 14)
    ..box(at(.240, .036, -.130), const V(.030, .036, .022), cut: .004);
  range.of(Stuff.steel).box(at(.262, -.01, -.154), const V(.090, .018, .006), cut: .001);
  final cable = kit('shift_cable');
  kit.hose(cable, Stuff.dark, [at(.300, -.01, -.154), at(.50, .02, -.13), const V(.45, .40, -.05), const V(.20, .44, 0)], .006, sides: 6);

  // ---- to the back wheels
  kit
    ..base = const V(-.10, -.42, 0)
    ..spread = .25;
  final end = at(.480);
  final shaft = kit('driveshaft', motion: Spin(end, (const V(-1.13, .320, 0) - end).unit, .34));
  shaft.of(Stuff.steel)
    ..cylinder(end, const V(-1.12, .320, 0), .030, cut: .006, sides: 14)
    ..cylinder(end - V.front * .010, end - V.front * .050, .042, sides: 12)
    ..cylinder(const V(-1.08, .320, 0), const V(-1.13, .320, 0), .042, sides: 12);
  rearDrive(kit);
  _transferCase(kit, end);
}

/// Differential and shafts of driven back wheels.
void rearDrive(Kit kit, {Extra? only}) {
  const at = V(-1.35, .320, 0);
  final diff = kit('rear_diff', only: only);
  diff.of(Stuff.iron)
    ..ball(at, .098, axis: V.right, flat: .82, sides: 18)
    ..cylinder(at + V.front * .06, at + V.front * .215, .060, r2: .040, sides: 14)
    ..cylinder(at - V.right * .150, at + V.right * .150, .040, sides: 14);
  diff.of(Stuff.steel).cylinder(at - V.front * .085, at - V.front * .100, .070, sides: 16);
  for (final (s, side) in [('l', -1.0), ('r', 1.0)]) {
    final p = kit('axle_r$s', only: only, away: V(-.2, -.3, .45 * side));
    p.of(Stuff.steel).cylinder(at + V.right * (.150 * side), V(-1.35, .32, .655 * side), .013, cut: 0, sides: 9);
    for (final (x, d) in [(.155, 1.0), (.655, -1.0)]) {
      p.of(Stuff.rubber).turned(at + V.right * (x * side), V.right * (side * d), const [(0, 0), (0, .036), (.022, .036), (.034, .030), (.040, .032), (.050, .024), (.056, .026), (.066, .018), (.080, .014)], sides: 12, sharp: .3);
    }
  }
}

/// The box that shares the drive between front and back, with the motor that switches it.
void _transferCase(Kit kit, V at) {
  final p = kit('transfer', only: Extra.allWheel);
  p.of(Stuff.alloy)
    ..cylinder(at + V.front * .040, at - V.front * .130, .090, sides: 20)
    ..cylinder(at + const V(.040, -.050, -.135), at + const V(-.110, -.050, -.135), .066, sides: 16)
    ..box(at + const V(-.040, -.025, -.070), const V(.130, .100, .110), cut: .02);
  final motor = kit('transfer_motor', only: Extra.allWheel);
  motor.of(Stuff.dark)
    ..cylinder(at + const V(-.135, .045, .030), at + const V(-.215, .045, .030), .032, sides: 14)
    ..box(at + const V(-.150, .090, .030), const V(.040, .030, .040), cut: .005);
  final front = kit('front_shaft', only: Extra.allWheel);
  front.of(Stuff.steel).cylinder(at + const V(.045, -.050, -.135), const V(1.22, .270, -.150), .020, sides: 12);
  final diff = kit('front_diff', only: Extra.allWheel);
  diff.of(Stuff.iron)
    ..ball(const V(1.35, .275, -.150), .070, axis: V.right, flat: .9, sides: 16)
    ..cylinder(const V(1.30, .275, -.150), const V(1.20, .270, -.150), .034, sides: 12);
  _shaft(kit, 'axle_fl', const V(1.35, .285, -.210), const V(1.35, .32, -.655), only: Extra.allWheel, away: const V(.3, -.3, -.45));
  _shaft(kit, 'axle_fr', const V(1.35, .285, -.090), const V(1.35, .32, .655), only: Extra.allWheel, away: const V(.3, -.3, .45));
}

/// Four wheel drive of a car with its engine across: a shaft from the gearbox to the back.
void rearTakeOff(Kit kit) {
  kit
    ..base = const V(-.10, -.42, 0)
    ..spread = .25;
  final p = kit('transfer', only: Extra.allWheel);
  p.of(Stuff.alloy)
    ..cylinder(const V(1.36, .300, .010), const V(1.36, .300, .090), .068, sides: 18)
    ..cylinder(const V(1.33, .295, .055), const V(1.20, .290, .050), .044, sides: 14);
  final shaft = kit('driveshaft', only: Extra.allWheel);
  shaft.of(Stuff.steel)
    ..cylinder(const V(1.20, .290, .050), const V(-1.12, .320, 0), .026, cut: .006, sides: 14)
    ..cylinder(const V(1.21, .290, .050), const V(1.16, .290, .050), .038, sides: 12);
  final motor = kit('transfer_motor', only: Extra.allWheel);
  motor.of(Stuff.dark)
    ..cylinder(const V(-1.10, .375, .055), const V(-1.17, .375, .055), .030, sides: 14)
    ..box(const V(-1.12, .415, .055), const V(.040, .030, .036), cut: .005);
  rearDrive(kit, only: Extra.allWheel);
}
