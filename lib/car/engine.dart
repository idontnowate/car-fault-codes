import 'dart:math' as math;

import 'kit.dart';
import 'model.dart';
import 'shape.dart';

const _crank = .043, _rod = .152, _deck = .225;

/// Everything that belongs to one row of cylinders. [from] and [to] are the ends of the cylinder head.
Iterable<void> _row(Kit kit, Bank b, double from, double to) sync* {
  final id = b.id, mid = (from + to) / 2, long = to - from;
  V at(double along, double high, double out) => b.at(along, high, out);

  // ---- cylinder head and its cover
  final head = kit('head_$id');
  head.of(Stuff.alloy)
    ..box(at(mid, .278, 0), V(long, .100, .200), axes: b.axes, cut: .012)
    ..box(at(mid, .322, 0), V(long, .024, .214), axes: b.axes, cut: .006);
  for (final (_, a, _) in b.cylinders) {
    head.of(Stuff.alloy).cylinder(at(a, .272, -.098), at(a, .268, -.112), .026, cut: 0, sides: 12);
    head.of(Stuff.alloy).cylinder(at(a, .285, .098), at(a, .290, .112), .027, cut: 0, sides: 12);
  }
  final cover = kit('cover_$id');
  cover.of(Stuff.dark)
    ..box(at(mid, .352, 0), V(long - .006, .040, .204), axes: b.axes, cut: .010)
    ..cylinder(at(from + .008, .366, .046), at(to - .008, .366, .046), .034, sides: 14)
    ..cylinder(at(from + .008, .366, -.046), at(to - .008, .366, -.046), .034, sides: 14);
  cover.of(Stuff.steel, .02).cylinder(at(from + .045, .392, .05), at(from + .045, .412, .05), .021, sides: 12); // oil filler
  yield null;

  // ---- camshafts, inside
  for (final (name, side, centre) in [('in', 1.0, 470.0), ('ex', -1.0, 250.0)]) {
    final line = at(0, .345, .045 * side), cam = kit('cam_${name}_$id', inside: true, motion: Spin(line, b.axis, .5));
    final tilt = b.up * -1 + b.side * (-.23 * side); // from the camshaft to the valves
    cam.of(Stuff.steel).cylinder(at(from + .01, .345, .045 * side), at(to + .02, .345, .045 * side), .011, cut: 0, sides: 10);
    for (final (n, a, fire) in b.cylinders) {
      final open = degrees(fire + centre), nose = tilt.unit.turned(b.axis, -open / 2);
      for (final d in [-.019, .019]) {
        final c = at(a + d, .345, .045 * side);
        cam.of(Stuff.steel)
          ..cylinder(c - b.axis * .007, c + b.axis * .007, .0165, cut: 0, sides: 12)
          ..cylinder(c + nose * .013 - b.axis * .0065, c + nose * .013 + b.axis * .0065, .0095, cut: 0, sides: 8);
      }
      // two valves for each cylinder on each side, moved together
      final way = tilt.unit, valve = kit('valve_${name}_$n', inside: true, motion: Push(way, open));
      for (final d in [-.019, .019]) {
        final foot = at(a + d, _deck + .004, .0195 * side), top = foot - way * .095;
        valve.of(name == 'in' ? Stuff.steel : Stuff.copper).turned(foot, way * -1, const [(0, 0), (0, .0165), (.003, .0165), (.012, .0045), (.095, .0035), (.095, 0)], sides: 10, sharp: .3);
        valve.of(Stuff.iron).cylinder(top + way * .004, top + way * .03, .0095, cut: 0, sides: 8);
      }
    }
    final gear = kit('phaser_${name}_$id', inside: true, motion: Spin(line, b.axis, .5));
    gear.of(Stuff.gold).gear(at(to + .034, .345, .045 * side), b.axis, .044, .012, 26);
    gear.of(Stuff.steel).cylinder(at(to + .036, .345, .045 * side), at(to + .056, .345, .045 * side), .034, sides: 16);
    kit.valve('vvt_${name}_$id', at(to - .035, .386, .072 * side), b.up + b.side * (.35 * side), size: .95);
    kit.sensor('cmp_${name}_$id', at(from + .018, .392, .046 * side), b.up, size: .95);
  }
  yield null;

  // ---- what belongs to each cylinder
  for (final (n, a, fire) in b.cylinders) {
    final coil = kit('coil_$n');
    coil.of(Stuff.dark, .02)
      ..box(at(a, .412, 0), const V(.034, .026, .056), axes: b.axes, cut: .006)
      ..box(at(a, .415, .036), const V(.020, .018, .022), axes: b.axes, cut: .003)
      ..cylinder(at(a, .400, 0), at(a, .330, 0), .0125, cut: 0, sides: 10);
    coil.of(Stuff.steel, .03).cylinder(at(a, .425, -.018), at(a, .430, -.018), .006, cut: 0, sides: 6);

    final plug = kit('plug_$n', inside: true);
    plug.of(Stuff.lamp).turned(at(a, .272, 0), b.up, const [(0, 0), (0, .0075), (.030, .0065), (.050, .005), (.050, 0)], sides: 10, sharp: .4);
    plug.of(Stuff.steel)
      ..cylinder(at(a, .262, 0), at(a, .274, 0), .0135, sides: 6)
      ..cylinder(at(a, .232, 0), at(a, .262, 0), .0085, cut: 0, sides: 10)
      ..pipe([at(a - .007, .234, 0), at(a - .007, .222, 0), at(a + .001, .220, 0)], .0014, sides: 5, steps: 5);

    final top = _deck - .003, pin = at(a, _deck - .030, 0);
    final piston = kit('piston_$n', inside: true, motion: Stroke(pin, b.axis, b.up, degrees(fire)));
    piston.of(Stuff.alloy).turned(at(a, top - .050, 0), b.up, const [(0, 0), (0, .0385), (.024, .0405), (.027, .0385), (.030, .0405), (.036, .0405), (.0375, .0385), (.040, .0405), (.048, .0405), (.050, .038), (.050, 0)], sides: 20, sharp: .8);
    final rod = kit('rod_$n', inside: true, motion: Stroke(pin, b.axis, b.up, degrees(fire), swings: true));
    rod.of(Stuff.steel)
      ..cylinder(at(a - .009, _deck - .030, 0), at(a + .009, _deck - .030, 0), .015, cut: 0, sides: 12)
      ..cylinder(at(a - .010, _deck - .030 - _rod, 0), at(a + .010, _deck - .030 - _rod, 0), .029, cut: 0, sides: 14)
      ..box(at(a, _deck - .030 - _rod / 2, 0), const V(.012, .110, .022), axes: b.axes, cut: .003);
    final liner = kit('cylinder_$n', inside: true);
    liner.of(Stuff.glass).turned(at(a, .075, 0), b.up, const [(0, .043), (.148, .043)], sides: 20);

    final spray = at(a, .335, .150), mouth = at(a, .290, .112);
    final injector = kit('injector_$n');
    injector.of(Stuff.steel)
      ..cylinder(mouth, V.mix(mouth, spray, .30), .0065, cut: 0, sides: 8)
      ..cylinder(V.mix(mouth, spray, .78), spray, .0075, cut: 0, sides: 8);
    injector.of(Stuff.green).cylinder(V.mix(mouth, spray, .28), V.mix(mouth, spray, .80), .0115, cut: 0, sides: 10);
    injector.of(Stuff.dark).box(V.mix(mouth, spray, .62) + b.axis * .014, const V(.020, .012, .012), axes: b.axes, cut: .002);

    // a diesel has a glow plug, and pipes of steel to the injectors
    final glow = kit('glow_$n', only: Extra.diesel);
    glow.of(Stuff.steel)
      ..cylinder(at(a - .022, .240, .080), at(a - .022, .315, .125), .0055, cut: 0, sides: 8)
      ..cylinder(at(a - .022, .295, .113), at(a - .022, .306, .1196), .0095, cut: 0, sides: 6);
    glow.of(Stuff.amber).cylinder(at(a - .022, .315, .125), at(a - .022, .335, .137), .006, cut: 0, sides: 8);
    yield null;
  }
  final rail = kit('rail_$id');
  rail.of(Stuff.steel).cylinder(at(from + .02, .345, .156), at(to - .015, .345, .156), .0115, sides: 10);
  kit.sensor('rail_sensor_$id', at(to - .012, .345, .156), b.axis, size: .9);
  kit.valve('regulator_$id', at(from + .022, .345, .156), b.axis * -1, size: .75);
}

