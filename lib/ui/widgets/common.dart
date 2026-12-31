import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../glass.dart';
import '../theme.dart';
import 'page.dart';

/// A pane of glass that holds something, and gives a little when it can be pressed.
class Glass extends StatefulWidget {
  const Glass({super.key, required this.child, this.look, this.radius = 20, this.padding = EdgeInsets.zero, this.glow, this.onTap, this.takesFocus = true});
  final Widget child;

  /// the usual card when nothing is given
  final GlassLook? look;
  final double radius;
  final EdgeInsetsGeometry padding;

  /// coloured light in the corner
  final Color? glow;
  final VoidCallback? onTap;
  final bool takesFocus;

  @override
  State<Glass> createState() => _GlassState();
}

class _GlassState extends State<Glass> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final inside = Padding(padding: widget.padding, child: widget.child);
    final pane = DecoratedBox(
      decoration: GlassDecoration(widget.look ?? context.palette.card, radius: widget.radius, glow: widget.glow),
      child: Material(
        type: MaterialType.transparency,
        child: widget.onTap == null
            ? inside
            : InkWell(
                borderRadius: BorderRadius.circular(widget.radius),
                onTap: widget.onTap,
                canRequestFocus: widget.takesFocus,
                onHighlightChanged: (down) => setState(() => _down = down),
                child: inside,
              ),
      ),
    );
    return widget.onTap == null ? pane : AnimatedScale(scale: _down ? .975 : 1, duration: const Duration(milliseconds: 130), curve: Curves.easeOut, child: pane);
  }
}

/// A code always reads left to right, in the display typeface.
class CodeText extends StatelessWidget {
  const CodeText(this.code, {super.key, this.size = 17, this.color});
  final String code;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
        code,
        textDirection: TextDirection.ltr,
        style: TextStyle(fontFamily: mono, fontWeight: FontWeight.w600, fontSize: size, height: 1.2, letterSpacing: size * .03, color: color ?? context.palette.ink),
      );
}

/// Small square of glass behind an icon, a number or a code.
class Tile extends StatelessWidget {
  const Tile({super.key, required this.child, this.width = 42, this.height = 42, this.color});
  final Widget child;
  final double width;
  final double height;

  /// colour of what is inside, when it means something
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(color: color == null ? context.palette.tile : context.palette.tint(color!), borderRadius: BorderRadius.circular(13), border: Border.all(color: color == null ? context.palette.line : color!.withValues(alpha: .22))),
        child: FittedBox(fit: BoxFit.scaleDown, child: child),
      );
}

class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.color, this.size = 42});
  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) => Tile(width: size, height: size, color: color, child: Icon(icon, size: size * .52, color: color ?? context.palette.ink));
}

/// Number of a step.
class StepNumber extends StatelessWidget {
  const StepNumber(this.number, {super.key});
  final int number;

  @override
  Widget build(BuildContext context) => Tile(width: 30, height: 30, child: Text('$number', style: TextStyle(fontFamily: mono, fontWeight: FontWeight.w600, fontSize: 15, height: 1.2, color: context.palette.ink)));
}

/// Small round label in one colour.
class Tag extends StatelessWidget {
  const Tag(this.label, {super.key, this.color, this.icon});
  final String label;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: color == null ? p.tile : p.tint(color!), borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) Padding(padding: const EdgeInsetsDirectional.only(end: 5), child: Icon(icon, size: 15, color: color ?? p.ink2)),
          Flexible(child: Text(label, style: context.text.labelMedium!.copyWith(fontSize: 12, color: color ?? p.ink2, fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}

class SeverityTag extends StatelessWidget {
  const SeverityTag(this.severity, {super.key});
  final Severity severity;

  @override
  Widget build(BuildContext context) => Tag(severity.label, color: context.palette.of(severity));
}

/// Something to choose: a filter or an example.
class Pill extends StatelessWidget {
  const Pill({super.key, required this.child, required this.onTap, this.selected, this.hint});
  Pill.text(String label, {Key? key, required VoidCallback onTap, bool? selected}) : this(key: key, onTap: onTap, selected: selected, child: Text(label));
  final Widget child;
  final VoidCallback onTap;

  /// null when it is an action and not a choice
  final bool? selected;

  /// read aloud after the label
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      hint: hint,
      child: Glass(
        look: selected ?? false ? p.picked : p.quiet,
        radius: 99,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
        child: DefaultTextStyle.merge(style: context.text.labelMedium!.copyWith(height: 1.3, color: selected ?? true ? p.ink : p.dim), child: child),
      ),
    );
  }
}

