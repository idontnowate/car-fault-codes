import 'dart:math' as math;

import 'body.dart';
import 'kit.dart';
import 'model.dart';
import 'shape.dart';

/// Everything inside: dashboard, seats, airbags, air conditioning, doors, small computers and the network between them.
void cabin(Kit kit, {required bool hybrid}) {
  kit
    ..hub = const V(.45, .75, 0)
    ..base = const V(-.05, .85, 0)
    ..spread = .9;

  // ---- dashboard
  final dash = kit('dash');
  dash.of(Stuff.dark)
    ..box(const V(.680, .905, 0), const V(.360, .090, 1.300), cut: .035)
    ..box(const V(.640, .790, 0), const V(.260, .150, 1.280), cut: .045)
    ..box(const V(.560, .630, 0), const V(.200, .220, .250), cut: .030)
    ..box(const V(.020, .420, 0), const V(.900, .150, .210), cut: .025);
  final cluster = kit('cluster', away: const V(-.35, 1.00, -.30));
  cluster.of(Stuff.dark).box(const V(.520, .955, -.370), const V(.090, .110, .330), cut: .024);
  for (final z in [-.455, -.285]) {
    cluster.of(Stuff.blue, .04).turned(V(.472, .950, z), const V(-1, .12, 0), const [(0, .034), (0, .044), (.006, .044), (.006, .034), (0, .034)], sides: 20, sharp: .5);
    cluster.of(Stuff.lamp, .05).box(V(.468, .958, z), const V(.003, .034, .004), axes: (V.front, const V(0, .8, .6), const V(0, -.6, .8)), cut: .0005);
  }
  final mil = kit('mil', away: const V(-.36, 1.00, -.30));
  mil.of(Stuff.amber, .06).box(const V(.470, .935, -.370), const V(.006, .022, .032), cut: .002);
  final screen = kit('screen', away: const V(-.35, 1.00, 0));
  screen.of(Stuff.dark).box(const V(.468, .905, 0), const V(.022, .140, .250), cut: .006);
  screen.of(Stuff.blue, .05).box(const V(.4555, .905, 0), const V(.003, .115, .222), cut: .001);
  final radio = kit('radio', away: const V(-.30, .95, 0));
  radio.of(Stuff.dark).box(const V(.560, .800, 0), const V(.160, .080, .190), cut: .006);

  // ---- steering wheel
  const wheel = V(.318, .880, -.370), axis = V(-.905, .425, 0), up = V(.425, .905, 0);
  kit
    ..base = const V(-.45, 1.05, -.45)
    ..spread = 0;
  final steering = kit('steering_wheel');
  steering.of(Stuff.rubber).hoop(wheel, axis, .180, .0145, sides: 30, around: 7);
  for (final d in [V.right, const V(0, 0, -1), up * -1]) {
    steering.of(Stuff.dark).box(wheel + d * .108 - axis * .006, const V(.110, .030, .014), axes: (d, d.cross(axis), axis), cut: .004);
  }
  final driverBag = kit('airbag_driver');
  driverBag.of(Stuff.dark).turned(wheel - axis * .030, axis, const [(0, 0), (0, .058), (.030, .062), (.044, .050), (.050, .020), (.050, 0)], sides: 18, sharp: .4);
  final cruise = kit('cruise');
  for (final z in [-1.0, 1.0]) {
    cruise.of(Stuff.lamp, .02).box(wheel + V(0, 0, .092 * z) + axis * .006, const V(.040, .022, .008), axes: (V.right, up, axis), cut: .002);
  }
  final spring = kit('clockspring', away: const V(-.38, 1.02, -.47));
  spring.of(Stuff.amber).turned(wheel - axis * .058, axis, const [(0, .020), (0, .052), (.020, .052), (.020, .020), (0, .020)], sides: 20, sharp: .5);
  final angle = kit('steer_angle', away: const V(-.32, 1.00, -.49));
  angle.of(Stuff.blue)
    ..turned(wheel - axis * .086, axis, const [(0, .016), (0, .044), (.018, .044), (.018, .016), (0, .016)], sides: 20, sharp: .5)
    ..box(wheel - axis * .078 - up * .046, const V(.018, .024, .030), axes: (axis, up, V.right), cut: .003);
  final lock = kit('immobilizer', away: const V(-.25, .95, -.25));
  lock.of(Stuff.steel).cylinder(const V(.455, .800, -.300), const V(.395, .815, -.262), .018, sides: 14);
  lock.of(Stuff.amber).turned(const V(.410, .811, -.271), const V(-.85, .22, .52), const [(0, .020), (0, .030), (.012, .030), (.012, .020), (0, .020)], sides: 16, sharp: .5);
  lock.of(Stuff.dark).box(const V(.372, .820, -.247), const V(.040, .030, .008), axes: (const V(-.85, .22, .52), V.up, const V(.52, 0, .85)), cut: .002);

  // ---- pedals and the lever of the gearbox
  kit
    ..base = const V(.05, .65, -.55)
    ..spread = 0;
  void pedal(String id, double z, {bool gas = false}) {
    final p = kit(id);
    p.of(Stuff.steel).pipe([V(.860, .640, z), V(.830, .480, z), V(.745, gas ? .300 : .345, z)], .008, sides: 6, steps: 7);
    p.of(Stuff.rubber).box(V(.735, gas ? .290 : .330, z), gas ? const V(.020, .130, .050) : const V(.018, .058, .085), axes: (const V(.85, .53, 0), const V(-.53, .85, 0), V.right), cut: .004);
  }

  pedal('pedal_brake', -.350);
  pedal('pedal_gas', -.210, gas: true);
  pedal('pedal_clutch', -.490);
  final gasSensor = kit('app');
  gasSensor.of(Stuff.blue)
    ..box(const V(.866, .640, -.185), const V(.060, .080, .036), cut: .008)
    ..box(const V(.880, .690, -.185), const V(.028, .024, .028), cut: .003);
  final brakeSwitch = kit('brake_switch');
  brakeSwitch.of(Stuff.amber)
    ..cylinder(const V(.900, .580, -.350), const V(.852, .574, -.350), .011, sides: 10)
    ..box(const V(.912, .582, -.350), const V(.026, .026, .026), cut: .003);
  final clutchSwitch = kit('clutch_switch');
  clutchSwitch.of(Stuff.amber)
    ..cylinder(const V(.900, .580, -.490), const V(.852, .574, -.490), .011, sides: 10)
    ..box(const V(.912, .582, -.490), const V(.026, .026, .026), cut: .003);
  final shifter = kit('shifter', away: const V(-.10, .85, 0));
  shifter.of(Stuff.dark).turned(const V(.180, .490, 0), V.up, const [(0, .062), (.018, .050), (.036, .026), (.040, .014)], sides: 16, sharp: .3);
  shifter.of(Stuff.steel).cylinder(const V(.180, .520, 0), const V(.165, .610, 0), .009, cut: 0, sides: 8);
  shifter.of(Stuff.dark).ball(const V(.162, .628, 0), .028, sides: 12);
  final lever = kit('park_lever', away: const V(-.20, .80, 0));
  lever.of(Stuff.dark).pipe(const [V(-.180, .490, .055), V(-.060, .530, .055), V(.030, .565, .055)], .014, sides: 8, steps: 5);
  final cable = kit('park_cable', away: const V(-.10, -.34, 0));
  cable.of(Stuff.dark)
    ..pipe(const [V(-.170, .480, .055), V(-.40, .260, .10), V(-1.10, .230, .40), V(-1.28, .330, .610)], .005, sides: 5)
    ..pipe(const [V(-.170, .480, .055), V(-.40, .260, -.05), V(-1.10, .230, -.40), V(-1.28, .330, -.610)], .005, sides: 5);

  _climate(kit);
  _seats(kit);
  _bags(kit);
  _doors(kit);

  // ---- computers, and the wires they talk over
  kit
    ..hub = const V(.30, .50, 0)
    ..base = const V(0, .70, 0)
    ..spread = .6;
  void computer(String id, V at, V size, {Stuff stuff = Stuff.dark}) {
    final p = kit(id);
    p.of(stuff).box(at, size, cut: .006);
    p.of(Stuff.green).box(at + V(-size.x / 2 - .006, 0, 0), V(.016, size.y * .5, size.z * .6), cut: .003);
  }

  computer('bcm', const V(.760, .560, -.580), const V(.060, .130, .150));
  computer('gateway', const V(.700, .560, -.180), const V(.040, .080, .090));
  computer('airbag_ecu', const V(.330, .375, 0), const V(.140, .050, .110), stuff: Stuff.gold);
  computer('yaw', const V(.100, .350, 0), const V(.070, .040, .060), stuff: Stuff.blue);
  computer('keyless', const V(.420, .560, .200), const V(.050, .070, .080));
  computer('amplifier', const V(-1.480, .970, .380), const V(.200, .050, .180));
  computer('seat_ecu', const V(-.080, .300, -.370), const V(.120, .036, .100));
  final bus = kit('bus');
  final ways = [
    const [V(1.040, .700, .200), V(.960, .600, .120), V(.760, .560, -.060), V(.700, .560, -.140)], // engine
    const [V(1.330, .650, -.300), V(1.100, .560, -.300), V(.940, .560, -.260), V(.760, .570, -.220), V(.700, .570, -.190)], // gearbox
    const [V(1.120, .580, .540), V(1.000, .560, .460), V(.920, .520, .200), V(.740, .540, -.060), V(.690, .550, -.140)], // brakes
    const [V(.680, .570, -.230), V(.700, .560, -.400), V(.725, .560, -.520)], // body
    const [V(.690, .600, -.180), V(.640, .760, -.240), V(.560, .910, -.360)], // instruments
    const [V(.690, .600, -.160), V(.620, .760, -.060), V(.540, .860, 0)], // screen
    const [V(.680, .530, -.150), V(.560, .440, -.060), V(.400, .380, 0)], // airbags
    const [V(.400, .370, .010), V(.260, .350, .010), V(.130, .350, .010)], // yaw rate
    const [V(.690, .600, -.200), V(.690, .720, -.260), V(.660, .745, -.330)], // steering
    const [V(.725, .500, -.590), V(.640, .300, -.700), V(-.100, .240, -.720), V(-1.000, .260, -.700), V(-1.300, .600, -.660), V(-1.480, .930, -.300), V(-1.480, .950, .290)], // back of the car
    const [V(.640, .300, -.700), V(.400, .420, -.780), V(.280, .560, -.810)], // doors
    const [V(-.420, .245, -.720), V(-.480, .400, -.780), V(-.560, .560, -.810)],
    const [V(.725, .520, -.500), V(.900, .420, -.300), V(.900, .420, .400), V(.640, .300, .700), V(.400, .420, .780), V(.280, .560, .810)],
    const [V(.640, .300, .700), V(-.100, .240, .720), V(-.420, .245, .720), V(-.480, .400, .780), V(-.560, .560, .810)],
  ];
  for (final way in ways) {
    bus.of(Stuff.green).pipe(way, .0042, sides: 5);
  }
  kit.ways['bus'] = ways;
  if (hybrid) _highVoltage(kit);
}

