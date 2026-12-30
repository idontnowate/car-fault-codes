import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/make_colors.dart';
import '../data/models.dart';
import 'glass.dart';
import 'widgets/page.dart';

/// A coloured light on the page background: centre and size as shares of the screen.
class Glow {
  const Glow(this.x, this.y, this.width, this.height, this.color);
  final double x, y, width, height;
  final Color color;
}

/// The look of the whole app: graphite and glass. The interface itself is black and white,
/// colour comes from the lights behind it. Dark is the usual mode, light follows the same rules.
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.dark,
    required this.page,
    required this.sheet,
    required this.ink,
    required this.ink2,
    required this.dim,
    required this.faint,
    required this.line,
    required this.dots,
    required this.glows,
    required this.accent,
    required this.link,
    required this.tile,
    required this.card,
    required this.hero,
    required this.raised,
    required this.quiet,
    required this.picked,
    required this.bar,
    required this.solid,
    required this.onSolid,
    required this.off,
    required this.search,
    required this.searchFill,
    required this.field,
    required this.fieldFill,
    required this.focus,
    required this.ring,
    required this.severity,
    required this.glowStrength,
  });

  final bool dark;
  final Color page;

  /// dialogs and what slides up from below
  final Color sheet;

  /// text, from strong to weak
  final Color ink, ink2, dim, faint;
  final Color line;
  final Color dots;
  final List<Glow> glows;

  /// turquoise, for the chosen tab, cursors and marks
  final Color accent;

  /// the same turquoise, readable as text
  final Color link;

  /// small square behind a number, an icon or a code
  final Color tile;

  final GlassLook card, hero, raised, quiet, picked, bar, solid, off, search, field, focus;
  final Color onSolid, searchFill, fieldFill, ring;

  /// text and icon colour for each [Severity]
  final List<Color> severity;

  /// how strong a coloured light is inside a card
  final double glowStrength;

  Color of(Severity s) => severity[s.index];

  /// background of a small label in the colour of [c]
  Color tint(Color c) => c.withValues(alpha: dark ? .15 : .1);

  /// a note in the colour of [c]
  GlassLook note(Color c) => GlassLook(
        top: c.withValues(alpha: dark ? .16 : .13),
        bottom: c.withValues(alpha: dark ? .05 : .06),
        rimTop: c.withValues(alpha: dark ? .42 : .34),
        rimSide: c.withValues(alpha: .26),
        rimBottom: c.withValues(alpha: .22),
      );

  Color glow(Color c, [double strength = 1]) => c.withValues(alpha: glowStrength * strength);

  static const _w = Color(0xFFFFFFFF);

  static const darkMode = Palette(
    dark: true,
    page: Color(0xFF050608),
    sheet: Color(0xFF14151A),
    ink: Color(0xFFF5F5F7),
    ink2: Color(0xFFD9DAE0),
    dim: Color(0xFFAEB0BB),
    faint: Color(0xFF9A9DA8),
    line: Color(0x17FFFFFF),
    dots: Color(0x0EFFFFFF),
    glows: [
      Glow(.95, .04, .48, .30, Color(0x6B0EA5E9)),
      Glow(0, .62, .55, .34, Color(0x6BA855F7)),
      Glow(.62, .40, .40, .24, Color(0x3814B8A6)),
      Glow(1, .98, .50, .26, Color(0x3822D3EE)),
      Glow(.10, 1, .40, .22, Color(0x388B5CF6)),
    ],
    accent: Color(0xFF22D3EE),
    link: Color(0xFF67E8F9),
    tile: Color(0x14FFFFFF),
    card: GlassLook(top: Color(0x0DFFFFFF), bottom: Color(0x0BFFFFFF), rimTop: Color(0x2BFFFFFF), rimSide: Color(0x17FFFFFF), rimBottom: Color(0x17FFFFFF)),
    hero: GlassLook(base: Color(0x38282830), top: Color(0x1AFFFFFF), bottom: Color(0x08FFFFFF), rimTop: Color(0x73FFFFFF), rimSide: Color(0x24FFFFFF), rimBottom: Color(0x2EFFFFFF), rim: 1.2),
    raised: GlassLook(top: Color(0x1FFFFFFF), bottom: Color(0x0AFFFFFF), rimTop: Color(0x99FFFFFF), rimSide: Color(0x33FFFFFF), rimBottom: Color(0x33FFFFFF), rim: 1.2),
    quiet: GlassLook.flat(Color(0x0DFFFFFF), Color(0x17FFFFFF)),
    picked: GlassLook(top: Color(0x38FFFFFF), bottom: Color(0x12FFFFFF), rimTop: Color(0x8CFFFFFF), rimSide: Color(0x1FFFFFFF), rimBottom: Color(0x26FFFFFF), rim: 1.2),
    bar: GlassLook(
      base: Color(0xB8101014),
      top: Color(0x1AFFFFFF),
      bottom: Color(0x08FFFFFF),
      rimTop: Color(0x80FFFFFF),
      rimSide: Color(0x24FFFFFF),
      rimBottom: Color(0x33FFFFFF),
      rim: 1.2,
      shadow: [BoxShadow(offset: Offset(0, 18), blurRadius: 36, color: Color(0x8C000000))],
    ),
    solid: GlassLook(top: Color(0xF7FFFFFF), bottom: Color(0xF0DCDDE3), rimTop: _w, rimSide: Color(0x00FFFFFF), rimBottom: Color(0x00FFFFFF)),
    onSolid: Color(0xFF050608),
    off: GlassLook.flat(Color(0x08FFFFFF), Color(0x0DFFFFFF)),
    search: GlassLook(top: Color(0x00FFFFFF), bottom: Color(0x00FFFFFF), rimTop: Color(0x99FFFFFF), rimSide: Color(0x24FFFFFF), rimBottom: Color(0x33FFFFFF), rim: 1.2),
    searchFill: Color(0x59000000),
    field: GlassLook.flat(Color(0x00FFFFFF), Color(0x24FFFFFF)),
    fieldFill: Color(0x0FFFFFFF),
    focus: GlassLook.flat(Color(0x00FFFFFF), Color(0x73FFFFFF)),
    ring: Color(0x1AFFFFFF),
    severity: [Color(0xFF34D399), Color(0xFFFCD34D), Color(0xFFFB923C), Color(0xFFFB7185)],
    glowStrength: .34,
  );

  static const lightMode = Palette(
    dark: false,
    page: Color(0xFFF2F2F4),
    sheet: Color(0xFFF8F8FA),
    ink: Color(0xFF0B0B0C),
    ink2: Color(0xFF2C2C30),
    dim: Color(0xFF55565D),
    faint: Color(0xFF62636B),
    line: Color(0x14000000),
    dots: Color(0x0F000000),
    glows: [
      Glow(.95, .04, .48, .30, Color(0x2E0EA5E9)),
      Glow(0, .62, .55, .34, Color(0x29A855F7)),
      Glow(.62, .40, .40, .24, Color(0x1A14B8A6)),
      Glow(1, .98, .50, .26, Color(0x1A22D3EE)),
      Glow(.10, 1, .40, .22, Color(0x1A8B5CF6)),
    ],
    accent: Color(0xFF0891B2),
    link: Color(0xFF0E7490),
    tile: Color(0x0D000000),
    card: GlassLook(
      top: Color(0xD1FFFFFF),
      bottom: Color(0xC7FFFFFF),
      rimTop: Color(0x12000000),
      rimSide: Color(0x12000000),
      rimBottom: Color(0x17000000),
      shadow: [BoxShadow(offset: Offset(0, 6), blurRadius: 18, color: Color(0x0D000000))],
    ),
    hero: GlassLook(
      top: Color(0xEBFFFFFF),
      bottom: Color(0xB8FFFFFF),
      rimTop: Color(0x0F000000),
      rimSide: Color(0x12000000),
      rimBottom: Color(0x1A000000),
      shadow: [BoxShadow(offset: Offset(0, 10), blurRadius: 26, color: Color(0x12000000))],
    ),
    raised: GlassLook(top: Color(0xF2FFFFFF), bottom: Color(0xA8FFFFFF), rimTop: Color(0x14000000), rimSide: Color(0x1A000000), rimBottom: Color(0x24000000)),
    quiet: GlassLook.flat(Color(0x99FFFFFF), Color(0x14000000)),
    picked: GlassLook(top: Color(0x14000000), bottom: Color(0x0F000000), rimTop: Color(0x1F000000), rimSide: Color(0x1A000000), rimBottom: Color(0x14000000)),
    bar: GlassLook(
      top: Color(0xE0FFFFFF),
      bottom: Color(0xC7FFFFFF),
      rimTop: _w,
      rimSide: Color(0x14000000),
      rimBottom: Color(0x1F000000),
      shadow: [BoxShadow(offset: Offset(0, 12), blurRadius: 30, color: Color(0x1F000000))],
    ),
    solid: GlassLook(top: Color(0xFF2A2A2E), bottom: Color(0xFF0B0B0C), rimTop: Color(0x4DFFFFFF), rimSide: Color(0x00FFFFFF), rimBottom: Color(0x00FFFFFF)),
    onSolid: _w,
    off: GlassLook.flat(Color(0x08000000), Color(0x0A000000)),
    search: GlassLook(top: Color(0x00FFFFFF), bottom: Color(0x00FFFFFF), rimTop: Color(0x14000000), rimSide: Color(0x1A000000), rimBottom: Color(0x1F000000)),
    searchFill: Color(0xB3FFFFFF),
    field: GlassLook.flat(Color(0x00FFFFFF), Color(0x1F000000)),
    fieldFill: Color(0x0A000000),
    focus: GlassLook.flat(Color(0x00FFFFFF), Color(0x80000000)),
    ring: Color(0x14000000),
    severity: [Color(0xFF047857), Color(0xFF8A5A00), Color(0xFFC2410C), Color(0xFFB91C1C)],
    glowStrength: .22,
  );

  /// icons of the phone's own bars
  SystemUiOverlayStyle get overlay => (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        systemNavigationBarContrastEnforced: false,
      );

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(Palette? other, double t) => other == null || t < .5 ? this : other;
}

