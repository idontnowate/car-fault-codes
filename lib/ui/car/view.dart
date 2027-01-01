import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../car/fails.dart';
import '../../car/look.dart';
import '../../car/model.dart';
import '../../car/scene.dart';
import '../../car/shape.dart';
import '../theme.dart';
import 'garage.dart';
import 'in_view.dart';
import 'signs.dart';

/// Some pieces that a code points to, with what goes wrong there.
@immutable
class Spot {
  const Spot(this.pieces, {this.label, this.fail, this.medium = Medium.air, this.unit});

  /// numbers in the model, the most important one first
  final List<int> pieces;
  final String? label;
  final Fail? fail;
  final Medium medium;

  /// id of the control unit at the other end of the wire
  final String? unit;

  @override
  bool operator ==(Object other) => other is Spot && listEquals(other.pieces, pieces) && other.label == label && other.fail == fail && other.unit == unit;

  @override
  int get hashCode => Object.hash(Object.hashAll(pieces), label, fail, unit);
}

/// A small numbered sign on the car, for the codes that were read from it.
class Pin {
  const Pin(this.piece, this.number, this.color);
  final int piece;
  final int number;
  final Color color;
}

/// The number of an inner piece of an opened part. The numbers stand beside the part, with a line to what they mean.
class Mark {
  const Mark(this.piece, this.number, this.name, {this.color});
  final int piece, number;
  final String name;

  /// the usual colours when null
  final Color? color;
}

/// Something that runs along a way through the car.
class Flowing {
  const Flowing(this.way, this.color, {this.speed = 46});
  final List<V> way;
  final Color color;
  final double speed;
}

/// A car or an opened part in 3D. It is drawn again only while something in it moves. When it stands still a picture of it is kept,
/// and the signs of a fault are a light layer above that.
class CarView extends StatefulWidget {
  const CarView({
    super.key,
    required this.car,
    this.spot,
    this.system,
    this.apart = 0,
    this.running = false,
    this.free = false,
    this.fly = true,
    this.flows = const [],
    this.pins = const [],
    this.marks = const [],
    this.closed = false,
    this.onTap,
    this.onPin,
    this.cover = EdgeInsets.zero,
    this.label,
  });
  final Shown car;

  /// what glows
  final Spot? spot;

  /// only these pieces are solid, all others are glass
  final Set<int>? system;

  /// how far the car is taken apart, 0 to 1
  final double apart;

  /// the engine turns
  final bool running;

  /// Turned with one finger in every direction and enlarged with two. Otherwise only from side to side,
  /// so that a page can be scrolled over it.
  final bool free;

  /// moves to the piece from a view of the whole car, instead of starting there
  final bool fly;
  final List<Flowing> flows;
  final List<Pin> pins;
  final List<Mark> marks;

  /// an opened part is put together again, with what was cut out of it
  final bool closed;

  /// the piece that was touched, null next to the car
  final ValueChanged<int?>? onTap;
  final ValueChanged<int>? onPin;

  /// what lies over the edges of the view; the car keeps to the middle of the rest
  final EdgeInsets cover;

  /// read aloud
  final String? label;

  @override
  State<CarView> createState() => CarViewState();
}

class CarViewState extends State<CarView> with SingleTickerProviderStateMixin, InView {
  late final Ticker _ticker = createTicker(_tick);
  CarScene get _scene => widget.car.scene;

  /// a new picture of the car, and a new one of the signs
  final _picture = ValueNotifier(0), _clock = ValueNotifier<double>(0);
  Duration _last = Duration.zero;

  Pose _pose = const Pose(), _from = const Pose(), _to = const Pose();
  double _flight = 1, _long = 1.7, _apart = 0, _angle = Motion.rest, _spinX = 0, _spinY = 0;
  late EdgeInsets _cover = widget.cover;
  late Float64List _show, _want;
  Size _size = Size.zero;
  bool _still = false, _placed = false;

  /// the whole car is in view and stays so while it is turned
  bool _whole = true;

  /// somebody has turned or enlarged it
  bool _moved = false;
  double _seenYaw = 0, _seenPitch = 0, _ratio = 1;

  /// the car while nothing in it moves, and for how long that has been so; less than nothing when the photo was asked for
  ui.Image? _photo;
  double _rest = 0;
  int _order = 0;

  /// How long the signs have been moving since somebody touched the view. After a while they rest, to save the battery.
  double _awake = 0;

  /// Smallest piece that is drawn while the car moves, in points. Slow phones leave out more; found out on the way.
  static double _least = 2;
  double _pace = 16;

  Shown get _car => widget.car;

  /// null for a car
  late Opened? _open = widget.car is Opened ? widget.car as Opened : null;
  List<int> get _hot => widget.spot?.pieces ?? const [];

  @override
  void initState() {
    super.initState();
    _apart = widget.apart;
    _fresh();
  }

  void _fresh() {
    final n = _car.model.pieces.length;
    _show = Float64List(n)..fillRange(0, n, Show.none);
    _want = Float64List(n);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = Garage.still(context);
    _ratio = MediaQuery.devicePixelRatioOf(context);
    watchView(on: !widget.free && !_still);
    _drop(); // the colours may be others now
    _forget();
    _wake();
  }

