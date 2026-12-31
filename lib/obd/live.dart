/// The values a car reports while it runs (service 01), and reading them again and again.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data/models.dart';
import 'elm327.dart';
import 'protocol.dart';
import 'transport.dart';

/// One value. The formulas are those of SAE J1979.
enum Live {
  rpm(0x0C, 2, 'دورات المحرك', 'دورة/دقيقة', 0, 8000, 'سرعة دوران المحرك. والسيارة واگفة، الطبيعي بين 600 و900.'),
  speed(0x0D, 1, 'السرعة', 'كم/ساعة', 0, 220, 'سرعة السيارة مثل ما يقراها كمبيوتر المحرك.'),
  coolant(0x05, 1, 'حرارة المحرك', '°C', 0, 130, 'حرارة سائل التبريد. بعد ما يحمى المحرك، الطبيعي بين 80 و105.'),
  voltage(0x42, 2, 'جهد الكهرباء', 'V', 10, 16, 'والمحرك شغال، الطبيعي بين 13.2 و14.8 فولت. بعض السيارات الحديثة تنزّله شوية حتى توفر بنزين.', digits: 1),
  load(0x04, 1, 'حمل المحرك', '%', 0, 100, 'شگد المحرك ديشتغل من طاقته. يصعد من تدوس بنزين أو تصعد گنطرة.'),
  throttle(0x11, 1, 'فتحة الثروتل', '%', 0, 100, 'شگد مفتوحة فتحة الهواء. تزيد من تدوس بنزين.'),
  longTrim(0x07, 1, 'تصحيح الوقود الثابت', '%', -30, 30, 'التعديل اللي تعلّمه الكمبيوتر على كمية البنزين. فوق 10 يعني الخليط فقير، وجوه -10 يعني غني.'),
  shortTrim(0x06, 1, 'تصحيح الوقود اللحظي', '%', -30, 30, 'تعديل سريع لكمية البنزين. الطبيعي يصعد وينزل حوالي الصفر.'),
  fuelLevel(0x2F, 1, 'مستوى البنزين', '%', 0, 100, 'كمية البنزين الباقية بالخزان.'),
  intake(0x0F, 1, 'حرارة هواء السحب', '°C', 0, 80, 'حرارة الهواء اللي يدخل للمحرك. الطبيعي تكون قريبة من حرارة الجو.'),
  airflow(0x10, 2, 'كمية الهواء (MAF)', 'غم/ثانية', 0, 150, 'وزن الهواء اللي يدخل للمحرك بالثانية. يزيد ويا الدورات.', digits: 1),
  pressure(0x0B, 1, 'ضغط المنفولد (MAP)', 'kPa', 0, 110, 'ضغط الهواء بمجمع السحب. والسيارة واگفة يكون واطي، ويصعد من تدوس بنزين.'),
  timing(0x0E, 1, 'توقيت الشرارة', '°', -10, 50, 'شگد تنطلق الشرارة قبل ما يوصل البستم لفوق. يتغير ويا الدورات والحمل.'),
  oilTemp(0x5C, 1, 'حرارة الزيت', '°C', 0, 150, 'حرارة زيت المحرك. بعد ما يحمى، الطبيعي بين 90 و120.');

  const Live(this.pid, this.bytes, this.label, this.unit, this.min, this.max, this.about, {this.digits = 0});

  /// number of the request
  final int pid;

  /// how many bytes the answer has
  final int bytes;
  final String label;
  final String unit;

  /// ends of the scale on the screen; a value may lie outside
  final double min, max;

  /// what it is and what is normal
  final String about;

  /// digits after the point
  final int digits;

  /// moves so quickly that it is asked for in every round
  bool get quick => this == rpm || this == speed;

  /// an amount: its graph begins at zero, so that twice as much looks twice as high
  bool get amount => switch (this) {
    rpm || speed || load || throttle || fuelLevel || airflow || pressure => true,
    _ => false,
  };

  String get request => '01${pid.toRadixString(16).toUpperCase().padLeft(2, '0')}';

  double decode(int a, int b) => switch (this) {
    rpm => (a * 256 + b) / 4,
    speed || pressure => a.toDouble(),
    coolant || intake || oilTemp => a - 40.0,
    load || throttle || fuelLevel => a * 100 / 255,
    voltage => (a * 256 + b) / 1000,
    airflow => (a * 256 + b) / 100,
    shortTrim || longTrim => a * 100 / 128 - 100,
    timing => a / 2 - 64,
  };

  /// Something the driver should know about this value, or null when it looks normal.
  /// [running] is whether the engine turns.
  (Severity, String)? judge(double value, {required bool running}) => switch (this) {
    coolant when value > 118 => (Severity.critical, 'حار، وقّف'),
    coolant when value > 110 => (Severity.high, 'أعلى من الطبيعي'),
    voltage when running && value < 12.6 => (Severity.medium, 'الشحن واطي'),
    voltage when value > 15.5 => (Severity.high, 'الشحن عالي'),
    longTrim when value > 10 => (Severity.medium, 'خليط فقير'),
    longTrim when value < -10 => (Severity.medium, 'خليط غني'),
    oilTemp when value > 140 => (Severity.high, 'أعلى من الطبيعي'),
    fuelLevel when value < 10 => (Severity.low, 'قرب يخلص'),
    _ => null,
  };
}