/// The light that goes with each group of codes.
const systemColors = {'P': Color(0xFF22D3EE), 'C': Color(0xFFA855F7), 'B': Color(0xFFFBBF24), 'U': Color(0xFF34D399)};

/// The light behind the emblem of a make.
Color makeColor(String id) => Color(makeColors[id] ?? 0xFF9FB1CC);

extension PaletteOf on BuildContext {
  Palette get palette => Theme.of(this).extension<Palette>()!;
  TextTheme get text => Theme.of(this).textTheme;
}

const mono = 'PlexMono';

final darkTheme = _build(Palette.darkMode);
final lightTheme = _build(Palette.lightMode);

/// A button of glass that gives a little when it is pressed.
ButtonStyle glassButton(Palette p, GlassLook look, Color color, {double radius = 99}) => ButtonStyle(
      backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
      shadowColor: const WidgetStatePropertyAll(Colors.transparent),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      elevation: const WidgetStatePropertyAll(0),
      side: const WidgetStatePropertyAll(BorderSide.none),
      foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? p.faint : color),
      iconColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? p.faint : color),
      backgroundBuilder: (context, states, child) => AnimatedScale(
        scale: states.contains(WidgetState.pressed) ? .96 : 1,
        duration: const Duration(milliseconds: 120),
        child: DecoratedBox(
          decoration: GlassDecoration(states.contains(WidgetState.disabled) ? p.off : look, radius: radius),
          child: states.contains(WidgetState.focused) || states.contains(WidgetState.hovered)
              ? DecoratedBox(decoration: BoxDecoration(color: color.withValues(alpha: .06), borderRadius: BorderRadius.circular(radius)), child: child)
              : child,
        ),
      ),
    );