  void _forget() {
    for (final w in _words.values) {
      w.dispose();
    }
    _words.clear();
  }

  @override
  void viewChanged() => inView ? _wake() : _ticker.stop();

  @override
  void didUpdateWidget(CarView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget, other = old.car != widget.car;
    if (other) {
      _open = widget.car is Opened ? widget.car as Opened : null;
      _fresh();
    }
    if (other || old.spot != widget.spot || !setEquals(old.system, widget.system) || old.closed != widget.closed) {
      _aim();
      if (other) _show.setAll(0, _want);
    } else if (old.apart != widget.apart) {
      _part(_pose);
    } else if (_open != null && !_moved && old.cover != widget.cover) {
      _aim(); // there is more or less room for the part now
    }
    if (_still) {
      _cover = widget.cover;
      if (_apart != widget.apart) _pull(widget.apart);
    }
    if (old.running && !widget.running) _halt = _angle;
    _drop();
    _wake();
  }

  @override
  void dispose() {
    _order++;
    _forget();
    _photo?.dispose();
    _ticker.dispose();
    _picture.dispose();
    _clock.dispose();
    super.dispose();
  }

  /// The size is known: the first view is chosen here.
  void _place(Size size) {
    if (size == _size || size.isEmpty) return;
    final before = _size;
    _size = size;
    _drop();
    if (!_placed) {
      _placed = true;
      _aim(first: true);
    } else if ((before.width - size.width).abs() > 40) {
      _aim(); // the phone was turned, or the window has another size
    }
    _wake();
  }

  bool _has(int i) {
    final p = _car.model.pieces[i];
    if (p.only == Extra.lid) return widget.closed;
    return p.only == null || _hot.contains(i) || _extras.contains(p.only) || (widget.system?.contains(i) ?? false);
  }

  Set<Extra> get _extras => {for (final i in _hot) ?_car.model.pieces[i].only};

  /// Chooses the view of what glows, and what turns to glass.
  void _aim({bool first = false}) {
    if (_size.isEmpty) return;
    final hot = _hot, system = widget.system, cover = widget.cover;
    final room = _room(cover), tall = ((room.height / room.width - .75) / .6).clamp(0.0, 1.0);
    // in a tall view the car is seen more from the front, so that it fills the height as well
    final whole = _open != null ? _fit(const Pose(), room) : _fit(Pose(yaw: -.62 - .46 * tall, pitch: .30 + .14 * tall), room);
    Pose goal;
    if (hot.isNotEmpty) {
      goal = _car.focus.pose(hot, room, has: _has, apart: _apart);
      goal = goal.copy(scale: math.max(goal.scale * _unit(room) / _unit(_size), whole.scale));
      if (_open != null) goal = _fit(whole.copy(yaw: goal.yaw, pitch: goal.pitch), room);
    } else if (system != null && system.isNotEmpty) {
      final (centre, radius) = _car.focus.around(_about, apart: _apart);
      goal = Pose(yaw: whole.yaw, pitch: .34, target: centre, scale: math.max(whole.scale, math.min(room.height / (radius * 1.75), room.width / (radius * 1.75)) / _unit(_size)));
      if (_open != null) goal = _near(goal, whole, 1.7);
    } else {
      goal = whole;
    }
    _whole = identical(goal, whole) || _open != null && hot.isNotEmpty;
    _moved = false;
    _spinX = _spinY = 0;
    if (_still || first && !widget.fly) {
      _pose = _to = goal;
      _flight = 1;
    } else {
      if (first) _pose = whole.copy(yaw: (hot.isEmpty ? whole.yaw : goal.yaw) - .9, pitch: .24);
      _from = _pose;
      _to = goal;
      _flight = 0;
      _long = first ? 1.9 : 1.25;
    }
    _part(_to);
    if (_still || first) _show.setAll(0, _want);
  }

  /// [goal], but not nearer than [most] times the view of the whole part: its neighbours stay in the picture.
  Pose _near(Pose goal, Pose whole, double most) {
    final by = math.min(goal.scale / whole.scale, most);
    return goal.copy(scale: whole.scale * by, target: V.mix(whole.target, goal.target, math.min(1, (by - 1) * 1.3)));
  }

  /// The free part of the view, and what a scale means in one.
  Size _room(EdgeInsets cover) => Size(math.max(90, _size.width - cover.horizontal), math.max(90, _size.height - cover.vertical));
  static double _unit(Size s) => math.min(s.width / 5.0, s.height / 2.5);

  /// The same view with the whole car in it.
  Pose _fit(Pose pose, Size room) {
    final k = _unit(room) / _unit(_size), p = _car.focus.fit(pose.copy(scale: pose.scale / k), room, apart: _apart);
    return p.copy(scale: p.scale * k);
  }

  /// The pieces the view is about, when it is not the whole car.
  Iterable<int> get _about => _hot.isNotEmpty ? _hot : (widget.system ?? const <int>{}).where((i) => _car.model.pieces[i].radius < 1.6);