/// Numbers of the values a car knows, from the answer to 0100, 0120 or 0140. Each bit stands for one number.
Set<int> readSupported(ObdReply reply, int from) => {
  for (final m in reply.messages)
    if (m.data.length >= 6 && m.data[0] == 0x41 && m.data[1] == from)
      for (var i = 0; i < 32; i++)
        if (m.data[2 + i ~/ 8] & 0x80 >> i % 8 != 0) from + i + 1,
};

/// The value in an answer, or null when the car did not give it.
double? readLive(ObdReply reply, Live item) {
  for (final m in reply.messages) {
    if (m.data.length >= 2 + item.bytes && m.data[0] == 0x41 && m.data[1] == item.pid) return item.decode(m.data[2], item.bytes > 1 ? m.data[3] : 0);
  }
  return null;
}

/// Asks the car for its values, one after the other, until it is stopped.
class LiveFeed extends ChangeNotifier {
  LiveFeed(this._elm);
  final Elm327 _elm;

  /// how much of the past is kept for the graph
  static const span = Duration(seconds: 30);

  /// No round is shorter than this: quicker than the eye can follow, it would only use up the battery.
  static const _round = Duration(milliseconds: 90);

  /// replaced in tests, where time is made up
  @visibleForTesting
  static Stopwatch Function() newClock = Stopwatch.new;

  /// what this car can report, empty until it has said so
  List<Live> items = const [];
  final values = <Live, double>{};
  final _past = <Live, List<(Duration, double)>>{};

  /// the car has answered which values it knows
  bool ready = false;
  ObdException? problem;

  /// asked for in every round, together with the quick ones
  Live? focus;

  final _clock = newClock();
  final _missed = <Live, int>{};
  Future<void>? _loop;
  bool _stopped = false;
  bool _gone = false;

  bool get running => (values[Live.rpm] ?? 0) > 300;

  /// Time and value of the last [span], oldest first.
  List<(Duration, double)> past(Live item) => _past[item] ?? const [];
  Duration get now => _clock.elapsed;

  /// Begins when [after] is over, the last question of an earlier feed.
  void start([Future<void>? after]) => _loop ??= _run(after);

  /// Ends after the question that is on its way, so that the line is free for the next one.
  Future<void> stop() async {
    _stopped = true;
    await _loop;
  }

  Future<void> _run(Future<void>? after) async {
    try {
      await after;
      if (_stopped) return;
      _clock.start();
      final known = await _elm.supported();
      items = [for (final i in Live.values) if (known.contains(i.pid)) i];
      if (known.isEmpty) {
        // some old cars and cheap adapters do not say: what answers once is taken
        for (final i in Live.values) {
          if (_stopped) return;
          await _read(i);
        }
        items = [for (final i in Live.values) if (values.containsKey(i)) i];
      }
      ready = true;
      _tell();
      for (var round = 0; !_stopped && items.isNotEmpty; round++) {
        final begun = _clock.elapsed;
        final slow = [for (final i in items) if (!i.quick && i != focus) i];
        for (final i in [...items.where((i) => i.quick || i == focus), if (slow.isNotEmpty) slow[round % slow.length]]) {
          if (_stopped) return;
          await _read(i);
        }
        _tell();
        final rest = _round - (_clock.elapsed - begun);
        await Future<void>.delayed(rest.isNegative ? Duration.zero : rest);
      }
    } on ObdException catch (e) {
      problem = e;
    } finally {
      _clock.stop();
      if (!_stopped) _tell();
    }
  }

  Future<void> _read(Live item) async {
    final value = await _elm.value(item);
    if (value == null) {
      // given up after three questions without an answer
      if ((_missed[item] = (_missed[item] ?? 0) + 1) >= 3) items = [for (final i in items) if (i != item) i];
      return;
    }
    _missed.remove(item);
    values[item] = value;
    final list = _past[item] ??= [];
    list.add((_clock.elapsed, value));
    final old = list.indexWhere((e) => _clock.elapsed - e.$1 <= span);
    // one older point stays, so that the line reaches the edge
    if (old > 1) list.removeRange(0, old - 1);
  }

  void _tell() {
    if (!_gone) notifyListeners();
  }

  @override
  void dispose() {
    _gone = true;
    _stopped = true;
    super.dispose();
  }
}

/// A round scale for the graph of [values]: never so narrow that noise looks like a change.
(double, double) graphScale(Live item, Iterable<double> values) {
  final room = (item.max - item.min) / 8;
  var low = values.fold(double.infinity, math.min), high = values.fold(double.negativeInfinity, math.max);
  if (!low.isFinite) return (item.min, item.max);
  if (item.amount) {
    low = 0;
    high = math.max(high, room);
  } else if (high - low < room) {
    final middle = (low + high) / 2;
    low = middle - room / 2;
    high = middle + room / 2;
  }
  final step = _roundStep((high - low) / 3);
  return ((low / step).floor() * step, (high / step).ceil() * step);
}

double _roundStep(double rough) {
  final power = math.pow(10, (math.log(rough) / math.ln10).floor()).toDouble();
  final n = rough / power;
  return power * (n <= 1 ? 1 : (n <= 2 ? 2 : (n <= 5 ? 5 : 10)));
}