/// The crankshaft with its counterweights, and the wheel its sensor counts the teeth of.
void _crankshaft(Kit kit, List<Bank> banks, double from, double to) {
  final b = banks.first, axis = b.axis, p = kit('crankshaft', inside: true, motion: Spin(b.root, axis));
  V on(double along) => b.root + axis * along;
  p.of(Stuff.steel).cylinder(on(from), on(to + .035), .023, sides: 14);
  for (final bank in banks) {
    for (final (_, a, fire) in bank.cylinders) {
      final pin = bank.up.turned(axis, -degrees(fire));
      p.of(Stuff.steel).cylinder(on(a - .016) + pin * _crank, on(a + .016) + pin * _crank, .021, cut: 0, sides: 12);
      for (final s in [-1, 1]) {
        p.of(Stuff.iron)
          ..cylinder(on(a + s * .016) - pin * .012, on(a + s * .027) - pin * .012, .050, cut: .002, sides: 16)
          ..cylinder(on(a + s * .016) + pin * .034, on(a + s * .027) + pin * .034, .032, cut: .002, sides: 12);
      }
    }
  }
}

/// The chain between crankshaft and camshafts, and the pump for the oil.
void _timing(Kit kit, List<Bank> banks, double at) {
  final b = banks.first, axis = b.axis, plane = b.root + axis * at;
  final chain = kit('timing', inside: true);
  chain.of(Stuff.steel).gear(plane, axis, .026, .012, 16, deep: .16);
  for (final bank in banks) {
    chain.of(Stuff.steel).belt([(plane, .024), (bank.at(at, .345, .045), .044), (bank.at(at, .345, -.045), .044)], axis, .009, .007);
    chain.of(Stuff.dark).pipe([bank.at(at, .07, .046), bank.at(at, .19, .078), bank.at(at, .30, .094)], .0055, sides: 6, steps: 8); // guide
  }
  final pump = kit('oil_pump', inside: true);
  pump.of(Stuff.gold)
    ..cylinder(plane - V.up * .098 - axis * .045, plane - V.up * .098 - axis * .010, .030, sides: 16)
    ..cylinder(plane - V.up * .098 - axis * .045, plane - V.up * .150 - axis * .060, .011, cut: 0, sides: 8);
  pump.of(Stuff.steel).belt([(plane - axis * .012, .020), (plane - V.up * .098 - axis * .012, .017)], axis, .007, .005);
}

