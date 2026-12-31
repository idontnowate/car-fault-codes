import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/report.dart';
import '../data/store.dart';
import '../data/vin.dart';
import '../obd/elm327.dart';
import '../obd/platform.dart';
import '../obd/scan_controller.dart';
import '../obd/transport.dart';
import 'live_page.dart';
import 'scan_result_page.dart';
import 'scope.dart';
import 'share.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/page.dart';

/// Reads the codes from the car through an ELM327 adapter.
class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final _scan = ScanController();

  @override
  void initState() {
    super.initState();
    _scan.addListener(_changed);
  }

  @override
  void dispose() {
    _scan
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  ScanRecord? get _record {
    final r = _scan.reading;
    if (r == null) return null;
    final fromVin = r.vin == null ? null : makeFromVin(r.vin!);
    return ScanRecord(time: _scan.readAt!, makeId: AppScope.of(context).store.makeId ?? fromVin, vin: r.vin, stored: r.stored, pending: r.pending ?? const [], permanent: r.permanent ?? const []);
  }

  /// Readings of a real car are kept in the saved list.
  Future<void> _keep(Future<void> work) async {
    final store = AppScope.of(context).store;
    final before = _scan.readAt;
    await work;
    if (mounted && !_scan.demo && _scan.phase == ScanPhase.done && _scan.readAt != before) store.addScan(_record!);
  }

  Future<void> _bluetooth() async {
    final device = await showModalBottomSheet<PairedDevice>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _DeviceSheet());
    if (device != null && mounted) await _keep(_scan.bluetooth(device));
  }

  Future<void> _wifi() async {
    final address = await showModalBottomSheet<(String, int)>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _WifiSheet());
    if (address != null && mounted) {
      AppScope.of(context).store.saveWifiAddress(address.$1, address.$2);
      await _keep(_scan.overWifi(address.$1, address.$2));
    }
  }

  Future<void> _clear() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تمسح كودات السيارة؟'),
        content: const Text(
          'المسح يطفي لمبة التشيك بس ما يصلّح العطل. إذا السبب باقي، الكود يرجع.\n\n'
          'قبل المسح: احفظ الكودات أو صوّرها، وطفّي المحرك وخلي السويچ على ON.\n\n'
          'المسح يصفّر فحوصات الجاهزية هم، فلا تمسح قبل فحص السنوية.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('لا، خليها')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('امسح الكودات')),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    await _keep(_scan.clear());
    if (mounted && _scan.phase == ScanPhase.done && _scan.problem == null) {
      messenger.showSnackBar(const SnackBar(content: Text('انمسحت الكودات، وهاي قراءة جديدة بعد المسح.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final ended = _scan.phase == ScanPhase.done || _scan.phase == ScanPhase.failed;
    return GlassPage(
      title: 'قراءة السيارة',
      actions: [if (ended) TextButton(onPressed: _scan.stop, child: Text(_scan.connected ? 'قطع الاتصال' : 'رجوع'))],
      body: PageWidth(
        child: RiseScope(
          key: ValueKey(_scan.phase),
          child: ListView(
            padding: listEnd(context),
            children: [
              if (_scan.demo && _scan.phase != ScanPhase.idle)
                Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 10),
                  child: Block(
                    tone: p.severity[1],
                    radius: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
                    child: Text('هاي تجربة على سيارة وهمية، مو سيارتك.', style: context.text.titleSmall!.copyWith(color: p.severity[1])),
                  ),
                ),
              ...switch (_scan.phase) {
                ScanPhase.idle => _start(context),
                ScanPhase.working => [_Progress(step: _scan.step, onCancel: _scan.stop)],
                ScanPhase.failed => _failed(context),
                ScanPhase.done => _done(context),
              },
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _start(BuildContext context) {
    final p = context.palette;
    Widget intro(String text) => Rise(
      0,
      child: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Block(
          look: p.hero,
          radius: 28,
          glow: p.glow(systemColors['P']!),
          child: Column(
            children: [
              const Socket(),
              const SizedBox(height: 16),
              Text(text, style: context.text.bodyMedium),
            ],
          ),
        ),
      ),
    );
    Widget step(int n, String text) => Padding(
      padding: EdgeInsets.only(top: n == 1 ? 0 : 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StepNumber(n),
          const SizedBox(width: 13),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(text, style: context.text.bodyMedium),
            ),
          ),
        ],
      ),
    );
    Widget adapter(IconData icon, String name, Color light, VoidCallback onTap) => Expanded(
      child: Semantics(
        button: true,
        child: Glass(
          look: p.raised,
          radius: 24,
          glow: p.glow(light),
          onTap: onTap,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 17),
          child: Column(
            children: [
              Icon(icon, size: 28, color: p.ink),
              const SizedBox(height: 7),
              Text(name, textAlign: TextAlign.center, style: context.text.titleSmall!.copyWith(fontSize: 15)),
            ],
          ),
        ),
      ),
    );
    final demo = Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(onPressed: _scan.tryWithoutCar, icon: const Icon(Icons.play_arrow_rounded), label: const Text('جرّب على سيارة وهمية')),
      ),
    );
    // a browser reaches neither kind of adapter
    if (!CarLink.hasBluetooth && !CarLink.hasWifi) {
      return [intro('القراءة من السيارة تشتغل بتطبيق الموبايل فقط، مو من المتصفح. هنا تگدر تشوف شلون تطلع النتيجة على سيارة وهمية.'), Rise(1, child: demo)];
    }
    return [
      intro('تحتاج قطعة فحص نوعها ELM327، بلوتوث أو واي فاي. بدونها تگدر تكتب الكود بإيدك من صفحة «الكود».'),
      const SizedBox(height: 11),
      Rise(
        1,
        child: Block(
          child: Column(
            children: [
              step(1, 'ركّب القطعة بفيشة الفحص. الفيشة بيها 16 سن، وغالباً تحت الستيرن.'),
              step(2, 'خلي السويچ على ON. المحرك شغال أو مطفي، القراءة تشتغل بالحالتين.'),
              step(3, CarLink.hasBluetooth ? 'اختار نوع قطعتك:' : 'اتصل بالقطعة:'),
            ],
          ),
        ),
      ),
      const SizedBox(height: 11),
      Rise(
        2,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (CarLink.hasBluetooth) adapter(Icons.bluetooth, 'قطعة بلوتوث', systemColors['P']!, _bluetooth),
                if (CarLink.hasBluetooth && CarLink.hasWifi) const SizedBox(width: 10),
                if (CarLink.hasWifi) adapter(Icons.wifi, 'قطعة واي فاي', systemColors['C']!, _wifi),
              ],
            ),
          ),
        ),
      ),
      Rise(3, child: demo),
      Rise(
        4,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Text(
            'القراءة تجيب كودات المحرك والگير القياسية. كودات الـABS والإيرباگ أغلب السيارات ما تنطيها إلا لجهاز خاص بالماركة، بس تگدر تكتبها هنا وتشوف شرحها.\n'
            '${CarLink.hasBluetooth ? 'قطع البلوتوث نوع BLE ما مدعومة بهذا الإصدار.' : 'الآيفون يشتغل ويا قطع الواي فاي فقط.'}',
            style: context.text.bodySmall,
          ),
        ),
      ),
    ];
  }

  List<Widget> _failed(BuildContext context) {
    final (title, text) = _explain(_scan.problem!.problem, _scan.wifi);
    final denied = _scan.problem!.problem == ObdProblem.bluetoothDenied;
    return [
      Rise(
        0,
        child: EmptyNote(
          icon: Icons.link_off,
          title: title,
          text: text,
          action: FilledButton(onPressed: denied ? CarLink.openAppSettings : () => _keep(_scan.read()), child: Text(denied ? 'افتح إعدادات التطبيق' : 'حاول مرة ثانية')),
        ),
      ),
      if (_scan.log.isNotEmpty) Rise(1, child: _Log(lines: _scan.log)),
    ];
  }

  List<Widget> _done(BuildContext context) {
    final p = context.palette;
    final scope = AppScope.of(context);
    final r = _scan.reading!;
    final record = _record!;
    final fromVin = r.vin == null ? null : scope.db.make(makeFromVin(r.vin!));
    final suggest = fromVin != null && fromVin.id != scope.make?.id;
    Widget note(Color tone, String text) => Padding(
      padding: const EdgeInsets.only(top: 11),
      child: Block(
        tone: tone,
        radius: 18,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        child: Text(text, style: context.text.bodyMedium!.copyWith(color: tone)),
      ),
    );
    return [
      Rise(
        0,
        child: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: _Dashboard(reading: r),
        ),
      ),
      if (suggest)
        Rise(
          1,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 11, 16, 0),
            child: GlassRow(
              leading: MakeLogo(fromVin),
              glow: p.glow(makeColor(fromVin.id), .8),
              title: 'رقم الشاصي يدل على ${fromVin.ar}',
              trailing: TextButton(onPressed: () => scope.store.setMake(fromVin.id), child: const Text('اختارها')),
            ),
          ),
        ),
      Rise(
        1,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 11, 16, 0),
          child: GlassRow(
            leading: IconTile(Icons.speed_rounded, color: p.accent),
            glow: p.glow(systemColors['P']!, .7),
            title: 'العدادات المباشرة',
            line: 'الدورات والسرعة والحرارة والسيارة شغالة',
            onTap: _scan.clearing ? null : () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => LivePage(scan: _scan), settings: const RouteSettings(name: '/live'))),
          ),
        ),
      ),
      if (_scan.problem?.problem == ObdProblem.clearRefused) note(p.severity[2], 'السيارة رفضت المسح. طفّي المحرك وخلي السويچ على ON وحاول مرة ثانية.'),
      if (r.incomplete) note(p.severity[1], 'السيارة تگول عدها كودات أكثر من اللي وصلت. اقرا مرة ثانية حتى تتأكد.'),
      Rise(2, child: ScanCodes(record: record)),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: Row(
          children: [
            Expanded(
              child: FilledButton.icon(onPressed: _scan.clearing ? null : () => _keep(_scan.read()), icon: const Icon(Icons.refresh, size: 20), label: const Text('اقرا مرة ثانية')),
            ),
            if (record.stored.isNotEmpty || record.pending.isNotEmpty) ...[
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _scan.clearing ? null : _clear,
                  icon: const Icon(Icons.cleaning_services_outlined, size: 19),
                  label: Text(_scan.clearing ? 'ديمسح…' : 'امسح الكودات'),
                ),
              ),
            ],
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(onPressed: () => shareText(context, scanText(scope.db, record, demo: _scan.demo)), icon: const Icon(Icons.share_rounded, size: 19), label: const Text('دز التقرير للفيتر')),
        ),
      ),
      if (!_scan.demo)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Text('انحفظت القراءة بصفحة «المحفوظ».', style: context.text.bodySmall),
        ),
      const SizedBox(height: 20),
      _Log(lines: _scan.log),
    ];
  }
}