  /// Takes the car apart by [apart]. The view goes along with its pieces, and gives them the room they need.
  void _pull(double apart) {
    final focus = _car.focus, about = _about, before = _apart;
    _apart = apart;
    Pose along(Pose p) {
      if (_whole) return _fit(p, _room(_cover));
      if (about.isEmpty) return p.copy(scale: p.scale * (1 - .4 * apart) / (1 - .4 * before));
      final (from, small) = focus.around(about, apart: before);
      final (to, large) = focus.around(about, apart: apart);
      return p.copy(target: p.target + to - from, scale: p.scale * math.max(.2, small) / math.max(.2, large));
    }

    if (_flight < 1) {
      _to = along(_to);
    } else {
      _pose = along(_pose);
    }
  }

  /// What is glass and what is hidden in the view [pose].
  void _part(Pose pose) {
    final model = _car.model, focus = _car.focus, hot = _hot.toSet(), system = widget.system;
    final front = hot.isEmpty ? const <int>{} : focus.before(_hot, Eye(pose, _size).near, has: _has, apart: widget.apart);
    final close = hot.isNotEmpty && pose.scale > 1.9 || widget.apart > .05;
    bool glass(int i) => front.contains(i) || system != null && !system.contains(i);
    for (var i = 0; i < model.pieces.length; i++) {
      if (model.pieces[i].only == Extra.lid) {
        _want[i] = widget.closed ? _want[_open!.owner[i]] : Show.none;
        continue;
      }
      _want[i] = hot.contains(i)
          ? Show.hot
          : !_has(i)
              ? Show.none
              : focus.home[i] >= 0 && !(glass(focus.home[i]) && !hot.contains(focus.home[i]) && system == null || widget.apart > .3 || (system?.contains(i) ?? false))
                  ? Show.none
                  : _body(i)
                      ? (close ? .32 : (system == null ? 1 : .55))
                      : glass(i)
                          ? Show.ghost
                          : Show.solid;
    }
    _seenYaw = pose.yaw;
    _seenPitch = pose.pitch;
  }

  static const _shell = {'body', 'hood', 'trunk', 'roof', 'windshield', 'rear_glass', 'door', 'window'};
  bool _body(int i) => _open == null && _shell.contains(_car.focus.kinds[i]);

  /// there is something to draw above the car, and something in that moves
  bool get _signs => _alive || widget.pins.isNotEmpty || widget.marks.isNotEmpty;
  bool get _alive => widget.spot != null || widget.flows.isNotEmpty;

  void _wake() {
    _awake = 0;
    if (_still) {
      _show.setAll(0, _want);
      _picture.value++;
    } else if (inView && !_ticker.isActive) {
      _last = Duration.zero;
      _begun = _clock.value;
      _ticker.start();
    }
  }

  /// the time of the signs when they last began to move
  double _begun = 0;

  void _tick(Duration now) {
    final gone = (now - _last).inMicroseconds / 1e6, dt = _last == Duration.zero ? 0.0 : math.min(gone, .2);
    _last = now;
    var moved = false;
    if (_apart != widget.apart) {
      final far = widget.apart - _apart;
      _pull(far.abs() < .004 ? widget.apart : _apart + far * math.min(1, dt * 9));
      moved = true;
    }
    if (_flight < 1) {
      _flight = math.min(1, _flight + dt / _long);
      _pose = Pose.mix(_from, _to, Curves.easeInOutCubic.transform(_flight));
      moved = true;
    }
    if (_spinX.abs() + _spinY.abs() > .02) {
      _turn(_spinX * dt, _spinY * dt);
      final slow = math.exp(-4.5 * dt);
      _spinX *= slow;
      _spinY *= slow;
      moved = true;
    } else if (_spinX != 0 || _spinY != 0) {
      _spinX = _spinY = 0;
      _part(_pose);
    }
    if (_cover != widget.cover) {
      final next = EdgeInsets.lerp(_cover, widget.cover, math.min(1, dt * 9))!;
      _cover = (next - widget.cover).collapsedSize.longestSide < .5 && (next.top - widget.cover.top).abs() < .5 && (next.bottom - widget.cover.bottom).abs() < .5 ? widget.cover : next;
      moved = true;
    }
    for (var i = 0; i < _show.length; i++) {
      final want = _want[i], is_ = _show[i];
      if (want == is_) continue;
      moved = true;
      if (want == Show.hot || want == Show.none && is_ <= 0) {
        _show[i] = want;
      } else {
        final from = is_ < 0 ? 0.0 : math.min(1.0, is_), to = want < 0 ? 0.0 : want, step = dt * 2.6;
        _show[i] = (to - from).abs() <= step ? want : from + (to > from ? step : -step);
      }
    }
    if (widget.running) {
      _angle += dt * 5.2;
      moved = true;
    }
    if (_faint != (widget.running ? 1.0 : 0.0)) {
      _faint = (_faint + (widget.running ? dt : -dt) * 3).clamp(0.0, 1.0);
      moved = true;
    }
    if (moved) {
      _changed();
      _measure(gone * 1000);
    } else {
      _rest += dt;
      if (_photo == null && _rest > .12) unawaited(_takePhoto());
    }
    // the signs move 30 times a second, that is enough for them
    final t = _begun + now.inMicroseconds / 1e6;
    if (_alive && (moved || t - _clock.value > .030)) _clock.value = t;
    _awake += moved ? 0 : dt;
    if (!moved && _rest < 0 && (!_alive || _awake > (widget.free ? 60 : 15))) _ticker.stop();
  }