void _climate(Kit kit) {
  kit
    ..hub = const V(.80, .58, .10)
    ..base = const V(-.05, .60, .45)
    ..spread = 1.4;
  final box = kit('hvac');
  box.of(Stuff.dark)
    ..box(const V(.800, .590, .060), const V(.270, .280, .260), cut: .03)
    ..box(const V(.770, .760, .060), const V(.150, .080, .220), cut: .02);
  final evaporator = kit('evaporator', inside: true);
  evaporator.of(Stuff.alloy).box(const V(.880, .590, .060), const V(.050, .220, .210), cut: .004);
  for (var i = 0; i < 9; i++) {
    evaporator.of(Stuff.steel, .04).box(V(.852, .500 + i * .022, .060), const V(.008, .005, .205), cut: .001);
  }
  final heater = kit('heater_core', inside: true);
  heater.of(Stuff.copper).box(const V(.780, .545, .060), const V(.036, .150, .200), cut: .004);
  final flap = kit('blend_door', inside: true);
  flap.of(Stuff.gold).plate(const [V(.830, .670, -.035), V(.830, .670, .155), V(.760, .640, .155), V(.760, .640, -.035)], const V(.0016, .0036, 0));
  final motor = kit('blend');
  motor.of(Stuff.blue).box(const V(.790, .660, -.090), const V(.070, .060, .034), cut: .006);
  motor.of(Stuff.steel).cylinder(const V(.795, .655, -.076), const V(.795, .655, -.045), .006, cut: 0, sides: 8);
  final blower = kit('blower');
  const fan = V(.800, .560, .360);
  blower.of(Stuff.dark).turned(fan - const V(0, .080, 0), V.up, const [(0, 0), (0, .040), (.010, .100), (.020, .108), (.130, .108), (.140, .100), (.140, 0)], sides: 22, sharp: .4);
  blower.of(Stuff.dark).cylinder(fan - const V(0, .080, 0), fan - const V(0, .120, 0), .038, sides: 14);
  blower.of(Stuff.dark).box(const V(.810, .555, .215), const V(.120, .090, .080), cut: .012);
  final cage = kit('blower_fan', inside: true, motion: const Spin(fan, V.up, 1.1));
  for (var i = 0; i < 18; i++) {
    final a = i * math.pi / 9, d = V(math.cos(a), 0, math.sin(a));
    cage.of(Stuff.lamp).box(fan + d * .078, const V(.014, .100, .004), axes: ((d + d.cross(V.up) * .5).unit, V.up, (d.cross(V.up) - d * .5).unit), cut: .001);
  }
  cage.of(Stuff.steel).cylinder(fan - const V(0, .050, 0), fan - const V(0, .044, 0), .084, cut: 0, sides: 20);
  kit
    ..sensor('evap_temp', const V(.850, .700, .120), const V(-.2, 1, .3), size: .85)
    ..sensor('cabin_sensor', const V(.500, .770, -.130), const V(-1, .1, 0), size: .75);
}