(String, String) _explain(ObdProblem p, bool wifi) => switch (p) {
  ObdProblem.bluetoothOff => ('البلوتوث مطفي', 'شغّل البلوتوث وحاول مرة ثانية.'),
  ObdProblem.bluetoothDenied => ('التطبيق ما عنده إذن البلوتوث', 'انطي التطبيق إذن «الأجهزة القريبة» من إعدادات الموبايل، وارجع حاول.'),
  ObdProblem.noAdapter => (
    'ما گدرنا نتصل بالقطعة',
    wifi
        ? 'تأكد إن الموبايل متصل بشبكة الواي فاي مال القطعة، وإن لمبة القطعة شاعلة، وماكو تطبيق ثاني متصل بيها.'
        : 'تأكد إن القطعة راكبة بالفيشة ولمبتها شاعلة، وقريبة منك، وماكو تطبيق ثاني متصل بيها.',
  ),
  ObdProblem.notElm => ('القطعة ما ترد', 'شيل القطعة من الفيشة عشر ثواني ورجّعها وحاول. إذا بقت هيچ، فهي مو ELM327 أو تقليد ما يفهم الأوامر.'),
  ObdProblem.noCar => ('القطعة تشتغل بس السيارة ما ترد', 'خلي السويچ على ON لحد ما تشعل لمبات الطبلون، وحاول. إذا بقت هيچ، يمكن السيارة قديمة وما تدعم فحص OBD-II.'),
  ObdProblem.lostLink => ('انقطع الاتصال', 'خلي الموبايل قريب من القطعة، وحاول مرة ثانية.'),
  ObdProblem.clearRefused => ('السيارة رفضت المسح', 'طفّي المحرك وخلي السويچ على ON، وحاول مرة ثانية.'),
};