  /// Something in the car is different now.
  void _changed() {
    _drop();
    _picture.value++;
  }

  void _drop() {
    _order++;
    _rest = 0;
    _photo?.dispose();
    _photo = null;
  }

  /// Keeps the car as a picture. Then only the signs are work, and with two points for each one of a coarse screen
  /// its edges get smooth.
  Future<void> _takePhoto() async {
    _rest = double.negativeInfinity; // one at a time
    final points = _size.width * _size.height, most = math.sqrt(9e6 / math.max(1, points));
    if (points == 0 || most < _ratio) return; // too large to keep
    final order = ++_order, k = _ratio < 2 ? math.min(most, _ratio * 2) : _ratio, w = (_size.width * k).ceil(), h = (_size.height * k).ceil();
    final recorder = ui.PictureRecorder();
    _paintCar(Canvas(recorder)..scale(k), _size, _open == null ? 2 : .4);
    final drawing = recorder.endRecording();
    final photo = await drawing.toImage(w, h);
    drawing.dispose();
    if (order != _order) return photo.dispose();
    _photo = photo;
    _picture.value++;
  }

  void _measure(double ms) {
    if (ms <= 0 || ms > 400) return;
    _pace += (ms - _pace) * .12;
    if (_pace > 27 && _least < 8) {
      _least *= 1.35;
      _pace = 18;
    } else if (_pace < 18 && _least > 2) {
      _least = math.max(2, _least * .99);
    }
  }

  void _turn(double x, double y) {
    _flight = 1;
    _pose = _pose.copy(yaw: _pose.yaw + x, pitch: (_pose.pitch + y).clamp(-1.35, 1.45));
    if (_whole) _pose = _fit(_pose, _room(_cover));
    if ((_pose.yaw - _seenYaw).abs() + (_pose.pitch - _seenPitch).abs() > .24) _part(_pose);
  }

  // ---- fingers
  double _startScale = 1;

  void _touched() {
    _changed();
    _wake();
  }

  void _dragged(DragUpdateDetails d) {
    _spinX = _spinY = 0;
    _moved = true;
    _turn(-d.delta.dx * .0085, 0);
    _touched();
  }

  void _scaleStart(ScaleStartDetails d) {
    _spinX = _spinY = 0;
    _moved = true;
    _startScale = _pose.scale;
    _flight = 1;
  }

  void _scaled(ScaleUpdateDetails d) {
    if (d.pointerCount > 1) {
      _whole = false;
      final eye = _eye, k = 1 / eye.zoom;
      _pose = _pose.copy(scale: (_startScale * d.scale).clamp(.4, 14), target: _pose.target - eye.right * (d.focalPointDelta.dx * k) + eye.up * (d.focalPointDelta.dy * k));
    } else {
      _turn(-d.focalPointDelta.dx * .0085, d.focalPointDelta.dy * .0070);
    }
    _touched();
  }

  void _thrown(Velocity v) {
    if (_still) return;
    _spinX = (-v.pixelsPerSecond.dx * .0085).clamp(-7, 7);
    _spinY = widget.free ? (v.pixelsPerSecond.dy * .0070).clamp(-4, 4) : 0;
    _wake();
  }

  void _wheel(PointerSignalEvent e) {
    if (e is! PointerScrollEvent) return;
    GestureBinding.instance.pointerSignalResolver.register(e, (_) => enlarge(math.exp(-e.scrollDelta.dy * .0016)));
  }

  void enlarge(double by) {
    _whole = false;
    _moved = true;
    _flight = 1;
    _pose = _pose.copy(scale: (_pose.scale * by).clamp(.4, 14));
    _part(_pose);
    _touched();
  }

  void _tapped(TapUpDetails d) {
    final at = d.localPosition;
    for (final (pin, p, _) in _pins()) {
      if ((p - at).distance < 20) return widget.onPin?.call(pin.number);
    }
    for (final (mark, box, _) in _marks()) {
      if (box.inflate(7).contains(at)) return widget.onPin?.call(mark.number);
    }
    if (widget.onTap == null) return;
    _draw(2); // what is in memory may be older than the view
    widget.onTap!(_scene.touched(at - _shift, (i) => _show[i] > .5));
  }

  /// Back to the first view of what glows, or of the whole car.
  void again() {
    _aim();
    _touched();
  }

  Eye get _eye => Eye(_pose, _size);

  void _draw(double least) => _scene.prepare(
        _eye,
        CarLook(context.palette.dark),
        (i) => _show[i],
        apart: _apart,
        angle: _angle,
        least: least,
        mood: _hot.isNotEmpty ? Mood.fault : (widget.system == null ? Mood.car : Mood.system),
        view: (Offset.zero & _size).shift(-_shift),
      );

  void _paintCar(Canvas canvas, Size size, double least) {
    _draw(least);
    canvas.translate(_shift.dx, _shift.dy);
    if (_open == null) _paintFloor(canvas, size, _pose, context.palette.dark);
    _scene.paint(canvas);
  }