void _seats(Kit kit) {
  const lean = .22;
  final back = (V(math.cos(lean), math.sin(lean), 0), V(-math.sin(lean), math.cos(lean), 0), V.right);
  kit.spread = 0;
  for (final (id, z) in [('l', -.370), ('r', .370)]) {
    final s = z.sign, p = kit('seat_f$id', away: V(-.10, 1.05, .18 * s));
    p.of(Stuff.seat)
      ..box(V(-.120, .430, z), const V(.500, .140, .480), cut: .045)
      ..box(V(-.120, .470, z - .205), const V(.460, .090, .080), cut: .030)
      ..box(V(-.120, .470, z + .205), const V(.460, .090, .080), cut: .030)
      ..box(V(-.435, .725, z), const V(.120, .580, .460), axes: back, cut: .045)
      ..box(V(-.400, .720, z - .200), const V(.110, .480, .080), axes: back, cut: .030)
      ..box(V(-.400, .720, z + .200), const V(.110, .480, .080), axes: back, cut: .030)
      ..box(V(-.540, 1.095, z), const V(.085, .160, .250), axes: back, cut: .035);
    p.of(Stuff.steel)
      ..cylinder(V(-.505, .990, z - .055), V(-.525, 1.040, z - .055), .006, cut: 0, sides: 6)
      ..cylinder(V(-.505, .990, z + .055), V(-.525, 1.040, z + .055), .006, cut: 0, sides: 6);
    p.of(Stuff.dark)
      ..box(V(-.120, .330, z - .200), const V(.520, .040, .034), cut: .006)
      ..box(V(-.120, .330, z + .200), const V(.520, .040, .034), cut: .006);
    final heat = kit('seat_heat_f$id', inside: true, away: V(-.10, 1.05, .18 * s));
    for (var i = 0; i < 6; i++) {
      heat.of(Stuff.orange, .03).box(V(-.280 + i * .064, .505, z), const V(.010, .008, .320), cut: .001);
    }
  }
  final mat = kit('occupant', inside: true, away: const V(-.10, 1.05, .18));
  mat.of(Stuff.blue).box(const V(-.110, .508, .370), const V(.300, .012, .300), cut: .003);
  for (var i = 0; i < 9; i++) {
    mat.of(Stuff.gold, .02).cylinder(V(-.200 + (i % 3) * .090, .512, .280 + (i ~/ 3) * .090), V(-.200 + (i % 3) * .090, .520, .280 + (i ~/ 3) * .090), .022, cut: 0, sides: 12);
  }
  final rear = kit('seat_r', away: const V(-.35, 1.00, 0));
  rear.of(Stuff.seat)
    ..box(const V(-.950, .455, 0), const V(.480, .130, 1.220), cut: .045)
    ..box(const V(-1.255, .740, 0), const V(.130, .540, 1.220), axes: back, cut: .045);
  for (final z in [-.40, .40]) {
    rear.of(Stuff.seat).box(V(-1.345, 1.045, z), const V(.080, .110, .230), axes: back, cut: .030);
  }
}