/// The socket of the car, 16 pins in two rows, so that it can be recognised under the steering wheel.
/// While reading, a light runs over the pins.
class Socket extends StatefulWidget {
  const Socket({super.key, this.busy = false, this.width = 172});
  final bool busy;
  final double width;

  @override
  State<Socket> createState() => _SocketState();
}

class _SocketState extends State<Socket> with SingleTickerProviderStateMixin {
  late final _run = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    widget.busy && !MediaQuery.disableAnimationsOf(context) ? _run.repeat() : _run.stop();
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AnimatedBuilder(
      animation: _run,
      builder: (context, _) => CustomPaint(
        size: Size(widget.width, widget.width * .52),
        painter: _SocketPainter(ink: context.palette.ink, dark: context.palette.dark, light: widget.busy ? _run.value : null),
      ),
    ),
  );
}

class _SocketPainter extends CustomPainter {
  const _SocketPainter({required this.ink, required this.dark, required this.light});
  final Color ink;
  final bool dark;
  final double? light;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final shape = Path()
      ..moveTo(w * .09, h * .06)
      ..lineTo(w * .91, h * .06)
      ..quadraticBezierTo(w * .985, h * .06, w * .97, h * .2)
      ..lineTo(w * .895, h * .82)
      ..quadraticBezierTo(w * .875, h * .94, w * .8, h * .94)
      ..lineTo(w * .2, h * .94)
      ..quadraticBezierTo(w * .125, h * .94, w * .105, h * .82)
      ..lineTo(w * .03, h * .2)
      ..quadraticBezierTo(w * .015, h * .06, w * .09, h * .06)
      ..close();
    const neon = LinearGradient(colors: [Color(0xFF38B8EF), Color(0xFF8B5CF5), Color(0xFFDB6CC5)]);
    final shader = neon.createShader(Offset.zero & size);
    canvas
      ..drawPath(shape, Paint()..color = ink.withValues(alpha: .05))
      ..drawPath(
        shape,
        Paint()
          ..shader = shader
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * .19, h * .475, w * .62, h * .05), const Radius.circular(4)), Paint()..color = ink.withValues(alpha: .22));
    for (var i = 0; i < 16; i++) {
      final row = i ~/ 8, column = i % 8;
      final span = row == 0 ? .68 : .58;
      final at = Offset(w * (.5 - span / 2 + span * column / 7), h * (row == 0 ? .27 : .73));
      // the light passes over both rows from left to right
      final near = light == null ? 0.0 : (1 - ((light! * 1.4 - .2) - column / 7).abs() * 4).clamp(0.0, 1.0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: at, width: w * .042, height: h * .2), const Radius.circular(3)),
        Paint()..color = Color.lerp(ink.withValues(alpha: dark ? .42 : .34), const Color(0xFF22D3EE), near)!,
      );
    }
  }

  @override
  bool shouldRepaint(_SocketPainter old) => old.light != light || old.ink != ink;
}