  Offset get _shift => Offset((_cover.left - _cover.right) / 2, (_cover.top - _cover.bottom) / 2);

  /// Place and size of a piece on the screen.
  (Offset, double) _on(int i, [Eye? eye]) {
    final e = eye ?? _eye, p = _car.model.pieces[i];
    final (x, y, z) = e.see(p.spot + (p.away ?? V.zero) * _apart);
    return (Offset(x, y) + _shift, p.reach * e.zoom * Eye.distance / (Eye.distance - z));
  }

  /// where the crankshaft was when the engine started: the numbers keep their columns while their pieces move
  double _halt = Motion.rest;

  /// 1 while the engine runs: the lines of the numbers are faint then, or they would cross the picture all the time
  double _faint = 0;

  /// Where the number of a piece points to when the crankshaft is at [angle].
  Offset _markOn(int i, Eye eye, double angle) {
    final p = _car.model.pieces[i];
    final (x, y, _) = eye.see(p.markAt(angle) + (p.away ?? V.zero) * _apart);
    return Offset(x, y) + _shift;
  }

  @visibleForTesting
  Offset placeOf(int piece) => _on(piece).$1;

  @visibleForTesting
  Offset pinOf(int number) => _pins().firstWhere((p) => p.$1.number == number).$2;

  /// Where the pins are drawn: beside each other when their pieces are close together. With the place each one means.
  List<(Pin, Offset, Offset)> _pins([Eye? eye]) {
    final out = <(Pin, Offset, Offset)>[];
    for (final pin in widget.pins) {
      final at = _on(pin.piece, eye).$1;
      var p = at - const Offset(0, 14);
      for (var turn = 0; turn < 12; turn++) {
        final near = out.where((o) => (o.$2 - p).distance < 25).firstOrNull;
        if (near == null) break;
        final a = -.35 - turn * .9;
        p = near.$2 + Offset(math.cos(a), math.sin(a)) * 26;
      }
      out.add((pin, p, at));
    }
    return out;
  }

  /// The numbers of the inner pieces stand in two columns at the sides, each as near to the height of its piece as the others
  /// allow. With the box of each number and the place it means.
  List<(Mark, Rect, Offset)> _marks([Eye? eye]) {
    if (widget.marks.isEmpty || _flight < .75 && !_still) return const [];
    final room = _cover.deflateRect(Offset.zero & _size), names = room.width > 620, e = eye ?? _eye, out = <(Mark, Rect, Offset)>[];
    final all = [for (final m in widget.marks) (m, _markOn(m.piece, e, _halt))].where((m) => room.inflate(6).contains(m.$2)).toList()..sort((a, b) => a.$2.dx.compareTo(b.$2.dx));
    final half = (all.length + 1) ~/ 2;
    for (final (left, side) in [(true, all.take(half).toList()), (false, all.skip(half).toList())]) {
      if (side.isEmpty) continue;
      side.sort((a, b) => a.$2.dy.compareTo(b.$2.dy));
      final top = room.top + 19, low = room.bottom - 19, step = math.min(31.0, (low - top) / math.max(1, side.length - 1));
      final ys = [for (final m in side) m.$2.dy.clamp(top, math.max(top, low)).toDouble()];
      for (var i = 1; i < ys.length; i++) {
        ys[i] = math.max(ys[i], ys[i - 1] + step);
      }
      ys.last = math.min(ys.last, low);
      for (var i = ys.length - 2; i >= 0; i--) {
        ys[i] = math.min(ys[i], ys[i + 1] - step);
      }
      for (final (i, (mark, _)) in side.indexed) {
        final wide = names ? _word(mark.name).width + 42 : 25.0;
        out.add((mark, Rect.fromLTWH(left ? room.left + 9 : room.right - 9 - wide, ys[i] - 12.5, wide, 25), _markOn(mark.piece, e, _angle)));
      }
    }
    return out;
  }

  /// the names beside the numbers on a wide screen, kept ready
  final _words = <String, TextPainter>{};
  TextPainter _word(String name) => _words[name] ??= TextPainter(
        text: TextSpan(text: name, style: context.text.labelMedium!.copyWith(fontSize: 12.5, height: 1.2, color: context.palette.ink)),
        textDirection: TextDirection.rtl,
        maxLines: 1,
      )..layout();

  @visibleForTesting
  Offset markOf(int number) => _marks().firstWhere((m) => m.$1.number == number).$2.center;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      image: true,
      label: widget.label,
      child: LayoutBuilder(
        builder: (context, box) {
          _place(box.biggest);
          final picture = Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(child: CustomPaint(painter: _CarPainter(this))),
              if (_signs) RepaintBoundary(child: CustomPaint(painter: _SignPainter(this, p, context.text.labelLarge!))),
            ],
          );
          return MouseRegion(
            cursor: SystemMouseCursors.grab,
            child: Listener(
              onPointerSignal: widget.free ? _wheel : null,
              child: widget.free
                  ? GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onScaleStart: _scaleStart,
                      onScaleUpdate: _scaled,
                      onScaleEnd: (d) => d.pointerCount == 0 ? _thrown(d.velocity) : null,
                      onTapUp: _tapped,
                      child: picture,
                    )
                  : GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onHorizontalDragUpdate: _dragged,
                      onHorizontalDragEnd: (d) => _thrown(d.velocity),
                      onTapUp: widget.onTap == null && widget.onPin == null ? null : _tapped,
                      child: picture,
                    ),
            ),
          );
        },
      ),
    );
  }
}