void _bags(Kit kit) {
  kit.spread = 0;
  final passenger = kit('airbag_pass', away: const V(.10, 1.20, .30));
  passenger.of(Stuff.seat).box(const V(.660, .886, .370), const V(.150, .050, .290), cut: .012);
  passenger.of(Stuff.steel).cylinder(const V(.660, .852, .270), const V(.660, .852, .470), .026, sides: 12);
  for (final (id, s) in [('l', -1.0), ('r', 1.0)]) {
    final side = kit('airbag_side_$id', away: V(-.10, 1.05, .45 * s));
    side.of(Stuff.seat).box(V(-.420, .730, .610 * s), const V(.070, .320, .050), axes: (V(math.cos(.22), math.sin(.22), 0), V(-math.sin(.22), math.cos(.22), 0), V.right), cut: .014);
    final curtain = kit('airbag_curtain_$id', away: V(0, 1.30, .20 * s));
    curtain.of(Stuff.lamp).pipe([V(.02, 1.335, .552 * s), V(-.25, 1.362, .556 * s), V(-.60, 1.356, .550 * s), V(-.95, 1.318, .520 * s)], .018, sides: 8, steps: 12);
    final belt = kit('belt_f$id', away: V(-.10, 1.00, .40 * s));
    belt.of(Stuff.steel).box(V(-.420, .330, .720 * s), const V(.090, .130, .044), cut: .008);
    belt.of(Stuff.dark).cylinder(V(-.420, .350, .690 * s), V(-.420, .350, .700 * s), .044, sides: 16);
    belt.of(Stuff.rubber)
      ..pipe([V(-.420, .400, .712 * s), V(-.400, .800, .695 * s), V(-.330, 1.130, .640 * s)], .009, sides: 6, steps: 8)
      ..pipe([V(-.330, 1.130, .640 * s), V(-.260, .900, .480 * s), V(-.240, .620, .200 * s)], .009, sides: 6, steps: 8);
    belt.of(Stuff.red).box(V(-.250, .560, .150 * s), const V(.040, .070, .030), cut: .006);
    final crash = kit('crash_s$id', away: V(0, .30, .80 * s));
    crash.of(Stuff.amber).box(V(-.135, .420, .760 * s), const V(.060, .044, .030), cut: .006);
  }
}