/// A few choices side by side, one of them picked.
class Seg<T> extends StatelessWidget {
  const Seg({super.key, required this.options, required this.value, required this.onChanged});
  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final at = options.indexWhere((o) => o.$1 == value);
    return DecoratedBox(
      decoration: GlassDecoration(p.quiet, radius: 99),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 200),
                curve: soft,
                alignment: AlignmentDirectional(options.length < 2 ? 0 : 2 * at / (options.length - 1) - 1, 0),
                child: FractionallySizedBox(widthFactor: 1 / options.length, heightFactor: 1, child: DecoratedBox(decoration: GlassDecoration(p.picked, radius: 99))),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: Row(
                children: [
                  for (final (v, label) in options)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: v == value,
                        inMutuallyExclusiveGroup: true,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(99),
                          onTap: () => onChanged(v),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 42),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                              child: Center(child: Text(label, textAlign: TextAlign.center, style: context.text.titleSmall!.copyWith(height: 1.35, color: v == value ? p.ink : p.dim))),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A row of its own: something at the start, a title with a smaller line, and a mark at the end.
class GlassRow extends StatelessWidget {
  const GlassRow({super.key, this.leading, required this.title, this.line, this.trailing, this.onTap, this.glow, this.titleMaxLines, this.lineMaxLines});
  final Widget? leading;
  final String title;
  final String? line;

  /// an arrow when it opens something and nothing else is given
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? glow;
  final int? titleMaxLines;
  final int? lineMaxLines;

  @override
  Widget build(BuildContext context) => Glass(
        radius: 18,
        glow: glow,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 13)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: titleMaxLines, overflow: titleMaxLines == null ? null : TextOverflow.ellipsis, style: context.text.titleMedium!.copyWith(fontSize: 15)),
                  if (line != null) Text(line!, maxLines: lineMaxLines, overflow: lineMaxLines == null ? null : TextOverflow.ellipsis, style: context.text.bodySmall!.copyWith(height: 1.5)),
                ],
              ),
            ),
            if (trailing != null)
              Padding(padding: const EdgeInsetsDirectional.only(start: 8), child: trailing)
            else if (onTap != null)
              Padding(padding: const EdgeInsetsDirectional.only(start: 6), child: Icon(Icons.chevron_right, size: 20, color: context.palette.faint)),
          ],
        ),
      );
}

/// One code in a list.
class CodeTile extends StatelessWidget {
  const CodeTile({super.key, required this.entry, required this.onTap, this.note, this.trailing});
  final CodeEntry entry;
  final VoidCallback onTap;

  /// small line under the title, for example the make the meaning belongs to
  final String? note;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Glass(
        radius: 18,
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Tile(width: 76, height: 40, child: CodeText(entry.code, size: 16.5)),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.title, style: context.text.bodyMedium!.copyWith(fontWeight: FontWeight.w500, height: 1.5, color: context.palette.ink)),
                  const SizedBox(height: 7),
                  Wrap(
                    spacing: 9,
                    runSpacing: 5,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SeverityTag(entry.severity),
                      if (note != null) Text(note!, style: context.text.labelSmall),
                    ],
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing! else Padding(padding: const EdgeInsets.only(top: 9), child: Icon(Icons.chevron_right, size: 20, color: context.palette.faint)),
          ],
        ),
      );
}

/// Rows one under the other, with a little air between them.
class Rows extends StatelessWidget {
  const Rows({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            for (final (i, c) in children.indexed) Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : rowGap), child: c),
          ],
        ),
      );
}

const rowGap = 9.0;

/// Heading above a block of content.
class BlockTitle extends StatelessWidget {
  const BlockTitle(this.title, {super.key, this.note, this.padding = const EdgeInsets.fromLTRB(20, 26, 20, 10), this.action});
  final String title;
  final String? note;
  final EdgeInsets padding;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: padding,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(header: true, child: Text(title, style: context.text.titleLarge!.copyWith(fontSize: 17))),
                  if (note != null) Text(note!, style: context.text.bodySmall),
                ],
              ),
            ),
            ?action,
          ],
        ),
      );
}

/// A card as wide as the page.
class Block extends StatelessWidget {
  const Block({super.key, required this.child, this.padding = const EdgeInsets.all(17), this.tone, this.look, this.glow, this.radius = 22});
  final Widget child;
  final EdgeInsets padding;

  /// colour of a note
  final Color? tone;
  final GlassLook? look;
  final Color? glow;
  final double radius;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Glass(
          look: tone == null ? look : context.palette.note(tone!),
          radius: radius,
          glow: glow,
          child: Padding(padding: padding, child: SizedBox(width: double.infinity, child: child)),
        ),
      );
}

/// A card with only its title, until it is opened.
class Fold extends StatefulWidget {
  const Fold({super.key, required this.title, required this.builder, this.onOpen});
  final String title;
  final WidgetBuilder builder;
  final VoidCallback? onOpen;

  @override
  State<Fold> createState() => _FoldState();
}