class _Progress extends StatelessWidget {
  const _Progress({required this.step, required this.onCancel});
  final ReadStep step;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    const names = {
      ReadStep.adapter: ('الاتصال بالقطعة', ''),
      ReadStep.car: ('الاتصال بكمبيوتر السيارة', 'أول مرة ممكن تطوّل لحد 25 ثانية'),
      ReadStep.codes: ('قراءة الكودات', ''),
      ReadStep.vin: ('قراءة رقم الشاصي', ''),
    };
    final p = context.palette;
    return Column(
      children: [
        const SizedBox(height: 4),
        Rise(
          0,
          child: Block(
            look: p.hero,
            radius: 28,
            glow: p.glow(systemColors['P']!),
            padding: const EdgeInsets.fromLTRB(18, 24, 18, 12),
            child: Column(
              children: [
                const Socket(busy: true, width: 190),
                const SizedBox(height: 18),
                for (final s in ReadStep.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: s.index < step.index
                              ? Icon(Icons.check_circle, color: p.severity[0])
                              : s == step
                              ? const Padding(padding: EdgeInsets.all(2), child: CircularProgressIndicator(strokeWidth: 2.4))
                              : Icon(Icons.circle_outlined, color: p.ink.withValues(alpha: .2)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(names[s]!.$1, style: context.text.titleMedium!.copyWith(fontSize: 15, color: s.index > step.index ? p.faint : null)),
                              if (s == step && names[s]!.$2.isNotEmpty) Text(names[s]!.$2, style: context.text.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Rise(
          1,
          child: OutlinedButton(onPressed: onCancel, child: const Text('إلغاء')),
        ),
      ],
    );
  }
}

/// Lamp, number of codes and battery.
class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.reading});
  final CarReading reading;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final codes = {...reading.stored, ...?reading.pending, ...?reading.permanent}.length;
    final alarm = (reading.lamp ?? false) || codes > 0;
    Widget cell(IconData icon, String value, String label, {bool lit = false}) => Expanded(
      child: Column(
        children: [
          IconTile(icon, size: 46, color: lit ? p.severity[1] : null),
          const SizedBox(height: 8),
          Text(value, textAlign: TextAlign.center, style: context.text.titleMedium),
          Text(label, textAlign: TextAlign.center, style: context.text.labelSmall),
        ],
      ),
    );
    return Block(
      look: p.hero,
      radius: 28,
      glow: p.glow(alarm ? systemColors['B']! : systemColors['U']!),
      padding: const EdgeInsets.fromLTRB(10, 19, 10, 16),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              cell(
                Icons.lightbulb_outline,
                switch (reading.lamp) {
                  true => 'شاعلة',
                  false => 'طافية',
                  null => 'غير معروف',
                },
                'لمبة التشيك',
                lit: reading.lamp ?? false,
              ),
              cell(Icons.list_alt, '$codes', 'عدد الكودات', lit: codes > 0),
              cell(Icons.battery_charging_full, reading.voltage == null ? 'غير معروف' : ltr('${reading.voltage} V'), 'جهد البطارية'),
            ],
          ),
          if (reading.vin != null) ...[
            const SizedBox(height: 14),
            Text(
              'رقم الشاصي  ${ltr(reading.vin!)}',
              textAlign: TextAlign.center,
              style: context.text.labelMedium!.copyWith(color: p.dim),
            ),
          ],
        ],
      ),
    );
  }
}

