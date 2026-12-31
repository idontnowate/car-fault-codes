import 'dart:math' as math;

import 'body.dart';
import 'kit.dart';
import 'model.dart';
import 'shape.dart';

const _corners = [('fl', axleFront, -1.0), ('fr', axleFront, 1.0), ('rl', axleRear, -1.0), ('rr', axleRear, 1.0)];

/// Frame, suspension, steering, brakes and wheel sensors.
void chassis(Kit kit) {
  kit
    ..hub = const V(0, .3, 0)
    ..base = const V(0, -.30, 0)
    ..spread = .12;

  // ---- the frame that carries engine and axles
  final frame = kit('frame');
  for (final z in [-1.0, 1.0]) {
    frame.of(Stuff.dark)
      ..box(V(1.52, .425, .475 * z), const V(.98, .080, .050), cut: .008)
      ..pipe([V(1.70, .215, .20 * z), V(1.66, .212, .42 * z), V(1.45, .210, .44 * z), V(1.20, .212, .38 * z), V(1.13, .215, .20 * z)], .026, sides: 8, steps: 14)
      ..pipe([V(-.92, .235, .52 * z), V(-1.14, .245, .44 * z), V(-1.50, .245, .42 * z), V(-1.60, .255, .34 * z)], .024, sides: 8, steps: 10)
      ..box(V(-1.93, .375, .50 * z), const V(.66, .070, .050), cut: .008);
  }
  frame.of(Stuff.dark)
    ..cylinder(const V(1.70, .215, -.22), const V(1.70, .215, .22), .026, sides: 8)
    ..cylinder(const V(1.13, .215, -.22), const V(1.13, .215, .22), .026, sides: 8)
    ..cylinder(const V(-1.14, .245, -.45), const V(-1.14, .245, .45), .022, sides: 8)
    ..cylinder(const V(-1.60, .255, -.35), const V(-1.60, .255, .35), .022, sides: 8);
  final beam = kit('bumper_beam', away: const V(.80, -.10, 0));
  beam.of(Stuff.iron).pipe(const [V(1.955, .500, -.60), V(2.050, .500, -.40), V(2.105, .500, 0), V(2.050, .500, .40), V(1.955, .500, .60)], .034, sides: 8, steps: 16);
  final back = kit('rear_beam', away: const V(-.60, -.10, 0));
  back.of(Stuff.alloy).pipe(const [V(-2.13, .480, -.62), V(-2.235, .480, -.40), V(-2.275, .480, 0), V(-2.235, .480, .40), V(-2.13, .480, .62)], .032, sides: 8, steps: 16);

  for (final (id, x, s) in _corners) {
    final front = x > 0, hub = V(x, wheelHeight, 0);
    V z(double v) => V(0, 0, v * s);
    final out = V(x * .12, -.12, .55 * s);

    // ---- hub, disc and caliper
    final knuckle = kit('hub_$id', away: out);
    knuckle.of(Stuff.iron)
      ..cylinder(hub + z(.640), hub + z(.700), .052, sides: 14)
      ..pipe([V(x + .005, .215, .655 * s), V(x + .035, .320, .640 * s), V(x + .012, .440, .630 * s)], .020, sides: 7, steps: 6);
    knuckle.of(Stuff.steel).cylinder(hub + z(.690), hub + z(.775), .034, sides: 12);
    final disc = kit('disc_$id', away: out * 1.25);
    disc.of(Stuff.steel)
      ..turned(hub + z(.712), V.right * s, const [(0, .064), (0, .144), (.008, .144), (.008, .064), (0, .064)], sides: 28, sharp: .5)
      ..turned(hub + z(.726), V.right * s, const [(0, .064), (0, .144), (.008, .144), (.008, .064), (0, .064)], sides: 28, sharp: .5)
      ..turned(hub + z(.712), V.right * s, const [(0, .072), (.040, .070), (.044, .064), (.044, .030)], sides: 18, sharp: .5);
    final angle = front ? 2.75 : .4, dir = V(math.cos(angle), math.sin(angle), 0), side = V(-dir.y, dir.x, 0);
    final caliper = kit('caliper_$id', away: out * 1.45);
    caliper.of(Stuff.gold)
      ..box(hub + dir * .120 + z(.688), const V(.062, .110, .032), axes: (dir, side, V.right), cut: .010)
      ..box(hub + dir * .122 + z(.752), const V(.058, .110, .018), axes: (dir, side, V.right), cut: .006)
      ..box(hub + dir * .158 + z(.720), const V(.020, .080, .080), axes: (dir, side, V.right), cut: .006);
    caliper.of(Stuff.dark)
      ..box(hub + dir * .110 + z(.707), const V(.050, .096, .009), axes: (dir, side, V.right), cut: .002)
      ..box(hub + dir * .110 + z(.7385), const V(.050, .096, .009), axes: (dir, side, V.right), cut: .002);
    if (!front) {
      final motor = kit('park_motor_$id', away: out * 1.3);
      motor.of(Stuff.dark)
        ..cylinder(hub + dir * .120 + z(.668), hub + dir * .120 + z(.612), .026, sides: 12)
        ..box(hub + dir * .080 + z(.640), const V(.050, .034, .036), axes: (dir, side, V.right), cut: .005);
    }

    // ---- the sensor that counts the turns of the wheel
    final ring = kit('tone_$id', away: out);
    ring.of(Stuff.steel).gear(hub + z(.676), V.right, .064, .010, 24, deep: .10);
    final sensor = kit('wss_$id', away: out * 1.1), at = hub + V(-.040, .062, .662 * s), way = V(-.55, .83, -.12 * s).unit;
    sensor.heart = at;
    sensor.of(Stuff.blue)
      ..cylinder(at, at + way * .034, .0105, sides: 10)
      ..box(at + way * .036, const V(.030, .012, .022), axes: (V(way.y, -way.x, 0).unit, way, V.right), cut: .003);
    sensor.of(Stuff.dark).pipe([at + way * .040, at + V(-.055, .110, -.030 * s), V(x - .060, .600, .580 * s), V(x - .075, .720, .520 * s)], .0045, sides: 5, steps: 12);

    // ---- the sensor for the pressure in the tyre, behind the valve
    final lift = V(math.cos(.95), math.sin(.95), 0), tpms = kit('tpms_$id', away: V(x * .16, 0, .95 * s));
    tpms.of(Stuff.blue).box(hub + lift * .196 + z(.735), const V(.018, .052, .030), axes: (lift, V(-lift.y, lift.x, 0), V.right), cut: .005);
    tpms.of(Stuff.gold).cylinder(hub + lift * .200 + z(.752), hub + lift * .190 + z(.800), .006, cut: 0, sides: 8);

    // ---- damper and spring, arm
    final foot = V(x + .012, .420, .632 * s), top = V(x - .020, front ? .862 : .840, .565 * s), up = (top - foot).unit;
    final strut = kit('strut_$id', away: V(x * .05, .42, .10 * s));
    strut.of(Stuff.dark)
      ..cylinder(foot, foot + up * .200, .027, sides: 12)
      ..turned(foot + up * .165, up, const [(0, .026), (.006, .066), (.012, .068), (.014, .026)], sides: 16, sharp: .3);
    strut.of(Stuff.steel).cylinder(foot + up * .190, top, .011, cut: 0, sides: 8);
    strut.of(Stuff.iron).cylinder(top - up * .012, top + up * .012, .068, sides: 18);
    final spring = kit('spring_$id', away: V(x * .05, .42, .10 * s));
    spring.of(Stuff.steel).spring(foot + up * .185, top - up * .016, .054, .0068, turns: 4.6, sides: 5);
    final bag = kit('air_spring_$id', only: Extra.air, away: V(x * .05, .42, .10 * s));
    bag.of(Stuff.rubber).turned(foot + up * .170, up, const [(0, .030), (.004, .058), (.040, .070), (.090, .062), (.140, .072), (.200, .062), (.240, .070), (.262, .060), (.266, .030)], sides: 18, sharp: .2);
    final height = kit('height_$id', only: Extra.air, away: out);
    height.of(Stuff.blue).box(V(x - .16, .330, .470 * s), const V(.040, .040, .024), cut: .005);
    height.of(Stuff.steel).pipe([V(x - .16, .330, .488 * s), V(x - .10, .320, .500 * s), V(x - .09, .235, .520 * s)], .004, sides: 5, smooth: false);
    final arm = kit('arm_$id', away: V(x * .08, -.16, .30 * s));
    final (a, b) = front ? (V(1.48, .222, .410 * s), V(1.18, .222, .390 * s)) : (V(-1.15, .250, .430 * s), V(-1.50, .250, .420 * s));
    arm.of(Stuff.iron)
      ..pipe([a, V.mix(a, V(x, .215, .650 * s), .5) + const V(0, .006, 0), V(x, .215, .650 * s)], .016, sides: 7, steps: 6)
      ..pipe([b, V.mix(b, V(x, .215, .650 * s), .5) + const V(0, .006, 0), V(x, .215, .650 * s)], .016, sides: 7, steps: 6)
      ..ball(V(x, .215, .652 * s), .022, sides: 10);
    arm.of(Stuff.rubber)
      ..cylinder(a - V.front * .022, a + V.front * .022, .023, sides: 10)
      ..cylinder(b - V.front * .022, b + V.front * .022, .023, sides: 10);
  }
  final airPump = kit('air_pump_level', only: Extra.air);
  airPump.of(Stuff.dark)
    ..cylinder(const V(-1.72, .30, .16), const V(-1.72, .30, .27), .046, sides: 14)
    ..cylinder(const V(-1.72, .37, .20), const V(-1.72, .37, .27), .028, sides: 12);
  airPump.of(Stuff.alloy).box(const V(-1.72, .30, .125), const V(.080, .100, .060), cut: .01);

  // ---- steering: the wheel, its column with the electric motor, and the rack
  kit
    ..base = const V(.10, -.34, 0)
    ..spread = .1;
  final rack = kit('rack');
  rack.of(Stuff.alloy).cylinder(const V(1.170, .268, -.320), const V(1.170, .268, .300), .023, sides: 12);
  rack.of(Stuff.alloy).cylinder(const V(1.165, .250, -.255), const V(1.135, .345, -.262), .028, sides: 12);
  for (final s in [-1.0, 1.0]) {
    final from = V(1.170, .268, s < 0 ? -.320 : .300);
    rack.of(Stuff.rubber).turned(from, V.right * s, const [(0, .024), (.006, .034), (.020, .026), (.032, .035), (.046, .027), (.060, .034), (.074, .025), (.088, .030), (.110, .012)], sides: 12, sharp: .2);
    rack.of(Stuff.steel).pipe([V(1.170, .268, .420 * s), V(1.225, .290, .640 * s)], .0095, sides: 7, smooth: false);
  }
  const wheelAt = V(.318, .880, -.370), down = V(.905, -.425, 0);
  final column = kit('column', away: const V(-.25, .95, -.55));
  column.of(Stuff.steel)
    ..cylinder(wheelAt + down * .02, wheelAt + down * .52, .014, cut: 0, sides: 10)
    ..cylinder(wheelAt + down * .52, const V(1.130, .350, -.262), .012, cut: 0, sides: 9);
  column.of(Stuff.dark)
    ..cylinder(wheelAt + down * .15, wheelAt + down * .33, .028, sides: 12)
    ..ball(wheelAt + down * .52, .024, sides: 10);
  final eps = kit('eps', away: const V(-.05, .80, -.55));
  eps.of(Stuff.alloy).cylinder(wheelAt + down * .330, wheelAt + down * .420, .046, sides: 16);
  eps.of(Stuff.dark)
    ..cylinder(wheelAt + down * .375 + const V(0, .010, .035), wheelAt + down * .375 + const V(.020, .030, .150), .034, sides: 16)
    ..box(wheelAt + down * .375 + const V(.022, .062, .110), const V(.070, .030, .080), cut: .006);
  final torque = kit('torque_sensor', away: const V(-.10, .85, -.60));
  torque.of(Stuff.blue)
    ..cylinder(wheelAt + down * .290, wheelAt + down * .328, .037, sides: 14)
    ..box(wheelAt + down * .310 + const V(.015, .040, 0), const V(.034, .024, .030), cut: .004);

  // ---- brakes: servo, cylinder with its tank, and the unit of the anti-lock system
  kit
    ..hub = const V(1.12, .70, 0)
    ..base = const V(.10, .75, 0)
    ..spread = 1.0;
  final booster = kit('booster');
  booster.of(Stuff.dark).turned(const V(.985, .725, -.370), V.front, const [(0, 0), (0, .070), (.012, .112), (.040, .124), (.070, .118), (.098, .070), (.106, .030), (.106, 0)], sides: 24, sharp: .7);
  final master = kit('master');
  master.of(Stuff.alloy)
    ..cylinder(const V(1.088, .725, -.370), const V(1.250, .725, -.370), .021, sides: 12)
    ..box(const V(1.100, .725, -.370), const V(.016, .060, .080), cut: .004);
  final tank = kit('brake_tank');
  tank.of(Stuff.lamp).box(const V(1.170, .790, -.370), const V(.130, .070, .072), cut: .014);
  tank.of(Stuff.dark).cylinder(const V(1.170, .824, -.370), const V(1.170, .846, -.370), .028, sides: 14);
  kit
    ..sensor('brake_press', const V(1.232, .706, -.370), const V(.35, -1, 0), size: .95)
    ..sensor('brake_level', const V(1.132, .778, -.334), const V(-.2, -.2, 1), size: .75);
  const unit = V(1.150, .600, .455);
  final abs = kit('abs');
  abs.of(Stuff.alloy).box(unit, const V(.100, .086, .092), cut: .006);
  for (var i = 0; i < 6; i++) {
    abs.of(Stuff.steel).cylinder(unit + V(-.033 + (i % 3) * .033, .042, -.022 + (i ~/ 3) * .040), unit + V(-.033 + (i % 3) * .033, .056, -.022 + (i ~/ 3) * .040), .009, sides: 6);
  }
  final absPump = kit('abs_pump');
  absPump.of(Stuff.dark).cylinder(unit + const V(0, .0, -.046), unit + const V(0, 0, -.128), .036, sides: 16);
  final absValves = kit('abs_valves');
  for (var i = 0; i < 8; i++) {
    final at = unit + V(-.030 + (i % 4) * .020, -.018 + (i ~/ 4) * .036, .046);
    absValves.of(Stuff.copper).cylinder(at, at + const V(0, 0, .022), .0088, cut: 0, sides: 8);
  }
  final absBox = kit('abs_ecu');
  absBox.of(Stuff.dark)
    ..box(unit + const V(0, -.002, .088), const V(.108, .094, .040), cut: .008)
    ..box(unit + const V(-.062, .006, .088), const V(.030, .060, .030), cut: .004);
  final lines = kit('brake_lines', away: const V(0, -.32, 0));
  void line(List<V> way) => lines.of(Stuff.steel).pipe(way, .0038, sides: 5);
  line([const V(1.215, .742, -.355), const V(1.10, .60, -.26), const V(1.035, .56, 0), const V(1.05, .66, .34), unit + const V(-.033, .056, -.022)]);
  line([const V(1.165, .742, -.350), const V(1.08, .58, -.24), const V(1.020, .54, 0), const V(1.03, .67, .36), unit + const V(0, .056, -.022)]);
  line([unit + const V(.033, .056, -.022), const V(1.26, .67, .50), const V(1.34, .54, .575), const V(1.28, .365, .675)]);
  line([unit + const V(.033, .056, .018), const V(1.24, .70, .42), const V(1.06, .50, .10), const V(1.06, .50, -.40), const V(1.30, .56, -.57), const V(1.28, .365, -.675)]);
  line([unit + const V(-.033, .056, .018), const V(1.03, .60, .52), const V(.96, .235, .52), const V(-.70, .220, .60), const V(-1.08, .33, .60), const V(-1.25, .365, .675)]);
  line([unit + const V(0, .056, .018), const V(1.00, .58, .50), const V(.93, .235, .48), const V(-.68, .220, .56), const V(-1.10, .265, .30), const V(-1.18, .275, -.42), const V(-1.25, .365, -.675)]);
}

