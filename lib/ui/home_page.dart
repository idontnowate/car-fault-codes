import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/arabic.dart';
import '../data/models.dart';
import 'about_page.dart';
import 'anatomy.dart';
import 'car/car_page.dart';
import 'car/gallery.dart';
import 'code_page.dart';
import 'makes_page.dart';
import 'scope.dart';
import 'search_page.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/page.dart';

/// Start screen: type the code on a pad that only offers what can come next.
/// The phone keyboard is Arabic for most users, so the pad saves switching languages.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  String _code = '';
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  static bool accepts(String code, String ch) => switch (code.length) {
    0 => 'PCBU'.contains(ch),
    1 => '0123'.contains(ch),
    < 5 => '0123456789ABCDEF'.contains(ch),
    _ => false,
  };

  void _type(String ch) {
    // a full code that was already opened: start the next one
    final current = _code.length == 5 ? '' : _code;
    if (!accepts(current, ch)) return;
    HapticFeedback.selectionClick();
    setState(() => _code = current + ch);
    if (_code.length == 5) _open(_code);
  }

  void _erase() {
    if (_code.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() => _code = _code.substring(0, _code.length - 1));
  }

  void _open(String code) {
    final scope = AppScope.of(context);
    if (scope.db.lookup(code, scope.make).isEmpty) return; // the pane above says so
    openCode(context, code);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      _erase();
      return KeyEventResult.handled;
    }
    final ch = normalize(event.character ?? '').toUpperCase();
    if (ch.length != 1 || !'PCBU0123456789ADEF'.contains(ch)) return KeyEventResult.ignored;
    _type(ch);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => GlassPage(
    bar: false,
    body: Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, size) {
            final scale = MediaQuery.textScalerOf(context).scale(1);
            final end = listEnd(context, 0).bottom; // the floating tabs
            final height = size.maxHeight - end;
            final wide = size.maxWidth > 720 && size.maxWidth > height;
            // short screens and very large text: smaller pieces, and codes in one line of chips
            final short = !wide && height < 555 * scale;
            final tall = height > 655;
            // on small phones the codes that fit matter more while typing
            final tools = wide || tall && !short || _code.isEmpty || _code.length == 5;
            // the way into the 3D car: a pane with a picture where there is room for it, otherwise a button at the top
            final pane = !short && (wide ? height < 460 * scale || height > 600 : height > 580);
            // where only one of them fits, the pane is worth more than the names of the codes below it
            final low = pane && !wide && height < 638 + 420 * (scale - 1) && (_code.isEmpty || _code.length == 5);
            final car = AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: pane && (_code.isEmpty || _code.length == 5) ? _Models(low: low) : const SizedBox(width: double.infinity),
            );
            final screen = _Screen(code: _code, short: short, car: !pane, onClear: () => setState(() => _code = ''));
            final pad = _Pad(code: _code, onKey: _type, onErase: _erase, room: tall ? 2 : (short ? 0 : 1));
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: height < 460 * scale
                        ? ListView(
                            padding: EdgeInsets.only(bottom: end),
                            children: [
                              screen,
                              const _Tools(),
                              car,
                              _Suggestions(code: _code, compact: true),
                            ],
                          )
                        : Column(
                            children: [
                              screen,
                              const _Tools(),
                              car,
                              Expanded(child: _Suggestions(code: _code)),
                            ],
                          ),
                  ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.only(bottom: end),
                        child: pad,
                      ),
                    ),
                  ),
                ],
              );
            }
            if (short) {
              return ListView(
                padding: EdgeInsets.only(bottom: end),
                children: [
                  PageWidth(child: screen),
                  if (tools) const PageWidth(child: _Tools()),
                  PageWidth(child: car),
                  PageWidth(child: _Suggestions(code: _code, compact: true)),
                  PageWidth(child: pad),
                ],
              );
            }
            return Column(
              children: [
                PageWidth(child: screen),
                if (tools) const PageWidth(child: _Tools()),
                PageWidth(child: car),
                Expanded(
                  child: PageWidth(child: _Suggestions(code: _code, compact: low)),
                ),
                PageWidth(child: pad),
                SizedBox(height: end),
              ],
            );
          },
        ),
      ),
    ),
  );
}