/// Four cylinders in a row across the car, like most cars with front wheel drive.
Iterable<void> inlineEngine(Kit kit) sync* {
  const root = V(1.56, .345, 0);
  kit
    ..hub = const V(1.56, .52, .20)
    ..base = const V(.75, .62, 0)
    ..spread = 1.25;
  final b = Bank(1, root, V.right, V.up, V.front, const [(1, .372, 0), (2, .276, 540), (3, .180, 180), (4, .084, 360)]);
  yield* _row(kit, b, .030, .426);
  _crankshaft(kit, [b], .0, .43);
  yield null;
  _timing(kit, [b], .444);
  yield null;

  // ---- block, oil pan and the cover at the end
  final block = kit('block');
  block.of(Stuff.iron)
    ..box(b.at(.228, .146, 0), const V(.396, .158, .166), axes: b.axes, cut: .012)
    ..box(b.at(.228, .012, 0), const V(.396, .125, .214), axes: b.axes, cut: .016);
  for (final (_, a, _) in b.cylinders) {
    block.of(Stuff.iron)
      ..cylinder(b.at(a, .150, -.080), b.at(a, .150, -.0875), .019, sides: 12)
      ..cylinder(b.at(a, .150, .080), b.at(a, .150, .0875), .019, sides: 12);
  }
  for (final a in [.036, .132, .228, .324, .420]) {
    block.of(Stuff.iron, .02)
      ..box(b.at(a, .135, .086), const V(.012, .14, .012), axes: b.axes)
      ..box(b.at(a, .135, -.086), const V(.012, .14, .012), axes: b.axes);
  }
  final pan = kit('oil_pan');
  pan.of(Stuff.dark)
    ..box(b.at(.228, -.062, 0), const V(.392, .026, .218), axes: b.axes, cut: .008)
    ..box(b.at(.200, -.104, .006), const V(.300, .072, .176), axes: b.axes, cut: .020);
  pan.of(Stuff.steel).cylinder(b.at(.10, -.125, -.075), b.at(.10, -.125, -.094), .011, sides: 6);
  final cover = kit('timing_cover');
  cover.of(Stuff.alloy)
    ..box(b.at(.447, .175, 0), const V(.040, .410, .196), axes: b.axes, cut: .012)
    ..box(b.at(.447, -.005, 0), const V(.040, .120, .224), axes: b.axes, cut: .012);

  _drive(kit, root, V.right, .426, alternator: const V(1.748, .462, 0), compressor: const V(1.735, .282, 0), water: const V(1.612, .500, 0), idler: const V(1.655, .395, 0));
  kit['water_pump'].of(Stuff.alloy).pipe(const [V(1.632, .500, .450), V(1.667, .488, .430), V(1.687, .450, .400)], .017, sides: 9);
  yield null;

  // ---- intake, from the box with the filter to the cylinders
  final intake = kit('intake');
  const plenum = V(1.786, .572, 0);
  intake.of(Stuff.dark).cylinder(plenum + const V(0, 0, .072), plenum + const V(0, 0, .415), .043, cut: .016, sides: 16);
  for (final (_, a, _) in b.cylinders) {
    intake.of(Stuff.dark).pipe([b.at(a, .290, .112), b.at(a, .300, .150), b.at(a, .345, .205), b.at(a, .330, .252), b.at(a, .262, .262)], .0225, sides: 10, steps: 12);
    intake.of(Stuff.dark).box(b.at(a, .290, .112), const V(.074, .060, .012), axes: b.axes, cut: .004);
  }
  final flap = kit('intake_flap');
  flap.of(Stuff.dark).cylinder(const V(1.800, .665, .418), const V(1.800, .665, .458), .026, sides: 14);
  flap.of(Stuff.steel).cylinder(const V(1.775, .690, .06), const V(1.775, .690, .452), .005, cut: 0, sides: 7);
  _throttle(kit, plenum + const V(0, 0, .070), const V(0, 0, -1), V.front);
  kit.sensor('map', plenum + const V(-.014, .040, .250), const V(-.25, 1, 0), size: 1.05);
  final duct = kit('duct');
  final air = [const V(1.786, .572, -.006), const V(1.786, .582, -.065), const V(1.780, .650, -.135), const V(1.768, .700, -.200), const V(1.762, .708, -.292)];
  duct.of(Stuff.rubber).pipe(air, .037, sides: 12, steps: 26, radius: (t) => t > .22 && t < .62 ? 1 + .09 * math.cos(t * 26 * math.pi) : 1);
  _maf(kit, const V(1.764, .707, -.248), const V(0, 0, 1));
  kit.sensor('iat', const V(1.784, .690, -.130), const V(0, 1, .25), size: .95);
  kit.ways['air'] = [
    [const V(2.06, .74, -.34), const V(1.90, .73, -.36), const V(1.75, .70, -.38), ...air.reversed, plenum + const V(0, 0, .09), plenum + const V(0, 0, .40)],
    for (final (_, a, _) in b.cylinders) [plenum + V(0, 0, a), b.at(a, .345, .205), b.at(a, .285, .10), b.at(a, .235, .02)],
  ];
  yield null;

  // ---- on the engine: sensors, valves, filter, starter
  final knock = kit('knock_1');
  _knock(knock, const V(1.650, .478, .228), V.front);
  _oilFilter(kit, const V(1.660, .372, .145), const V(1, -.32, 0));
  kit.sensor('oil_sensor', const V(1.664, .420, .075), const V(1, .15, 0), body: Stuff.green);
  kit.sensor('oil_level', const V(1.648, .245, .30), const V(1, -.2, 0), body: Stuff.dark);
  kit.sensor('ckp', const V(1.662, .288, .452), const V(1, -.55, .3));
  final housing = kit('thermostat');
  housing.of(Stuff.alloy)
    ..cylinder(const V(1.622, .585, .032), const V(1.622, .585, -.018), .031, sides: 14)
    ..cylinder(const V(1.622, .585, -.010), const V(1.668, .560, -.058), .021, sides: 12);
  final outlet = kit('water_outlet');
  outlet.of(Stuff.alloy)
    ..cylinder(const V(1.550, .640, .032), const V(1.550, .640, -.022), .028, sides: 14)
    ..cylinder(const V(1.550, .640, -.014), const V(1.592, .662, -.062), .020, sides: 12);
  kit.sensor('ect', const V(1.532, .655, -.018), const V(-.45, .35, -1));
  final pcv = kit('pcv');
  pcv.of(Stuff.dark)
    ..cylinder(b.at(.120, .392, .062), b.at(.120, .424, .070), .012, sides: 10)
    ..pipe([b.at(.120, .418, .068), b.at(.115, .436, .100), b.at(.108, .410, .185), b.at(.105, .290, .215)], .0085, sides: 7, steps: 12);
  kit.valve('purge', const V(1.835, .622, .150), const V(.35, 1, 0), size: 1.05);
  final purge = kit('purge_hose');
  purge.of(Stuff.dark).pipe(const [V(1.832, .612, .150), V(1.822, .590, .130), V(1.80, .60, .10)], .007, sides: 7, steps: 6);
  _egr(kit, const V(1.505, .705, -.030), const V(1.418, .600, .050), const V(1.772, .612, .070));
  _starter(kit, const V(1.700, .388, .005), const V(0, 0, -1));
  kit.valve('oil_control', const V(1.655, .520, .395), const V(1, .4, 0), size: .8); // pressure of the oil, on newer engines
  _pumpHigh(kit, const V(1.515, .742, .108), V.up);
  yield null;

  // ---- exhaust side
  final manifold = kit('exhaust_1');
  for (final (_, a, _) in b.cylinders) {
    manifold.of(Stuff.copper).pipe([b.at(a, .268, -.112), b.at(a, .258, -.150), V(1.362, .545, .228 + (a - .228) * .62), V(1.335, .480, .228 + (a - .228) * .22)], .0195, sides: 9, steps: 11);
    manifold.of(Stuff.copper).box(b.at(a, .268, -.113), const V(.070, .056, .010), axes: b.axes, cut: .004);
  }
  _cat(kit, 'cat_1', const V(1.334, .470, .228), const V(1.300, .275, .205), .056);
  kit.probe('o2_1_1', const V(1.318, .468, .200), const V(-.72, .42, -.40));
  kit.probe('o2_1_2', const V(1.262, .232, .175), const V(-.80, .55, -.35));
  kit.sensor('egt', const V(1.352, .505, .262), const V(-.4, .55, .8), body: Stuff.copper);
  final pipe = kit('exhaust_pipe');
  final gas = const [V(1.299, .285, .204), V(1.285, .225, .190), V(1.200, .178, .120), V(1.06, .168, .040), V(.84, .172, .0)];
  pipe.of(Stuff.copper).pipe(gas, .027, sides: 11);
  kit.ways['exhaust'] = [
    for (final (_, a, _) in b.cylinders) [b.at(a, .235, -.02), b.at(a, .262, -.12), V(1.362, .545, .228 + (a - .228) * .62), const V(1.334, .470, .228)],
    [const V(1.334, .470, .228), ...gas, const V(.4, .172, 0), const V(-.5, .172, 0), const V(-1.05, .23, 0), const V(-1.55, .24, .14), const V(-1.92, .30, .30), const V(-2.32, .25, .47)],
  ];
  _turbo(kit, const V(1.338, .512, .150));

  // ---- it hangs in the car on three mounts
  _mount(kit, 'mount_r', const V(1.565, .640, .520), V.right);
  _mount(kit, 'mount_l', const V(1.500, .500, -.470), const V(0, 0, -1));
}