/// A grid under the car, that fades away to all sides and when the view comes near.
/// It is one shape. As lines with a gradient each, it cost a phone more than the car.
void _paintFloor(Canvas canvas, Size size, Pose pose, bool dark) {
  final strength = (1 - (pose.scale - 1.3) / 1.4).clamp(0.0, 1.0) * (pose.pitch > .02 ? 1 : 0);
  if (strength == 0) return;
  final eye = Eye(pose, size), ink = dark ? 0x7CC4FF : 0x2B4C70;
  const far = 3.6, lines = 38;
  // a line is three rows of three corners: only the one in its middle has colour, all around it fades away
  final points = Float32List(lines * 18), colors = Int32List(lines * 9), faces = Uint16List(lines * 24);
  var n = 0, f = 0;
  for (var i = -9; i <= 9; i++) {
    final k = i * .4, full = (255 * (dark ? .20 : .16) * strength * (1 - (k / 3.8).abs())).round() << 24 | ink;
    for (final (a, b) in [(V(k, 0, -far), V(k, 0, far)), (V(-far, 0, k), V(far, 0, k))]) {
      final (x, y, _) = eye.see(a);
      final (u, v, _) = eye.see(b);
      final dx = u - x, dy = v - y, long = math.max(1e-6, math.sqrt(dx * dx + dy * dy));
      for (var row = 0; row < 3; row++) {
        for (var side = -1; side <= 1; side++) {
          points[2 * n] = x + dx * row / 2 - dy / long * side;
          points[2 * n + 1] = y + dy * row / 2 + dx / long * side;
          colors[n] = row == 1 && side == 0 ? full : ink;
          if (row > 0 && side > -1) {
            for (final back in const [0, 1, 3, 1, 3, 4]) {
              faces[f++] = n - back;
            }
          }
          n++;
        }
      }
    }
  }
  canvas.drawVertices(ui.Vertices.raw(ui.VertexMode.triangles, points, colors: colors, indices: faces), BlendMode.dst, Paint());
}

/// Numbers beside a model, each in its box and with a line to the place it means. A box that is wider holds a name as well,
/// see [word]. [near] is how much of them can be seen, [lines] how much of a line that is not coloured, [middle] what lies left
/// and right of the model.
void drawMarks(Canvas canvas, List<(Mark, Rect, Offset)> marks, {required Palette palette, required TextStyle style, required double middle, double near = 1, double lines = 1, TextPainter Function(String name)? word}) {
  for (final (mark, box, at) in marks) {
    final c = mark.color ?? palette.ink, end = Offset(box.center.dx < at.dx ? box.right : box.left, box.center.dy), bend = Offset(end.dx + (at.dx - end.dx) * .28, end.dy);
    canvas
      ..drawPath(
        Path()
          ..moveTo(end.dx, end.dy)
          ..lineTo(bend.dx, bend.dy)
          ..lineTo(at.dx, at.dy),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = c.withValues(alpha: (mark.color == null ? .42 * lines : .9) * near),
      )
      ..drawCircle(at, 2.4, Paint()..color = c.withValues(alpha: (mark.color == null ? (1 + lines) / 2 : 1) * near));
  }
  for (final (mark, box, _) in marks) {
    final shape = RRect.fromRectAndRadius(box, const Radius.circular(12.5)), left = box.center.dx < middle;
    canvas
      ..drawRRect(shape, Paint()..color = palette.sheet.withValues(alpha: .92 * near))
      ..drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = (mark.color ?? palette.ink).withValues(alpha: (mark.color == null ? .30 : .9) * near),
      );
    final dot = Offset(left ? box.left + 12.5 : box.right - 12.5, box.center.dy);
    if (mark.color case final c?) canvas.drawCircle(dot, 9.6, Paint()..color = c.withValues(alpha: near));
    final ink = mark.color == null ? palette.ink : (palette.dark ? const Color(0xFF0B0D12) : Colors.white);
    TextPainter(text: TextSpan(text: '${mark.number}', style: style.copyWith(fontSize: 12, height: 1.1, fontWeight: FontWeight.w700, color: ink.withValues(alpha: near))), textDirection: TextDirection.ltr)
      ..layout()
      ..paintAt(canvas, dot)
      ..dispose();
    if (box.width > 26 && word != null) {
      final name = word(mark.name);
      name.paint(canvas, Offset(left ? box.left + 29 : box.right - 29 - name.width, box.center.dy - name.height / 2));
    }
  }
}

extension on TextPainter {
  /// with its middle at [at]
  void paintAt(Canvas canvas, Offset at) => paint(canvas, at - Offset(width / 2, height / 2));
}