/// The name of the app, and a pane of glass with the five characters and what they mean so far.
class _Screen extends StatelessWidget {
  const _Screen({required this.code, required this.onClear, required this.short, required this.car});
  final String code;
  final VoidCallback onClear;
  final bool short;

  /// with a button for the 3D car
  final bool car;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final scope = AppScope.of(context);
    final found = code.length == 5 ? scope.db.lookup(code, scope.make) : null;
    final missing = found?.isEmpty ?? false;
    final piece = dissect(code).lastOrNull;
    final (String lead, String line) = missing
        ? ('$code مو موجود بالقاعدة', 'تأكد من الكود، أو جرّب كود قريب منه من القائمة تحت.')
        : code.isEmpty
        ? ('اكتب كود العطل', 'مثل ما يطلع بجهاز الفحص: حرف وبعده أربع خانات.')
        : found != null
        ? (found.entry?.ar ?? 'كود خاص، معناه حسب الماركة', 'اضغط على الكود حتى ترجع تفتح الشرح.')
        : (piece!.meaning, piece.title);
    return Column(
      children: [
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(16, short ? 0 : 6, 13, short ? 0 : 6),
          child: Row(
            children: [
              Expanded(child: Text('كاشف الأعطال', style: context.text.titleLarge!.copyWith(fontSize: 20))),
              if (car) IconButton(tooltip: 'مجسم السيارة', onPressed: () => openCar(context), icon: const Icon(Icons.view_in_ar_rounded)),
              IconButton(
                tooltip: 'الإعدادات وعن التطبيق',
                onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const AboutPage())),
                icon: const Icon(Icons.tune_rounded),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Glass(
            look: p.hero,
            radius: short ? 24 : 28,
            glow: code.isEmpty ? null : p.glow(systemColors[code[0]]!),
            padding: EdgeInsets.fromLTRB(short ? 10 : 14, short ? 10 : 14, short ? 10 : 14, short ? 6 : 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  container: true,
                  liveRegion: true,
                  label: code.isEmpty ? 'خانات الكود فارغة' : 'الكود ${code.split('').join(' ')}',
                  button: code.length == 5 && !missing,
                  excludeSemantics: true,
                  child: GestureDetector(
                    onTap: code.length == 5 && !missing ? () => openCode(context, code) : null,
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        children: [
                          for (var i = 0; i < 5; i++) ...[
                            if (i > 0) SizedBox(width: i == 1 ? 13 : 7),
                            Expanded(
                              child: _Cell(char: i < code.length ? code[i] : null, active: i == code.length, wrong: missing, height: short ? 52 : 66),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: short ? 7 : 12),
                SizedBox(
                  height: MediaQuery.textScalerOf(context).scale(48) + 2,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(width: 4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lead,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.titleMedium!.copyWith(color: missing ? p.severity[1] : p.ink),
                            ),
                            Text(line, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
                          ],
                        ),
                      ),
                      if (code.isNotEmpty) TextButton(onPressed: onClear, child: const Text('كود جديد')),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.char, required this.active, required this.wrong, required this.height});
  final String? char;
  final bool active;
  final bool wrong;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final edge = wrong ? p.severity[1] : (active ? p.accent : p.line);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? p.accent.withValues(alpha: p.dark ? .1 : .08) : p.tile,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: edge.withValues(alpha: active ? .85 : edge.a),
          width: active ? 1.6 : 1,
        ),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (child, move) => FadeTransition(
          opacity: move,
          child: ScaleTransition(scale: move.drive(Tween(begin: .6, end: 1)), child: child),
        ),
        child: char == null
            ? Container(
                key: const ValueKey(''),
                width: 16,
                height: 3,
                decoration: BoxDecoration(color: active ? p.accent : p.faint.withValues(alpha: .4), borderRadius: BorderRadius.circular(2)),
              )
            : Text(
                char!,
                key: ValueKey(char),
                textScaler: TextScaler.noScaling,
                style: TextStyle(fontFamily: mono, fontWeight: FontWeight.w600, fontSize: height * .54, height: 1.1, color: p.ink),
              ),
      ),
    );
  }
}

/// Which car, and searching by words.
class _Tools extends StatelessWidget {
  const _Tools();