/// What was said on the line. Useful to whoever helps when a reading fails.
class _Log extends StatelessWidget {
  const _Log({required this.lines});
  final List<String> lines;

  @override
  Widget build(BuildContext context) => Fold(
    title: 'سجل الاتصال (للفحص الفني)',
    builder: (context) => Column(
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: double.infinity,
            child: Text(
              lines.join('\n'),
              style: TextStyle(fontFamily: mono, fontWeight: FontWeight.w500, fontSize: 12, height: 1.5, color: context.palette.ink2),
            ),
          ),
        ),
        TextButton.icon(
          onPressed: () {
            Clipboard.setData(ClipboardData(text: lines.join('\n')));
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('انتسخ السجل. بيه رقم الشاصي، فلا تنشره للكل.')));
          },
          icon: const Icon(Icons.copy_rounded, size: 18),
          label: const Text('نسخ السجل'),
        ),
      ],
    ),
  );
}

/// Paired Bluetooth devices to choose from. Pairing itself is done in the phone's settings.
class _DeviceSheet extends StatefulWidget {
  const _DeviceSheet();

  @override
  State<_DeviceSheet> createState() => _DeviceSheetState();
}

class _DeviceSheetState extends State<_DeviceSheet> with WidgetsBindingObserver {
  BluetoothState? _state;
  List<PairedDevice> _devices = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load(ask: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load(); // back from the settings
  }