/// Belt, pulleys and what they turn. The places have no distance along [axis] yet; the engine ends at [to].
void _drive(Kit kit, V root, V axis, double to, {required V alternator, required V compressor, required V water, required V idler}) {
  V on(V at, double along) => at + axis * (to + along);
  final belt = kit('belt');
  belt.of(Stuff.rubber).belt([(on(root, .064), .070), (on(alternator, .064), .030), (on(compressor, .064), .050), (on(water, .064), .044)], axis, .022, .007);
  void pulley(String id, V at, double r, [double speed = 1]) {
    final p = kit(id, motion: Spin(at, axis, speed));
    p.of(Stuff.dark).turned(on(at, .050), axis, [(0, .012), (0, r), (.026, r), (.026, r * .78), (.014, r * .70), (.014, .016), (.026, .014), (.026, 0)], sides: 22, sharp: .5);
  }

  pulley('crank_pulley', root, .068);
  pulley('water_pulley', water, .042, 1.5);
  pulley('alternator_pulley', alternator, .028, 2.4);
  pulley('compressor_pulley', compressor, .048, 1.4);
  final tension = kit('tensioner');
  tension.of(Stuff.dark).cylinder(on(idler, .052), on(idler, .076), .026, sides: 16);
  tension.of(Stuff.alloy).cylinder(on(idler, .044), on(idler, .052), .030, sides: 14);
  final pump = kit('water_pump');
  pump.of(Stuff.alloy).cylinder(on(water, .014), on(water, .048), .040, r2: .024, sides: 16);
  _alternator(kit, on(alternator, -.111), axis);
  _compressor(kit, on(compressor, -.146), axis);
  final ring = kit('reluctor', motion: Spin(root, axis));
  ring.of(Stuff.steel).gear(on(root, .044), axis, .075, .005, 30, deep: .09);
}