class _CarPainter extends CustomPainter {
  _CarPainter(this.view) : super(repaint: view._picture);
  final CarViewState view;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    if (view._photo case final photo?) {
      canvas.drawImageRect(photo, Rect.fromLTWH(0, 0, photo.width.toDouble(), photo.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.low);
      return;
    }
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    view._paintCar(canvas, size, view._open == null ? CarViewState._least : .4);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CarPainter old) => true;
}

/// The car from above with a dot, for the moment when the large view has come so near that nobody knows where it is.
class PlaceMap extends CustomPainter {
  const PlaceMap(this.at, this.palette);
  final V at;
  final Palette palette;

  static final Path _outline = () {
    // half the width of the body from the nose to the tail
    const sides = [(2.19, .0), (2.17, .38), (2.05, .66), (1.75, .82), (1.2, .89), (.2, .90), (-1.0, .90), (-1.8, .85), (-2.15, .72), (-2.30, .45), (-2.33, .0)];
    final p = Path()..moveTo(sides.first.$1, sides.first.$2);
    void through(List<(double, double)> dots) {
      for (var i = 1; i < dots.length; i++) {
        final (x, z) = dots[i];
        final (nx, nz) = i + 1 < dots.length ? dots[i + 1] : dots[i];
        i + 1 < dots.length ? p.quadraticBezierTo(x, z, (x + nx) / 2, (z + nz) / 2) : p.lineTo(x, z);
      }
    }

    through(sides);
    through([for (final (x, z) in sides.reversed) (x, -z)]);
    return p..close();
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final k = math.min(size.width / 5.0, size.height / 2.05);
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1.3 / k
      ..color = palette.ink.withValues(alpha: .75);
    canvas
      ..save()
      ..translate(size.width / 2 - .07 * k, size.height / 2)
      ..scale(k);
    final glass = Paint()..color = palette.ink.withValues(alpha: .22);
    canvas
      ..drawPath(_outline, Paint()..color = palette.ink.withValues(alpha: .07))
      ..drawPath(_outline, edge)
      ..drawPath(Path()..addPolygon(const [Offset(.95, -.66), Offset(.42, -.55), Offset(.42, .55), Offset(.95, .66), Offset(1.04, 0)], true), glass)
      ..drawPath(Path()..addPolygon(const [Offset(-1.72, -.60), Offset(-1.22, -.52), Offset(-1.22, .52), Offset(-1.72, .60)], true), glass);
    const hot = Color(0xFFFF5A3C);
    final dot = Offset(at.x, at.z);
    canvas
      ..drawCircle(dot, 7.5 / k, Paint()..color = hot.withValues(alpha: .30))
      ..drawCircle(dot, 3.6 / k, Paint()..color = hot)
      ..restore();
  }

  @override
  bool shouldRepaint(PlaceMap old) => old.at != at || old.palette != palette;
}