class _FoldState extends State<Fold> with AutomaticKeepAliveClientMixin {
  bool _open = false;

  /// an opened one stays open when it is scrolled away
  @override
  bool get wantKeepAlive => _open;

  void _turn() {
    if (!_open) widget.onOpen?.call();
    setState(() => _open = !_open);
    updateKeepAlive();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Glass(
        radius: 18,
        child: Column(
          children: [
            Semantics(
              button: true,
              expanded: _open,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: _turn,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                  child: Row(
                    children: [
                      Expanded(child: Text(widget.title, style: context.text.titleSmall)),
                      AnimatedRotation(turns: _open ? .5 : 0, duration: const Duration(milliseconds: 220), curve: soft, child: Icon(Icons.expand_more, color: context.palette.faint)),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 240),
              curve: soft,
              alignment: Alignment.topCenter,
              child: _open ? Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), child: widget.builder(context)) : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}

/// The emblem of a make on a light plate: most emblems are made for a light ground.
class MakeLogo extends StatelessWidget {
  const MakeLogo(this.make, {super.key, this.width = 46, this.height = 46});
  final CarMake make;
  final double width;
  final double height;

  static String asset(String id) => 'assets/logos/$id.webp';

  @override
  Widget build(BuildContext context) {
    final side = width < height ? width : height;
    return ExcludeSemantics(
      child: Container(
        width: width,
        height: height,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: side * .15, vertical: side * .13),
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: context.palette.dark ? const [Color(0xFFFFFFFF), Color(0xFFE3E5EB)] : const [Color(0xFFFFFFFF), Color(0xFFF7F7F9)]),
          borderRadius: BorderRadius.circular(side * .27),
          border: context.palette.dark ? null : Border.all(color: context.palette.line),
        ),
        child: Image.asset(
          asset(make.id),
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
          errorBuilder: (_, _, _) => FittedBox(child: Text(make.monogram, textDirection: TextDirection.ltr, style: const TextStyle(fontFamily: mono, fontWeight: FontWeight.w600, fontSize: 18, color: Color(0xFF0B0B0C)))),
        ),
      ),
    );
  }
}

/// Shown when a list has nothing in it: what it is for and how to fill it.
class EmptyNote extends StatelessWidget {
  const EmptyNote({super.key, required this.icon, required this.title, required this.text, this.action});
  final IconData icon;
  final String title;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(32, 44, 32, 32),
        child: Column(
          children: [
            Glass(look: context.palette.hero, radius: 24, padding: const EdgeInsets.all(18), child: Icon(icon, size: 30, color: context.palette.ink2)),
            const SizedBox(height: 18),
            Text(title, style: context.text.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(text, style: context.text.bodySmall!.copyWith(fontSize: 14), textAlign: TextAlign.center),
            if (action != null) Padding(padding: const EdgeInsets.only(top: 20), child: action),
          ],
        ),
      );
}

/// Search field, the same on every page.
class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.controller, required this.hint, required this.onChanged, this.autofocus = false});
  final TextEditingController controller;
  final String hint;
  final VoidCallback onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return TextField(
      controller: controller,
      autofocus: autofocus,
      onChanged: (_) => onChanged(),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hint,
        fillColor: p.searchFill,
        prefixIcon: const Padding(padding: EdgeInsetsDirectional.only(start: 6), child: Icon(Icons.search)),
        border: GlassInputBorder(p.search, radius: 99),
        enabledBorder: GlassInputBorder(p.search, radius: 99),
        focusedBorder: GlassInputBorder(p.focus, radius: 99, ring: p.ring),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'مسح',
                style: bareIconButton,
                icon: const Icon(Icons.close),
                onPressed: () {
                  controller.clear();
                  onChanged();
                },
              ),
      ),
    );
  }
}

/// Keeps content readable on tablets and in landscape.
class PageWidth extends StatelessWidget {
  const PageWidth({super.key, required this.child, this.width = 680});
  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) => Align(alignment: Alignment.topCenter, child: ConstrainedBox(constraints: BoxConstraints(maxWidth: width), child: child));
}

/// Room at the end of a list, clear of the floating tabs and the phone's gesture bar.
EdgeInsets listEnd(BuildContext context, [double space = 24]) => EdgeInsets.only(bottom: space + MediaQuery.paddingOf(context).bottom);

/// Keeps a Latin word or a number in one piece inside an Arabic sentence.
String ltr(Object text) => '\u2066$text\u2069';

String plural(int n, String one, String two, String few, String many) => switch (n) {
      1 => one,
      2 => two,
      >= 3 && <= 10 => '$n $few',
      _ => '${thousands(n)} $many',
    };

String codesCount(int n) => plural(n, 'كود واحد', 'كودين', 'كودات', 'كود');

String thousands(int n) => n.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');