void _alternator(Kit kit, V a, V axis) {
  final p = kit('alternator'), b = a + axis * .125;
  p.of(Stuff.alloy)
    ..cylinder(a, a + axis * .048, .056, cut: .012, sides: 20)
    ..cylinder(a + axis * .074, b, .056, cut: .012, sides: 20)
    ..cylinder(a + axis * .06 + V.up * .058, a + axis * .115 + V.up * .058, .012, sides: 8)
    ..cylinder(a + axis * .06 - V.up * .058, a + axis * .115 - V.up * .058, .012, sides: 8);
  p.of(Stuff.copper).cylinder(a + axis * .046, a + axis * .076, .049, cut: 0, sides: 20);
  p.of(Stuff.dark).cylinder(a - axis * .012, a + axis * .006, .043, sides: 16);
  p.of(Stuff.steel).cylinder(b, b + axis * .035, .010, cut: 0, sides: 8);
}

void _compressor(Kit kit, V a, V axis) {
  final p = kit('compressor');
  p.of(Stuff.alloy)
    ..cylinder(a, a + axis * .060, .052, cut: .010, sides: 20)
    ..cylinder(a + axis * .064, a + axis * .150, .052, cut: .010, sides: 20)
    ..cylinder(a + axis * .056, a + axis * .068, .056, cut: .002, sides: 20)
    ..cylinder(a + axis * .035 + V.up * .045, a + axis * .035 + V.up * .072, .012, sides: 8);
  p.of(Stuff.steel).cylinder(a + axis * .150, a + axis * .200, .014, cut: 0, sides: 8);
  final clutch = kit('ac_clutch');
  clutch.of(Stuff.steel).cylinder(a + axis * .222, a + axis * .230, .036, sides: 18);
  final valve = kit.valve('ac_valve', a + const V(0, .02, 0) - axis * .004, axis * -1, size: .7);
  valve.away = p.away;
}

void _throttle(Kit kit, V at, V out, V side) {
  final up = side.cross(out).unit, u = up.y < 0 ? up * -1 : up;
  final p = kit('throttle');
  p.of(Stuff.alloy)
    ..turned(at, out, const [(0, .034), (0, .046), (.008, .046), (.010, .040), (.058, .040), (.060, .046), (.068, .046), (.068, .034), (0, .034)], sides: 20, sharp: .5)
    ..box(at + out * .034 + side * .046, const V(.052, .062, .040), axes: (out, u, side), cut: .008);
  final plate = kit('throttle_plate', inside: true);
  plate.of(Stuff.gold).cylinder(at + out * .034 - (out + u * .6).unit * .0012, at + out * .034 + (out + u * .6).unit * .0012, .033, cut: 0, sides: 18);
  final motor = kit('throttle_motor');
  motor.of(Stuff.dark)
    ..cylinder(at + out * .034 + side * .048 - u * .070, at + out * .034 + side * .048 - u * .018, .019, sides: 12)
    ..box(at + out * .034 + side * .072, const V(.050, .070, .018), axes: (out, u, side), cut: .005);
  final tps = kit('tps');
  tps.of(Stuff.blue)
    ..cylinder(at + out * .034 - side * .038, at + out * .034 - side * .056, .021, sides: 14)
    ..box(at + out * .034 - side * .050 + u * .026, const V(.020, .022, .015), axes: (out, u, side), cut: .003);
  final idle = kit('idle_valve');
  idle.of(Stuff.dark)
    ..cylinder(at + out * .020 + u * .040, at + out * .020 + u * .056, .012, sides: 10)
    ..cylinder(at + out * .008 + u * .062, at + out * .062 + u * .062, .015, sides: 12);
}

void _maf(Kit kit, V at, V axis) {
  final p = kit('maf');
  p.of(Stuff.dark).turned(at - axis * .030, axis, const [(0, .034), (0, .043), (.007, .043), (.009, .039), (.051, .039), (.053, .043), (.060, .043), (.060, .034), (0, .034)], sides: 20, sharp: .5);
  p.of(Stuff.blue)
    ..box(at + V.up * .046, const V(.040, .016, .032), axes: (V.front, V.up, V.right), cut: .004)
    ..box(at + V.up * .056 + V.front * .012, const V(.026, .018, .020), cut: .003);
  p.of(Stuff.gold).box(at + V.up * .012, const V(.010, .050, .014), cut: .002);
}

void _knock(Piece p, V at, V out) {
  p.of(Stuff.dark).cylinder(at, at + out * .018, .0185, cut: .004, sides: 14);
  p.of(Stuff.steel).cylinder(at + out * .016, at + out * .028, .009, sides: 6);
  p.of(Stuff.blue).box(at + out * .010 + V.up * .026, const V(.018, .026, .018), cut: .004);
}

void _oilFilter(Kit kit, V at, V out) {
  final d = out.unit, p = kit('oil_filter');
  p.of(Stuff.alloy).cylinder(at - d * .015, at + d * .010, .040, sides: 16);
  p.of(Stuff.blue).turned(at + d * .010, d, const [(0, .036), (.055, .036), (.066, .031), (.072, .018), (.072, 0)], sides: 18, sharp: .5);
}

void _starter(Kit kit, V at, V way) {
  final p = kit('starter');
  p.of(Stuff.iron).cylinder(at + way * .060, at + way * .190, .036, sides: 16);
  p.of(Stuff.alloy).cylinder(at, at + way * .064, .034, r2: .038, sides: 16);
  p.of(Stuff.steel).cylinder(at + way * .040 + V.up * .052, at + way * .130 + V.up * .052, .021, sides: 12);
  p.of(Stuff.copper)
    ..cylinder(at + way * .130 + V.up * .058, at + way * .142 + V.up * .058, .005, cut: 0, sides: 6)
    ..cylinder(at + way * .130 + V.up * .044, at + way * .142 + V.up * .044, .005, cut: 0, sides: 6);
}