void _doors(Kit kit) {
  kit.spread = 0;
  for (final (id, x, s) in [('fl', .33, -1.0), ('fr', .33, 1.0), ('rl', -.53, -1.0), ('rr', -.53, 1.0)]) {
    final away = V(x > 0 ? 0 : -.25, .1, 1.3 * s);
    final motor = kit('window_motor_$id', away: away);
    motor.of(Stuff.iron)
      ..box(V(x, .640, .845 * s), const V(.014, .480, .010), axes: (const V(.99, .12, 0), const V(-.12, .99, 0), V.right), cut: .002)
      ..box(V(x - .02, .860, .845 * s), const V(.260, .012, .010), cut: .002);
    motor.of(Stuff.dark)
      ..cylinder(V(x + .02, .560, .838 * s), V(x + .02, .560, .806 * s), .042, sides: 16)
      ..cylinder(V(x + .02, .560, .820 * s), V(x + .13, .545, .820 * s), .024, sides: 12);
    final lock = kit('lock_$id', away: away);
    final back = x > 0 ? -.085 : -.905;
    lock.of(Stuff.dark).box(V(back, .740, .845 * s), const V(.060, .120, .046), cut: .008);
    lock.of(Stuff.steel).box(V(back - .024, .750, .845 * s), const V(.014, .050, .030), cut: .003);
    final module = x > 0 ? kit('door_ecu_$id', away: away) : null;
    module?.of(Stuff.dark).box(V(x - .10, .480, .835 * s), const V(.100, .070, .030), cut: .006);
    if (x > 0) {
      final speaker = kit('speaker_$id', away: away);
      speaker.of(Stuff.dark).turned(V(x + .28, .400, .800 * s), V.right * s, const [(0, .074), (.010, .078), (.012, .062), (.034, .030), (.034, 0)], sides: 18, sharp: .3);
    }
  }

  // ---- glass, roof, boot
  Mesh pane(double q, double h, double q2, double h2, double r) => Mesh()..pipe([for (var i = 0; i <= 8; i++) glassAt(q + (q2 - q) * i / 8, h + (h2 - h) * i / 8, .012)], r, sides: 6, smooth: false);
  final wiper = kit('wiper', away: const V(.45, 1.35, 0));
  final left = pane(1.55, .06, .25, .20, .008), right = pane(.45, .02, 1.05, .22, .008);
  wiper.of(Stuff.dark)
    ..add(left, flip: true)
    ..add(right)
    ..box(const V(1.045, .960, -.300), const V(.070, .050, .110), cut: .01)
    ..cylinder(const V(1.045, .960, -.240), const V(1.045, .960, .240), .008, cut: 0, sides: 7);
  final rain = kit('rain_sensor', away: const V(.10, 1.35, 0));
  rain.of(Stuff.blue).box(glassAt(0, .84, -.018), const V(.040, .014, .050), axes: (const V(-.90, .44, 0), const V(.44, .90, 0), V.right), cut: .003);
  final camera = kit('camera', away: const V(.10, 1.30, 0));
  camera.of(Stuff.dark)
    ..box(glassAt(0, .92, -.034), const V(.080, .034, .080), axes: (const V(-.90, .44, 0), const V(.44, .90, 0), V.right), cut: .008)
    ..box(const V(.165, 1.275, 0), const V(.026, .060, .210), cut: .010);
  final dome = kit('dome', away: const V(0, 1.35, 0));
  dome.of(Stuff.lamp).box(const V(-.200, 1.412, 0), const V(.110, .018, .150), cut: .005);
  final sunroof = kit('sunroof', away: const V(-.10, 1.55, 0), line: [(const [V(-.24, 1.449, -.32), V(-.24, 1.459, 0), V(-.24, 1.449, .32), V(-.64, 1.434, .32), V(-.64, 1.444, 0), V(-.64, 1.434, -.32), V(-.24, 1.449, -.32)], 5)]);
  sunroof.of(Stuff.glass).sheet([for (final x in const [-.24, -.34, -.44, -.54, -.64]) [for (final z in const [-.32, -.16, 0.0, .16, .32]) V(x, 1.459 - .10 * z * z - .9 * (x + .40) * (x + .40) * .35, z)]], (p) => V(p.x, 0, 0));
  sunroof.of(Stuff.dark).box(const V(-.690, 1.415, 0), const V(.050, .024, .100), cut: .004);
  final lines = kit('defog', away: const V(-.35, 1.30, 0));
  for (var i = 0; i < 6; i++) {
    final h = .16 + i * .13;
    lines.of(Stuff.orange).pipe([for (var k = 0; k <= 8; k++) k <= 4 ? glassAt(8.35 + k * .4125, h, -.004) : glassAt(8.35 + (8 - k) * .4125, h, -.004).other], .0022, sides: 4, smooth: false);
  }
  final latch = kit('trunk_lock', away: const V(-.85, .75, 0));
  latch.of(Stuff.dark).box(const V(-2.270, .900, 0), const V(.050, .070, .110), cut: .01);
  latch.of(Stuff.steel).box(const V(-2.285, .865, 0), const V(.024, .030, .040), cut: .003);
  final eye = kit('rear_camera', away: const V(-.95, .60, 0));
  eye.of(Stuff.dark)
    ..box(const V(-2.395, .780, 0), const V(.030, .026, .040), cut: .006)
    ..cylinder(const V(-2.400, .776, 0), const V(-2.420, .770, 0), .009, sides: 10);
  final sonar = kit('sonar', away: const V(-.70, -.05, 0));
  for (final z in [-.52, -.19, .19, .52]) {
    sonar.of(Stuff.blue).cylinder(V(z.abs() > .3 ? -2.300 : -2.372, .520, z), V(z.abs() > .3 ? -2.330 : -2.402, .520, z * 1.02), .018, sides: 12);
  }
  final door = kit('fuel_door', away: const V(-.25, .10, -.90));
  door.of(Stuff.steel).turned(const V(-1.602, .806, -.892), const V(0, .12, -1), const [(0, .070), (.005, .070), (.007, .064), (.007, 0)], sides: 22, sharp: .5);
}