  @override
  Widget build(BuildContext context) {
    final make = AppScope.of(context).make;
    Widget tool({required Widget leading, required String title, required String line, required VoidCallback onTap, Color? glow}) => Glass(
      radius: 20,
      glow: glow,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleSmall),
                Text(line, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.labelSmall),
              ],
            ),
          ),
        ],
      ),
    );
    final car = tool(
      leading: make == null ? const IconTile(Icons.directions_car_filled_outlined, size: 38) : MakeLogo(make, width: 38, height: 38),
      title: make?.ar ?? 'كل السيارات',
      line: make == null ? 'اختار سيارتك' : 'تبديل السيارة',
      glow: make == null ? null : context.palette.glow(makeColor(make.id), .8),
      onTap: () => pickMake(context),
    );
    final search = tool(
      leading: const IconTile(Icons.search, size: 38),
      title: 'بحث بالكلام',
      line: 'بخاخ، گير، حرارة…',
      onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const SearchPage())),
    );
    // large letters need the whole width
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.35;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: stacked
          ? Column(children: [car, const SizedBox(height: 8), search])
          : Row(
              children: [
                Expanded(child: car),
                const SizedBox(width: 10),
                Expanded(child: search),
              ],
            ),
    );
  }
}

/// The ways into the 3D: the whole car, and its parts from inside. The pictures are photos of the models, so that this screen stays light.
class _Models extends StatelessWidget {
  const _Models({this.low = false});

  /// for a screen with little room
  final bool low;

  @override
  Widget build(BuildContext context) {
    final p = context.palette, height = low ? 34.0 : 52.0;
    Widget door(String title, List<Widget> pictures, VoidCallback onTap) => Expanded(
          child: Glass(
            radius: 20,
            look: p.hero,
            glow: p.glow(p.accent, .5),
            onTap: onTap,
            padding: EdgeInsets.fromLTRB(9, low ? 5 : 8, 9, low ? 5 : 7),
            child: Column(
              children: [
                SizedBox(height: height, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: pictures)),
                SizedBox(height: low ? 1 : 3),
                FittedBox(fit: BoxFit.scaleDown, child: Text(title, maxLines: 1, style: context.text.titleSmall)),
              ],
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        children: [
          door('مجسم السيارة 3D', [Image.asset('assets/car/${p.dark ? 'dark' : 'light'}.webp', height: height, fit: BoxFit.contain, excludeFromSemantics: true)], () => openCar(context)),
          const SizedBox(width: rowGap),
          door('القطع من داخل', [for (final id in const ['turbo', 'injector', 'gears']) Flexible(child: PartThumb(id, width: height * 1.3, height: height))], () => openGallery(context)),
        ],
      ),
    );
  }
}

/// Codes met most often in the workshop, shown until the user has opened some.
const _common = ['P0420', 'P0300', 'P0171', 'P0442', 'P0128', 'P0135', 'P0401', 'P0700', 'P0335', 'P0562'];