void _egr(Kit kit, V at, V from, V to) {
  final p = kit('egr');
  p.of(Stuff.alloy)
    ..cylinder(at - V.up * .028, at + V.up * .014, .027, sides: 14)
    ..box(at - V.up * .012, const V(.074, .022, .046), cut: .005);
  p.of(Stuff.dark)
    ..cylinder(at + V.up * .014, at + V.up * .060, .024, sides: 14)
    ..box(at + V.up * .050 + const V(.0, 0, -.026), const V(.024, .018, .020), cut: .003);
  final pipe = kit('egr_pipe');
  pipe.of(Stuff.copper)
    ..pipe([from, V.mix(from, at, .5) + const V(-.012, -.004, -.018), at + const V(-.036, -.012, 0)], .0105, sides: 8, steps: 12)
    ..pipe([at + const V(.036, -.012, 0), at + const V(.10, .012, -.018), V.mix(at, to, .72) + const V(0, .020, -.018), to], .0105, sides: 8, steps: 16);
  kit.sensor('egr_temp', at + const V(-.045, -.020, -.004), const V(-.5, .6, -.6), size: .8, body: Stuff.copper);
  final cooler = kit('egr_cooler', only: Extra.diesel);
  cooler.of(Stuff.steel).cylinder(V.mix(from, at, .15) + const V(-.03, 0, -.03), V.mix(from, at, .95) + const V(-.05, .0, -.045), .026, sides: 12);
}

void _cat(Kit kit, String id, V a, V b, double r) {
  final l = (b - a).length, p = kit(id);
  p.of(Stuff.gold).turned(a, b - a, [(0, 0), (0, .028), (.014, .030), (.045, r), (l - .045, r), (l - .014, .030), (l, .028), (l, 0)], sides: 20, sharp: .7);
  final d = (b - a).unit;
  p.of(Stuff.steel, .01)
    ..cylinder(a + d * .050, a + d * .058, r + .003, cut: 0, sides: 20)
    ..cylinder(b - d * .058, b - d * .050, r + .003, cut: 0, sides: 20);
}

void _pumpHigh(Kit kit, V at, V up) {
  final p = kit('hp_pump', only: Extra.diesel);
  p.of(Stuff.alloy)
    ..cylinder(at, at + up * .030, .032, sides: 14)
    ..cylinder(at + up * .030, at + up * .062, .026, sides: 14)
    ..cylinder(at + up * .045, at + up * .045 + V.front * .050, .010, cut: 0, sides: 8);
  p.of(Stuff.dark).box(at + up * .046 - V.front * .034, const V(.026, .020, .022), cut: .004);
}

/// A turbocharger: the hot snail in the exhaust and the cold one in the intake, on one shaft.
void _turbo(Kit kit, V at) {
  final p = kit('turbo', only: Extra.turbo);
  void snail(V c, Stuff stuff, double s, V out) {
    final way = [for (var i = 0; i <= 16; i++) c + V(math.cos(i / 16 * 5.6 + 1.2), math.sin(i / 16 * 5.6 + 1.2), 0) * (.038 + .012 * i / 16)];
    p.of(stuff)
      ..pipe(way, .026, sides: 9, smooth: false, radius: (t) => .55 + .45 * t)
      ..cylinder(c - const V(0, 0, .018), c + const V(0, 0, .018), .036, sides: 16)
      ..cylinder(c, c + V(0, 0, .055 * s), .026, sides: 14)
      ..cylinder(way.last, way.last + out * .05, .024, sides: 12);
  }

  snail(at + const V(0, 0, .040), Stuff.copper, 1, const V(0, -1, 0));
  snail(at - const V(0, 0, .048), Stuff.alloy, -1, const V(.4, .9, 0));
  p.of(Stuff.iron).cylinder(at + const V(0, 0, -.030), at + const V(0, 0, .022), .030, sides: 14);
  final gate = kit('wastegate', only: Extra.turbo);
  gate.of(Stuff.steel)
    ..cylinder(at + const V(-.03, .075, -.10), at + const V(-.03, .075, -.055), .030, sides: 16)
    ..cylinder(at + const V(-.03, .075, -.055), at + const V(-.035, .055, .060), .004, cut: 0, sides: 6);
  kit.sensor('turbo_speed', at + const V(-.035, .030, -.050), const V(-1, .5, 0), only: Extra.turbo, size: .85);
  final cooler = kit('intercooler', only: Extra.turbo, away: const V(.95, -.05, 0));
  cooler.of(Stuff.alloy)
    ..box(const V(2.050, .315, 0), const V(.045, .110, .46), cut: .006)
    ..cylinder(const V(2.050, .262, .245), const V(2.050, .368, .245), .026, sides: 12)
    ..cylinder(const V(2.050, .262, -.245), const V(2.050, .368, -.245), .026, sides: 12);
  for (var i = 0; i < 7; i++) {
    cooler.of(Stuff.dark, .04).box(V(2.075, .272 + i * .0143, 0), const V(.004, .004, .45), cut: .001);
  }
  final pipes = kit('turbo_pipe', only: Extra.turbo);
  pipes.of(Stuff.blue)
    ..pipe([at + const V(.045, .06, -.048), const V(1.44, .60, -.10), const V(1.62, .47, -.36), const V(1.85, .36, -.40), const V(2.02, .32, -.29), const V(2.050, .315, -.255)], .022, sides: 9)
    ..pipe(const [V(2.050, .315, .255), V(1.98, .33, .40), V(1.86, .44, .46), V(1.86, .56, .40), V(1.845, .575, .20), V(1.80, .575, .02)], .022, sides: 9);
  kit.sensor('boost_sensor', const V(1.862, .575, .420), const V(.3, 1, .2), only: Extra.turbo);
  kit.sensor('cac_temp', const V(1.945, .368, .425), const V(0, 1, .4), only: Extra.turbo);
}