/// The big battery of a hybrid behind the back seat, and what belongs to it.
void _highVoltage(Kit kit) {
  kit
    ..hub = const V(-1.50, .50, 0)
    ..base = const V(-.45, .85, 0)
    ..spread = .9;
  final pack = kit('hv_battery');
  for (var i = 0; i < 10; i++) {
    pack.of(i.isEven ? Stuff.blue : Stuff.steel).box(V(-1.530, .490, -.315 + i * .058), const V(.250, .200, .050), cut: .006);
    pack.of(Stuff.gold, .03).box(V(-1.470, .596, -.315 + i * .058), const V(.030, .012, .020), cut: .002);
  }
  pack.of(Stuff.dark).box(const V(-1.530, .378, -.055), const V(.290, .024, .640), cut: .006);
  final junction = kit('hv_relay');
  junction.of(Stuff.dark).box(const V(-1.530, .480, .330), const V(.240, .180, .110), cut: .01);
  junction.of(Stuff.orange).box(const V(-1.470, .578, .330), const V(.070, .020, .060), cut: .004);
  final plug = kit('hv_plug');
  plug.of(Stuff.orange)
    ..box(const V(-1.590, .590, .330), const V(.060, .044, .050), cut: .006)
    ..box(const V(-1.590, .626, .330), const V(.014, .040, .050), cut: .004);
  final fan = kit('hv_fan');
  fan.of(Stuff.dark)
    ..cylinder(const V(-1.530, .480, -.390), const V(-1.530, .480, -.450), .082, sides: 20)
    ..box(const V(-1.480, .560, -.420), const V(.120, .060, .060), cut: .01);
  kit.sensor('hv_temp', const V(-1.440, .592, .05), V.up, size: .85);
  final cable = kit('hv_cable', away: const V(0, -.36, 0));
  for (final z in [-.018, .018]) {
    cable.of(Stuff.orange).pipe([V(-1.440, .470, .330 + z), V(-1.230, .330, .300 + z), V(-.700, .210, .100 + z), V(.700, .210, .060 + z), V(.960, .330, -.040 + z), V(1.120, .560, -.200 + z), V(1.370, .660, -.300 + z)], .0105, sides: 8);
  }
  final charger = kit('charger');
  charger.of(Stuff.alloy).box(const V(-1.900, .420, -.330), const V(.230, .090, .260), cut: .01);
  for (var i = 0; i < 7; i++) {
    charger.of(Stuff.steel, .03).box(V(-1.985 + i * .028, .472, -.330), const V(.008, .016, .240), cut: .002);
  }
  final port = kit('charge_port', away: const V(-.25, .10, .90));
  port.of(Stuff.dark).cylinder(const V(-1.600, .800, .820), const V(-1.602, .804, .872), .056, sides: 20);
  port.of(Stuff.gold)
    ..cylinder(const V(-1.580, .818, .872), const V(-1.580, .818, .884), .011, cut: 0, sides: 10)
    ..cylinder(const V(-1.622, .818, .872), const V(-1.622, .818, .884), .011, cut: 0, sides: 10)
    ..cylinder(const V(-1.601, .780, .872), const V(-1.601, .780, .884), .011, cut: 0, sides: 10);
  port.of(Stuff.orange).pipe(const [V(-1.600, .790, .820), V(-1.700, .640, .640), V(-1.860, .520, .10), V(-1.890, .470, -.220)], .009, sides: 7);
  kit.ways['power'] = [
    const [V(-1.440, .470, .330), V(-1.230, .330, .300), V(-.700, .210, .100), V(.700, .210, .060), V(.960, .330, -.040), V(1.120, .560, -.200), V(1.370, .660, -.300)],
    const [V(1.490, .665, -.262), V(1.510, .600, -.215), V(1.535, .520, -.200), V(1.545, .460, -.200)],
  ];
}