/// An icon button without the round glass, for use inside fields and rows.
final bareIconButton = ButtonStyle(backgroundBuilder: (_, _, child) => child ?? const SizedBox.shrink());

ThemeData _build(Palette p) {
  final brightness = p.dark ? Brightness.dark : Brightness.light;
  final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF22D3EE), brightness: brightness).copyWith(
    primary: p.link,
    onPrimary: p.page,
    secondary: p.link,
    surface: p.page,
    onSurface: p.ink,
    onSurfaceVariant: p.dim,
    surfaceContainerLowest: p.page,
    surfaceContainerLow: p.sheet,
    surfaceContainer: p.sheet,
    surfaceContainerHigh: p.sheet,
    surfaceContainerHighest: p.sheet,
    surfaceTint: Colors.transparent,
    outline: p.line,
    outlineVariant: p.line,
    error: p.severity[3],
  );
  TextStyle style(double size, FontWeight weight, double height, [Color? color]) =>
      TextStyle(fontFamily: 'PlexArabic', fontSize: size, fontWeight: weight, height: height, color: color ?? p.ink, letterSpacing: 0);
  final text = TextTheme(
    displaySmall: style(26, FontWeight.w700, 1.35),
    headlineSmall: style(21, FontWeight.w700, 1.5),
    titleLarge: style(18, FontWeight.w700, 1.45),
    titleMedium: style(16, FontWeight.w600, 1.5),
    titleSmall: style(14, FontWeight.w600, 1.5),
    bodyLarge: style(16, FontWeight.w400, 1.75, p.ink2),
    bodyMedium: style(15, FontWeight.w400, 1.65, p.ink2),
    bodySmall: style(13, FontWeight.w400, 1.6, p.dim),
    labelLarge: style(15, FontWeight.w600, 1.4),
    labelMedium: style(13, FontWeight.w600, 1.4),
    labelSmall: style(12, FontWeight.w500, 1.4, p.faint),
  );
  final base = ThemeData(brightness: brightness, colorScheme: scheme, fontFamily: 'PlexArabic', useMaterial3: true);
  final size = WidgetStatePropertyAll(text.labelLarge);
  const large = WidgetStatePropertyAll(Size(64, 50));
  const inside = WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20, vertical: 10));
  return base.copyWith(
    textTheme: text,
    scaffoldBackgroundColor: p.page,
    extensions: [p],
    splashFactory: InkRipple.splashFactory,
    splashColor: p.ink.withValues(alpha: .06),
    highlightColor: p.ink.withValues(alpha: .04),
    hoverColor: p.ink.withValues(alpha: .03),
    focusColor: p.ink.withValues(alpha: .08),
    // iPhones keep their own, with the swipe back
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: RisePageTransitions(),
        TargetPlatform.linux: RisePageTransitions(),
        TargetPlatform.windows: RisePageTransitions(),
        TargetPlatform.macOS: RisePageTransitions(),
      },
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: Colors.transparent,
      foregroundColor: p.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      toolbarHeight: 60,
      titleTextStyle: text.titleLarge,
      systemOverlayStyle: p.overlay,
    ),
    dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
    listTileTheme: ListTileThemeData(titleTextStyle: text.titleMedium, subtitleTextStyle: text.bodySmall, iconColor: p.dim),
    filledButtonTheme: FilledButtonThemeData(style: glassButton(p, p.solid, p.onSolid).copyWith(textStyle: size, minimumSize: large, padding: inside)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: glassButton(p, p.raised, p.ink).copyWith(textStyle: size, minimumSize: large, padding: inside)),
    iconButtonTheme: IconButtonThemeData(
      style: glassButton(p, p.raised, p.ink).copyWith(fixedSize: const WidgetStatePropertyAll(Size(42, 42)), minimumSize: const WidgetStatePropertyAll(Size(42, 42)), iconSize: const WidgetStatePropertyAll(21), padding: const WidgetStatePropertyAll(EdgeInsets.zero)),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: p.link, minimumSize: const Size(48, 44), textStyle: text.labelLarge!.copyWith(fontSize: 14), shape: const StadiumBorder()),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: p.fieldFill,
      hintStyle: text.bodyMedium!.copyWith(color: p.faint),
      prefixIconColor: p.ink2,
      suffixIconColor: p.dim,
      errorMaxLines: 2,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: GlassInputBorder(p.field, radius: 14),
      enabledBorder: GlassInputBorder(p.field, radius: 14),
      focusedBorder: GlassInputBorder(p.focus, radius: 14, ring: p.ring),
      errorBorder: GlassInputBorder(GlassLook.flat(p.fieldFill, p.severity[3]), radius: 14),
      focusedErrorBorder: GlassInputBorder(GlassLook.flat(p.fieldFill, p.severity[3]), radius: 14, ring: p.ring),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.dark ? const Color(0xFFF1F1F4) : const Color(0xFF1C1C1F),
      contentTextStyle: text.bodyMedium!.copyWith(color: p.dark ? const Color(0xFF0B0B0C) : Colors.white, fontWeight: FontWeight.w500),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.sheet,
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyMedium,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28), side: BorderSide(color: p.line)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.sheet,
      showDragHandle: true,
      dragHandleColor: p.ink.withValues(alpha: .22),
      shape: RoundedRectangleBorder(borderRadius: const BorderRadius.vertical(top: Radius.circular(32)), side: BorderSide(color: p.line)),
    ),
  );
}