void _mount(Kit kit, String id, V at, V out) {
  final p = kit(id);
  p.of(Stuff.rubber).cylinder(at - V.front * .034, at + V.front * .034, .034, sides: 14);
  p.of(Stuff.steel).cylinder(at - V.front * .046, at + V.front * .046, .010, cut: 0, sides: 8);
  p.of(Stuff.iron)
    ..box(at - out * .040, const V(.050, .040, .060), cut: .006)
    ..box(at + out * .034 - V.up * .020, const V(.090, .030, .040), cut: .006);
}

/// Two rows of cylinders in a V along the car, with [each] cylinders in a row. The odd numbers are on the left.
Iterable<void> vEngine(Kit kit, int each) sync* {
  const root = V(0, .345, 0);
  final lean = each == 3 ? math.pi / 6 : math.pi / 4, c = math.cos(lean), s = math.sin(lean);
  // the order of firing, and the angle between two cylinders
  final (order, step) = switch (each) {
    3 => (const [1, 2, 3, 4, 5, 6], 120.0),
    4 => (const [1, 8, 4, 3, 6, 5, 7, 2], 90.0),
    _ => (const [1, 12, 5, 8, 3, 10, 6, 7, 2, 11, 4, 9], 60.0),
  };
  double fire(int n) => order.indexOf(n) * step;
  final left = Bank(1, root, V.front, V(0, c, -s), V(0, s, c), [for (var i = 0; i < each; i++) (2 * i + 1, 1.690 - i * .100, fire(2 * i + 1))]);
  final right = Bank(2, root, V.front, V(0, c, s), V(0, s, -c), [for (var i = 0; i < each; i++) (2 * i + 2, 1.672 - i * .100, fire(2 * i + 2))]);
  final banks = [left, right], back = 1.690 - (each - 1) * .100 - .072;
  const to = 1.742;
  final mid = (back + to) / 2, long = to - back;
  kit
    ..hub = V(mid, .50, 0)
    ..base = const V(.45, .62, 0)
    ..spread = 1.25;
  for (final b in banks) {
    yield* _row(kit, b, back, to);
  }
  _crankshaft(kit, banks, back - .03, to);
  yield null;
  _timing(kit, banks, to + .018);
  yield null;

  // ---- block, oil pan and the cover at the front
  final block = kit('block');
  block.of(Stuff.iron).box(V(mid, .352, 0), V(long, .135, .250), cut: .016);
  for (final b in banks) {
    block.of(Stuff.iron).box(b.at(mid, .146, 0), V(long, .158, .162), axes: b.axes, cut: .012);
    for (final (_, a, _) in b.cylinders) {
      block.of(Stuff.iron, .02).cylinder(b.at(a, .140, -.080), b.at(a, .140, -.0865), .019, sides: 12);
    }
  }
  final pan = kit('oil_pan');
  pan.of(Stuff.dark)
    ..box(V(mid, .280, 0), V(long, .026, .262), cut: .008)
    ..box(V(mid - .02, .236, 0), V(long * .78, .074, .200), cut: .020);
  final cover = kit('timing_cover');
  V rim(Bank b, double high, double out) => b.at(to + .021, high, out);
  cover.of(Stuff.alloy).plate([
    V(to + .021, .270, .115), rim(right, .05, -.115), rim(right, .385, -.105), rim(right, .392, .098), rim(right, each == 3 ? .245 : .175, .098), //
    rim(left, each == 3 ? .245 : .175, .098), rim(left, .392, .098), rim(left, .385, -.105), rim(left, .05, -.115), V(to + .021, .270, -.115),
  ], const V(.040, 0, 0));
  _drive(kit, root, V.front, to, alternator: V(0, each == 3 ? .430 : .400, -.232), compressor: const V(0, .290, .225), water: const V(0, .505, 0), idler: const V(0, .440, .105));
  yield null;

  // ---- intake on top, with the throttle at the front
  final high = each == 3 ? .815 : .800, front = to - .055;
  final intake = kit('intake');
  intake.of(Stuff.dark).cylinder(V(back + .015, high, 0), V(front, high, 0), .054, cut: .02, sides: 18);
  for (final b in banks) {
    final z = b.id == 1 ? 1.0 : -1.0;
    for (final (_, a, _) in b.cylinders) {
      final port = b.at(a, .290, .112);
      intake.of(Stuff.dark).pipe([port, port + b.side * .040, V(a, high - .070, port.z + .062 * z), V(a, high - .010, .040 * z)], .0215, sides: 10, steps: 9);
    }
  }
  final flap = kit('intake_flap');
  flap.of(Stuff.dark).cylinder(V(back - .005, high - .03, .030), V(back - .040, high - .03, .030), .026, sides: 14);
  _throttle(kit, V(front - .002, high, 0), V.front, V.right);
  kit.sensor('map', V(mid + .02, high + .050, 0), V.up, size: 1.05);
  final air = [V(front + .066, high, 0), V(front + .090, high, -.022), V(front + .098, high - .010, -.090), V(front + .085, high - .050, -.180), const V(1.762, .725, -.292)];
  final duct = kit('duct');
  duct.of(Stuff.rubber).pipe(air, .036, sides: 12, steps: 22, radius: (t) => t > .22 && t < .62 ? 1 + .09 * math.cos(t * 22 * math.pi) : 1);
  _maf(kit, V.mix(air[3], air[4], .55), (air[3] - air[4]).unit);
  kit.sensor('iat', V(front + .098, high + .024, -.110), const V(0, 1, .25), size: .95);
  kit.ways['air'] = [
    [const V(2.06, .74, -.34), const V(1.90, .73, -.36), const V(1.75, .70, -.38), ...air.reversed, V(front - .02, high, 0), V(back + .04, high, 0)],
    for (final b in banks)
      for (final (_, a, _) in b.cylinders) [V(a, high, 0), b.at(a, .330, .150), b.at(a, .285, .10), b.at(a, .235, .02)],
  ];
  yield null;

  // ---- on the engine: sensors, valves, filter, starter
  for (final b in banks) {
    _knock(kit('knock_${b.id}'), b.at(mid, .120, -.082), b.side * -1);
  }
  _oilFilter(kit, V(to - .100, .262, -.128), const V(0, -.45, -1));
  kit
    ..sensor('oil_sensor', V(to - .030, .300, -.128), const V(.1, .2, -1), body: Stuff.green)
    ..sensor('oil_level', V(back + .10, .236, .100), const V(0, -.2, 1), body: Stuff.dark)
    ..sensor('ckp', V(to + .046, .288, .092), const V(.25, -.4, 1));
  final outlet = kit('water_outlet');
  outlet.of(Stuff.alloy)
    ..cylinder(V(to - .02, .625, .055), V(to + .035, .632, .058), .026, sides: 14)
    ..cylinder(V(to + .030, .632, .058), V(to + .060, .640, .062), .020, sides: 12);
  kit.sensor('ect', V(to + .012, .650, .050), const V(.1, 1, -.35));
  final housing = kit('thermostat');
  housing.of(Stuff.alloy)
    ..cylinder(V(to + .030, .428, -.072), V(to + .056, .428, -.076), .030, sides: 14)
    ..cylinder(V(to + .050, .428, -.076), V(to + .074, .424, -.082), .020, sides: 12);
  final pcv = kit('pcv');
  final (breath, plenum) = (right.at(back + .08, .392, .030), V(back + .09, high + .030, .038));
  pcv.of(Stuff.dark)
    ..cylinder(breath, breath + V.up * .032, .012, sides: 10)
    ..pipe([breath + V.up * .026, breath + V.up * .050 + const V(0, 0, -.03), V(back + .085, high + .055, .090), plenum], .0085, sides: 7, steps: 10);
  kit.valve('purge', V(back + .130, high + .052, .010), V.up, size: 1.05);
  _egr(kit, V(back - .040, .705, .020), V(back + .020, .470, each == 3 ? .235 : .270), V(back + .020, high - .012, .010));
  _starter(kit, V(back - .010, .262, .165), V.front);
  kit.valve('oil_control', V(to - .05, .345, .130), const V(.1, .2, 1), size: .8);
  _pumpHigh(kit, left.at(back + .03, .40, .0), left.up);
  yield null;

  // ---- exhaust on both sides
  final mid1 = kit('exhaust_pipe'), gas = <List<V>>[];
  for (final b in banks) {
    final z = b.id == 1 ? -1.0 : 1.0, manifold = kit('exhaust_${b.id}');
    final far = b.at(0, .268, -.150).z.abs() + .030, low = b.at(0, .268, -.150).y - .055, end = V(back - .045, low - .020, far * z);
    for (final (_, a, _) in b.cylinders) {
      manifold.of(Stuff.copper)
        ..pipe([b.at(a, .268, -.112), b.at(a, .262, -.150), V(a - .030, low, far * z)], .0185, sides: 9, steps: 7)
        ..box(b.at(a, .268, -.113), const V(.070, .056, .010), axes: b.axes, cut: .004);
    }
    manifold.of(Stuff.copper).pipe([V(1.690, low, far * z), V(back + .05, low, far * z), end, V(back - .070, low - .060, far * z)], .023, sides: 10, steps: 12);
    final a = V(back - .070, low - .055, far * z), d = V(back - .105, .235, (far - .030) * z);
    _cat(kit, 'cat_${b.id}', a, d, .050);
    kit
      ..probe('o2_${b.id}_1', V(back - .045, low - .010, (far + .018) * z), V(-.45, .55, .75 * z))
      ..probe('o2_${b.id}_2', V(back - .125, .205, (far - .040) * z), V(-.65, .35, .75 * z));
    final way = [d + const V(.004, .012, 0), V(back - .135, .190, (far - .045) * z), V(1.06, .166, .200 * z), V(.93, .168, .080 * z), const V(.82, .172, 0)];
    mid1.of(Stuff.copper).pipe(way, .025, sides: 10);
    gas.add([V(1.690, low, far * z), V(back + .05, low, far * z), a, ...way]);
  }
  kit.sensor('egt', V(back - .040, right.at(0, .268, -.15).y - .040, right.at(0, .268, -.15).z), const V(-.4, .8, .1), body: Stuff.copper);
  kit.ways['exhaust'] = [
    ...gas,
    const [V(.82, .172, 0), V(.4, .172, 0), V(-.5, .172, 0), V(-1.05, .23, 0), V(-1.55, .24, .14), V(-1.92, .30, .30), V(-2.32, .25, .47)],
  ];
  _turbo(kit, V(back - .060, .470, each == 3 ? .235 : .270));
  _mount(kit, 'mount_l', V(mid, .320, -.215), const V(0, 0, -1));
  _mount(kit, 'mount_r', V(mid, .320, .215), V.right);
}