/// The exhaust behind the engine, and the tank with its pump, lines and the canister for the vapour.
void underbody(Kit kit, {required bool twin}) {
  kit
    ..hub = const V(-.4, .20, 0)
    ..base = const V(0, -.38, 0)
    ..spread = .10;
  final mid = kit('exhaust_mid');
  mid.of(Stuff.copper)
    ..pipe(const [V(.84, .172, 0), V(.40, .172, 0), V(-.10, .172, 0)], .027, sides: 11, steps: 6)
    ..pipe(const [V(-.52, .172, 0), V(-.85, .185, 0), V(-1.06, .215, .02), V(-1.36, .220, .10), V(-1.62, .235, .14), V(-1.80, .270, .145), V(-1.91, .305, .150)], .025, sides: 10, steps: 20);
  final resonator = kit('resonator');
  resonator.of(Stuff.steel).turned(const V(-.08, .172, 0), const V(-1, 0, 0), const [(0, .028), (.020, .056), (.030, .060), (.410, .060), (.420, .056), (.440, .028)], sides: 18, sharp: .7);
  final muffler = kit('muffler', away: const V(-.40, -.34, .10));
  muffler.of(Stuff.steel).turned(const V(-1.925, .305, .130), V.right, const [(0, 0), (0, .070), (.010, .090), (.020, .094), (.400, .094), (.410, .090), (.420, .070), (.420, 0)], sides: 22, sharp: .7);
  final tail = kit('tailpipe', away: const V(-.55, -.34, .12));
  tail.of(Stuff.copper).pipe(const [V(-1.950, .285, .470), V(-2.060, .262, .490), V(-2.180, .250, .492), V(-2.300, .246, .492)], .025, sides: 11, steps: 10);
  tail.of(Stuff.steel).turned(const V(-2.215, .248, .492), const V(-1, 0, 0), const [(0, .027), (.004, .036), (.120, .040), (.122, .036), (.010, .032)], sides: 16, sharp: .5);
  final flap = kit('exhaust_flap', away: const V(-.50, -.30, .12));
  flap.of(Stuff.dark).cylinder(const V(-2.105, .285, .492), const V(-2.105, .340, .492), .026, sides: 14);
  flap.of(Stuff.gold).cylinder(const V(-2.105, .225, .492), const V(-2.105, .290, .492), .005, cut: 0, sides: 6);

  // ---- what cleans the exhaust of a diesel
  final dpf = kit('dpf', only: Extra.diesel);
  dpf.of(Stuff.gold).turned(const V(.80, .195, 0), const V(-1, 0, 0), const [(0, .028), (.045, .086), (.400, .086), (.445, .028)], sides: 22, sharp: .7);
  final hoses = kit('dpf_sensor', only: Extra.diesel);
  hoses.of(Stuff.blue)
    ..box(const V(.58, .350, .120), const V(.050, .034, .040), cut: .005)
    ..box(const V(.58, .376, .120), const V(.024, .020, .024), cut: .003);
  hoses.of(Stuff.dark)
    ..pipe(const [V(.570, .335, .120), V(.50, .30, .10), V(.42, .265, .045)], .006, sides: 6, steps: 6)
    ..pipe(const [V(.590, .335, .120), V(.67, .30, .10), V(.76, .245, .045)], .006, sides: 6, steps: 6);
  kit
    ..probe('pm_sensor', const V(.315, .196, 0), const V(-.2, 1, .5), only: Extra.diesel)
    ..probe('nox_1', const V(.835, .196, 0), const V(.1, .9, -.6), only: Extra.diesel, body: Stuff.blue)
    ..probe('nox_2', const V(-.62, .196, 0), const V(-.2, 1, .5), only: Extra.diesel, body: Stuff.blue)
    ..sensor('egt_2', const V(.77, .255, .03), const V(.1, 1, .4), body: Stuff.copper, only: Extra.diesel);
  final scr = kit('scr', only: Extra.diesel);
  scr.of(Stuff.gold).turned(const V(-.02, .185, 0), const V(-1, 0, 0), const [(0, .028), (.040, .078), (.420, .078), (.460, .028)], sides: 22, sharp: .7);
  final spray = kit.valve('def_injector', const V(.17, .200, 0), const V(.3, 1, 0), only: Extra.diesel, size: 1.1);
  final urea = kit('def_tank', only: Extra.diesel);
  urea.of(Stuff.blue).box(const V(-1.68, .330, -.340), const V(.260, .190, .260), cut: .03);
  kit.hose(spray, Stuff.dark, const [V(.185, .25, 0), V(.10, .30, -.12), V(-.60, .24, -.30), V(-1.20, .32, -.30), V(-1.56, .36, -.34)], .005, sides: 5);

  // ---- fuel
  final tank = kit('fuel_tank');
  tank.of(Stuff.dark)
    ..box(const V(-.910, .285, -.260), const V(.400, .150, .400), cut: .035)
    ..box(const V(-.910, .285, .260), const V(.400, .150, .400), cut: .035);
  if (!twin) tank.of(Stuff.dark).box(const V(-.910, .315, 0), const V(.380, .090, .300), cut: .02); // room for the shaft
  final pump = kit('fuel_pump');
  pump.of(Stuff.steel).cylinder(const V(-.900, .362, .260), const V(-.900, .372, .260), .066, sides: 20);
  pump.of(Stuff.dark)
    ..cylinder(const V(-.900, .216, .260), const V(-.900, .352, .260), .043, sides: 16)
    ..cylinder(const V(-.900, .370, .260), const V(-.900, .384, .260), .040, sides: 16)
    ..box(const V(-.920, .394, .240), const V(.030, .020, .024), cut: .004);
  pump.of(Stuff.steel).cylinder(const V(-.880, .384, .280), const V(-.850, .392, .300), .007, cut: 0, sides: 7);
  final level = kit('fuel_level', inside: true);
  level.of(Stuff.steel).pipe(const [V(-.900, .285, .215), V(-.885, .290, .120), V(-.870, .325, .060)], .0035, sides: 5, smooth: false);
  level.of(Stuff.amber).cylinder(const V(-.895, .328, .055), const V(-.845, .328, .055), .018, sides: 12);
  level.of(Stuff.blue).box(const V(-.900, .285, .218), const V(.028, .034, .012), cut: .003);
  kit.sensor('evap_sensor', const V(-.800, .358, -.180), V.up, size: 1.1);
  final fuelLine = kit('fuel_line');
  final fuel = twin
      ? const [V(-.852, .392, .300), V(-.62, .290, .400), V(-.40, .222, .440), V(.80, .222, .430), V(1.00, .42, .36), V(1.10, .62, .20), V(1.24, .70, .10)]
      : const [V(-.852, .392, .300), V(-.62, .290, .400), V(-.40, .222, .440), V(.80, .222, .430), V(1.00, .40, .30), V(1.08, .62, .04), V(1.30, .74, -.02), V(1.56, .77, -.01), V(1.700, .72, .030)];
  fuelLine.of(Stuff.amber).pipe(fuel, .0062, sides: 6);
  final filter = kit('fuel_filter');
  filter.of(Stuff.alloy).cylinder(const V(-.500, .232, .432), const V(-.340, .222, .440), .030, sides: 14);
  final flex = kit('flex_sensor');
  flex.of(Stuff.green).box(const V(.10, .226, .437), const V(.070, .036, .036), cut: .005);
  kit.ways['fuel'] = [fuel];
  final neck = kit('fuel_neck', away: const V(-.25, .10, -.50));
  neck.of(Stuff.dark).pipe(const [V(-1.600, .800, -.842), V(-1.560, .730, -.790), V(-1.420, .560, -.680), V(-1.240, .420, -.520), V(-1.080, .330, -.420)], .024, sides: 9, steps: 14);
  final cap = kit('fuel_cap', away: const V(-.25, .10, -.70));
  cap.of(Stuff.dark)
    ..cylinder(const V(-1.600, .800, -.838), const V(-1.602, .804, -.872), .036, sides: 16)
    ..box(const V(-1.602, .804, -.880), const V(.056, .012, .018), cut: .003);
  final canister = kit('canister');
  canister.of(Stuff.dark)
    ..box(const V(-1.690, .325, -.060), const V(.150, .130, .210), cut: .018)
    ..box(const V(-1.690, .398, -.060), const V(.120, .020, .170), cut: .004);
  kit
    ..valve('evap_vent', const V(-1.768, .325, -.110), const V(-1, 0, 0), size: 1.05)
    ..valve('evap_switch', const V(-1.612, .350, -.020), const V(1, .2, 0), size: .9);
  final vapour = kit('evap_line');
  final way = twin
      ? const [V(-1.64, .405, -.02), V(-1.40, .43, .10), V(-1.05, .41, .10), V(-.66, .30, .36), V(-.45, .230, .470), V(.82, .230, .460), V(1.02, .44, .40), V(1.10, .66, .28), V(1.22, .78, .10), V(1.34, .80, .04)]
      : const [V(-1.64, .405, -.02), V(-1.40, .43, .10), V(-1.05, .41, .10), V(-.66, .30, .36), V(-.45, .230, .470), V(.82, .230, .460), V(1.02, .44, .42), V(1.14, .74, .50), V(1.40, .82, .53), V(1.66, .80, .47), V(1.80, .70, .28), V(1.838, .668, .165)];
  vapour.of(Stuff.green).pipe(way, .0062, sides: 6);
  kit.ways['vapour'] = [way];

  // ---- a tank and a regulator for gas
  final gas = kit('gas_tank', only: Extra.gas);
  gas.of(Stuff.steel).turned(const V(-1.72, .640, -.460), V.right, const [(0, 0), (.004, .070), (.030, .125), (.070, .150), (.850, .150), (.890, .125), (.916, .070), (.920, 0)], sides: 24, sharp: .5);
  gas.of(Stuff.gold).cylinder(const V(-1.60, .720, 0), const V(-1.55, .760, 0), .024, sides: 12);
  final regulator = kit('gas_regulator', only: Extra.gas);
  regulator.of(Stuff.alloy)
    ..cylinder(const V(1.10, .560, -.080), const V(1.10, .560, -.020), .050, sides: 18)
    ..box(const V(1.10, .625, -.050), const V(.040, .040, .040), cut: .006);
  regulator.of(Stuff.amber).pipe(const [V(-1.56, .74, 0), V(-1.10, .42, -.40), V(-.60, .230, -.500), V(.85, .230, -.480), V(1.05, .46, -.20), V(1.10, .520, -.080)], .006, sides: 6);
}