/// Codes that fit what is typed so far, or the ones opened lately.
class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.code, this.compact = false});
  final String code;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    var list = <CodeEntry>[];
    var title = '';
    if (code.isEmpty || code.length == 5 && !scope.db.lookup(code, scope.make).isEmpty) {
      list = [for (final id in scope.store.history.take(12)) ?scope.db.byId(id)];
      title = 'آخر الكودات اللي فتحتها';
      if (list.isEmpty) {
        list = [for (final c in _common) ?scope.db.entry('generic', c)];
        title = 'كودات تتكرر هواية';
      }
    } else if (code.length >= 2) {
      final prefix = code.substring(0, code.length.clamp(2, 4));
      list = scope.db.startingWith(prefix, scope.make);
      title = 'كودات تبدي بـ ${ltr(prefix)}';
    }
    final seen = <String>{};
    list = [
      for (final e in list)
        if (seen.add(e.code)) e,
    ];
    final scaler = MediaQuery.textScalerOf(context);
    final chips = scaler.scale(18) + 24;
    // always the same height, so that the keys below stay in place while typing
    Widget box(Widget child) => compact ? SizedBox(height: scaler.scale(19) + 12 + chips, child: child) : child;
    if (list.isEmpty) {
      return box(
        Padding(
          padding: EdgeInsets.fromLTRB(20, compact ? 8 : 14, 20, 0),
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: Text(
              code.isEmpty ? '' : systems[code[0]]!.$2,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodyMedium!.copyWith(color: context.palette.dim),
            ),
          ),
        ),
      );
    }
    final heading = Padding(
      padding: EdgeInsets.fromLTRB(20, compact ? 7 : 13, 20, compact ? 4 : 7),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(title, style: context.text.labelMedium!.copyWith(color: context.palette.dim)),
      ),
    );
    if (compact) {
      return LayoutBuilder(
        builder: (context, room) => box(
          Column(
            children: [
              Expanded(child: room.maxHeight < scaler.scale(19) + 12 + chips ? const SizedBox() : heading),
              SizedBox(
                height: chips,
                child: ListView(
                  key: PageStorageKey('chips $title'),
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final e in list)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: Pill(hint: e.ar, onTap: () => openCode(context, e.code), child: CodeText(e.code, size: 15)),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      children: [
        heading,
        Expanded(
          child: SoftEnds(
            child: ListView.separated(
              key: PageStorageKey('suggestions $title'),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 7),
              itemBuilder: (context, i) => Glass(
                radius: 16,
                onTap: () => openCode(context, list[i].code),
                padding: const EdgeInsets.fromLTRB(9, 8, 14, 8),
                child: Row(
                  children: [
                    Tile(width: 70, height: 33, child: CodeText(list[i].code, size: 15.5)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(list[i].ar, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.bodyMedium!.copyWith(fontSize: 14, height: 1.4)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Pad extends StatelessWidget {
  const _Pad({required this.code, required this.onKey, required this.onErase, required this.room});
  final String code;
  final ValueChanged<String> onKey;
  final VoidCallback onErase;

  /// how large the keys can be: 0, 1 or 2
  final int room;

  @override
  Widget build(BuildContext context) => Padding(padding: EdgeInsets.fromLTRB(16, 0, 16, room == 0 ? 4 : 8), child: code.isEmpty || code.length == 5 ? _letters(context) : _digits(context));

  Widget _letters(BuildContext context) => Column(
    children: [
      for (final row in const ['PC', 'BU'])
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, l) in row.split('').indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: _Key(
                        onTap: () => onKey(l),
                        semantic: '$l، ${systems[l]!.$1}',
                        glow: systemColors[l],
                        radius: 22,
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: const [4.0, 8.0, 14.0][room], horizontal: 10),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CodeText(l, size: room == 0 ? 28 : 34),
                              const SizedBox(height: 3),
                              Text(
                                systems[l]!.$1,
                                textAlign: TextAlign.center,
                                textDirection: TextDirection.rtl,
                                style: context.text.titleSmall!.copyWith(color: context.palette.ink2),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
    ],
  );

  Widget _digits(BuildContext context) {
    final p = context.palette;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          for (final row in const ['123AB', '456CD', '789EF', '0<'])
            Padding(
              padding: EdgeInsets.only(top: room == 0 ? 6 : 8),
              child: Row(
                children: [
                  for (final (i, ch) in row.split('').indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      flex: ch == '0' ? 3 : (ch == '<' ? 2 : 1),
                      child: SizedBox(
                        height: const [48.0, 50.0, 57.0][room],
                        child: ch == '<'
                            ? _Key(
                                onTap: onErase,
                                semantic: 'مسح',
                                quiet: true,
                                child: Icon(Icons.backspace_outlined, color: p.ink2),
                              )
                            : _Key(
                                onTap: HomePageState.accepts(code, ch) ? () => onKey(ch) : null,
                                semantic: ch,
                                quiet: 'ABCDEF'.contains(ch),
                                child: CodeText(ch, size: 23, color: HomePageState.accepts(code, ch) ? p.ink : p.faint.withValues(alpha: .4)),
                              ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.onTap, required this.semantic, required this.child, this.quiet = false, this.glow, this.radius = 17});
  final VoidCallback? onTap;
  final String semantic;
  final Widget child;
  final bool quiet;
  final Color? glow;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: semantic,
      excludeSemantics: true,
      onTap: onTap,
      child: Glass(
        look: onTap == null ? p.off : (quiet ? p.quiet : p.raised),
        radius: radius,
        glow: glow == null ? null : p.glow(glow!, .8),
        onTap: onTap,
        takesFocus: false,
        child: Center(child: child),
      ),
    );
  }
}