  Future<void> _load({bool ask = false}) async {
    var state = await CarLink.bluetoothState();
    if (state == BluetoothState.denied && ask && await CarLink.askPermission()) state = await CarLink.bluetoothState();
    final devices = state == BluetoothState.ready ? await CarLink.pairedDevices() : const <PairedDevice>[];
    if (mounted) {
      setState(() {
        _state = state;
        _devices = devices;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const settings = OutlinedButton(onPressed: CarLink.openBluetoothSettings, child: Text('افتح إعدادات البلوتوث'));
    return ListView(
      shrinkWrap: true,
      padding: listEnd(context),
      children: [
        const BlockTitle('اختار القطعة', padding: EdgeInsets.fromLTRB(20, 0, 20, 12)),
        ...switch (_state) {
          null => const [
            Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
          BluetoothState.unsupported => const [EmptyNote(icon: Icons.bluetooth_disabled, title: 'هذا الجهاز ما بيه بلوتوث', text: 'استخدم قطعة واي فاي.')],
          BluetoothState.off => const [EmptyNote(icon: Icons.bluetooth_disabled, title: 'البلوتوث مطفي', text: 'شغّله وارجع هنا.', action: settings)],
          BluetoothState.denied => [
            EmptyNote(
              icon: Icons.lock_outline,
              title: 'التطبيق ما عنده إذن البلوتوث',
              text: 'انطيه إذن «الأجهزة القريبة» حتى يشوف القطعة. التطبيق ما يستخدم الموقع.',
              action: const FilledButton(onPressed: CarLink.openAppSettings, child: Text('افتح إعدادات التطبيق')),
            ),
          ],
          BluetoothState.ready => [
            if (_devices.isEmpty)
              const EmptyNote(icon: Icons.bluetooth_searching, title: 'ماكو أجهزة مقترنة', text: 'اقرن القطعة أول من إعدادات البلوتوث. اسمها غالباً OBDII، والرمز 1234 أو 0000.', action: settings)
            else ...[
              Rows(
                children: [
                  for (final d in _devices)
                    GlassRow(
                      onTap: () => Navigator.pop(context, d),
                      leading: IconTile(d.looksLikeAdapter ? Icons.car_repair : Icons.bluetooth, color: d.looksLikeAdapter ? context.palette.accent : null),
                      title: d.name.isEmpty ? ltr(d.address) : d.name,
                      line: ltr(d.address),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Text('ما تشوف قطعتك؟ اقرنها أول من إعدادات البلوتوث، والرمز غالباً 1234 أو 0000. القطع نوع BLE ما تطلع هنا.', style: context.text.bodySmall),
              ),
              const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: settings),
            ],
          ],
        },
      ],
    );
  }
}

class _WifiSheet extends StatefulWidget {
  const _WifiSheet();

  @override
  State<_WifiSheet> createState() => _WifiSheetState();
}

class _WifiSheetState extends State<_WifiSheet> {
  final _host = TextEditingController();
  final _port = TextEditingController();
  bool _filled = false;
  bool _wrong = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    _filled = true;
    final (host, port) = AppScope.of(context).store.wifiAddress;
    _host.text = host;
    _port.text = '$port';
  }

  @override
  void dispose() {
    _host.dispose();
    _port.dispose();
    super.dispose();
  }

  void _go() {
    final host = _host.text.trim();
    final port = int.tryParse(_port.text.trim());
    if (host.isEmpty || port == null || port < 1 || port > 65535) return setState(() => _wrong = true);
    Navigator.pop(context, (host, port));
  }

  @override
  Widget build(BuildContext context) {
    Widget field(String label, TextEditingController text, TextInputType keyboard, [String? error]) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6, left: 4, right: 4),
          child: Text(label, style: context.text.labelMedium!.copyWith(color: context.palette.ink2)),
        ),
        Semantics(
          label: label,
          child: TextField(
            controller: text,
            textDirection: TextDirection.ltr,
            keyboardType: keyboard,
            autocorrect: false,
            decoration: InputDecoration(errorText: error),
          ),
        ),
      ],
    );
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + MediaQuery.viewInsetsOf(context).bottom + MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('قطعة واي فاي', style: context.text.titleLarge),
          const SizedBox(height: 6),
          Text('اتصل أول بشبكة القطعة من إعدادات الواي فاي، اسمها مثل WiFi_OBDII. الموبايل يگول «بدون إنترنت»، وهذا طبيعي.', style: context.text.bodyMedium),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: field('العنوان (IP)', _host, TextInputType.url, _wrong ? 'تأكد من العنوان والمنفذ' : null)),
              const SizedBox(width: 10),
              Expanded(flex: 2, child: field('المنفذ (Port)', _port, TextInputType.number)),
            ],
          ),
          const SizedBox(height: 10),
          Text('هاي الأرقام تشتغل على أغلب القطع. لا تغيّرها إلا إذا كتاب القطعة يگول غيرها.', style: context.text.bodySmall),
          const SizedBox(height: 18),
          FilledButton(onPressed: _go, child: const Text('اتصل واقرا')),
        ],
      ),
    );
  }
}