class _SignPainter extends CustomPainter {
  _SignPainter(this.view, this.palette, this.style) : super(repaint: Listenable.merge([view._clock, view._picture]));
  final CarViewState view;
  final Palette palette;
  final TextStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final v = view, w = v.widget;
    if (size.isEmpty || !v._signs) return;
    final eye = v._eye, t = v._still ? 1.23 : v._clock.value, model = w.car.model;
    Offset seen(V p) {
      final (x, y, _) = eye.see(p);
      return Offset(x, y) + v._shift;
    }

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    if (w.flows.isNotEmpty && w.apart < .05) {
      final signs = Signs(canvas, size, t, dark: palette.dark, at: Offset.zero, radius: 1);
      for (final f in w.flows) {
        signs.flow([for (final p in f.way) seen(p)], f.color, speed: f.speed);
      }
    }
    if (w.spot case final spot? when spot.pieces.isNotEmpty) {
      final (at, reach) = v._on(spot.pieces.first, eye);
      final radius = model.pieces[spot.pieces.first].reach > .6 ? math.min(reach, 34.0) : reach; // a cable has no middle
      // the signs come in at the end of the flight
      final near = v._flight >= 1 ? 1.0 : ((v._flight - .62) / .38).clamp(0.0, 1.0);
      for (final i in spot.pieces.take(8).skip(1)) {
        final (p, r) = v._on(i, eye);
        if (r < 70) Signs(canvas, size, t, dark: palette.dark, at: p, radius: r).halo(.55);
      }
      final signs = Signs(canvas, size, t, dark: palette.dark, at: at, radius: math.min(radius, 78));
      if (radius < 110) signs.halo();
      if (near > 0 && spot.fail != null) {
        if (near < 1) canvas.saveLayer(Offset.zero & size, Paint()..color = Color.fromRGBO(0, 0, 0, near));
        if (spot.fail!.wired) signs.signal(spot.fail!, [for (final p in v._wire(spot)) seen(p)]);
        signs.around(
          spot.fail!,
          medium: spot.medium,
          cylinders: [
            if (spot.fail == Fail.misfire || spot.fail == Fail.weak)
              for (var n = 1; n <= 12; n++)
                if (model.index['cylinder_$n'] case final i?) (v._top(i, eye), spot.pieces.contains(i) && spot.pieces.where((k) => model.pieces[k].id.startsWith('cylinder_')).length == 1),
          ],
        );
        if (near < 1) canvas.restore();
      }
      if (spot.label case final label?) {
        final first = spot.pieces.first, end = model.pieces[first].mark == null ? at - Offset(0, math.max(16, math.min(radius, 78) * .7)) : v._markOn(first, eye, v._angle);
        final over = model.pieces[first].mark == null ? at : v._markOn(first, eye, v._halt);
        _callout(canvas, w.cover.deflateRect(Offset.zero & size), over.dx, end, label, near);
      }
    }
    _numbers(canvas, eye);
    final pins = v._pins(eye);
    for (final (pin, p, at) in pins) {
      canvas
        ..drawLine(p, at, Paint()..color = pin.color..strokeWidth = 1.6)
        ..drawCircle(at, 2.6, Paint()..color = pin.color);
    }
    for (final (pin, p, _) in pins) {
      canvas
        ..drawCircle(p, 15, Paint()..color = pin.color.withValues(alpha: .30))
        ..drawCircle(p, 11, Paint()..color = pin.color);
      TextPainter(text: TextSpan(text: '${pin.number}', style: style.copyWith(fontSize: 13, height: 1.1, fontWeight: FontWeight.w800, color: palette.dark ? const Color(0xFF0B0D12) : Colors.white)), textDirection: TextDirection.ltr)
        ..layout()
        ..paintAt(canvas, p)
        ..dispose();
    }
    canvas.restore();
  }

  void _numbers(Canvas canvas, Eye eye) => drawMarks(
        canvas,
        view._marks(eye),
        palette: palette,
        style: style,
        middle: view._size.width / 2,
        near: view._still ? 1.0 : ((view._flight - .75) / .25).clamp(0.0, 1.0),
        lines: 1 - .7 * view._faint,
        word: view._word,
      );

  /// The name of the piece at the upper edge, over the middle [over], with a line down to its [end] on the piece.
  void _callout(Canvas canvas, Rect room, double over, Offset end, String label, double near) {
    if (near <= 0) return;
    final text = TextPainter(
      text: TextSpan(text: label, style: style.copyWith(color: palette.ink.withValues(alpha: near), fontWeight: FontWeight.w700, fontSize: 13.5, height: 1.3)),
      textDirection: TextDirection.rtl,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: math.max(60, room.width - 74));
    final w = text.width + 26, low = room.left + w / 2 + 12, x = over.clamp(low, math.max(low, room.right - w / 2 - 12)).toDouble(), y = room.top + 27;
    final box = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y), width: w, height: 30), const Radius.circular(15));
    final line = Paint()
      ..color = palette.ink.withValues(alpha: .65 * near)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    if (end.dy > y + 19) {
      canvas
        ..drawLine(Offset(x, y + 15), end, line)
        ..drawCircle(end, 2.6, Paint()..color = palette.ink.withValues(alpha: near));
    }
    canvas
      ..drawRRect(box, Paint()..color = palette.sheet.withValues(alpha: .90 * near))
      ..drawRRect(box, line..color = palette.ink.withValues(alpha: .22 * near));
    text
      ..paintAt(canvas, Offset(x, y))
      ..dispose();
  }

  @override
  bool shouldRepaint(_SignPainter old) => true;
}

extension on CarViewState {
  /// Where the mixture burns: the upper end of a cylinder, half way to its valves.
  Offset _top(int cylinder, Eye eye) {
    final model = _car.model, id = model.pieces[cylinder].id.substring(9), low = model.pieces[cylinder].centre;
    final (x, y, _) = eye.see(V.mix(low, model['valve_in_$id']?.centre ?? low, .55) + (model.pieces[cylinder].away ?? V.zero) * _apart);
    return Offset(x, y) + _shift;
  }

  /// The way of the wire from the control unit to the piece.
  List<V> _wire(Spot spot) {
    final model = _car.model, last = model.pieces[spot.pieces.first];
    final to = last.spot + (last.away ?? V.zero) * _apart;
    if (_open != null) {
      final shift = (model['plug']?.away ?? V.zero) * _apart, wire = [for (final p in model.ways['wire']?.first ?? const <V>[]) p + shift];
      return wire.isEmpty ? [to, to] : smoothLine([...wire, if ((wire.last - to).length > .05) to], 48);
    }
    var from = spot.unit == null ? null : model[spot.unit!];
    if (from == null || spot.pieces.contains(model.index[from.id])) from = model['fuse_box']; // a computer gets its current from there
    if (from == null) return [to, to];
    final a = from.centre + (from.away ?? V.zero) * _apart, side = to.z >= 0 ? .46 : -.46;
    final far = (to.x - a.x).abs();
    return smoothLine([
      a,
      a + V.up * .06 + V((to.x - a.x) * .08, 0, 0),
      if (far > 1.1) ...[V(a.x - .22, .46, side * .9), V((a.x + to.x) / 2, .23, side), V(to.x + (to.x < a.x ? .30 : -.30), .26, side * .9)] else V((a.x + to.x) / 2, math.max(a.y, to.y) + .10, (a.z + to.z) / 2),
      to + V.up * .07,
      to,
    ], 48);
  }
}
