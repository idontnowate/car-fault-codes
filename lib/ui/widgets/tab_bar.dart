import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../glass.dart';
import '../theme.dart';
import 'page.dart';

/// The main tabs on a floating bar of glass. The bright pane slides to the chosen one.
class GlassTabBar extends StatelessWidget {
  const GlassTabBar({super.key, required this.tabs, required this.selected, required this.onSelected});
  final List<(IconData, IconData, String)> tabs;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final below = MediaQuery.paddingOf(context).bottom;
    final bar = Padding(
      // clear of the phone's own bar, and of the edge when there is none
      padding: EdgeInsets.fromLTRB(8, 4, 8, below > 30 ? below + 4 : (below > 0 ? below : 8)),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: DecoratedBox(
            decoration: GlassDecoration(GlassLook(top: Colors.transparent, bottom: Colors.transparent, rimTop: Colors.transparent, rimSide: Colors.transparent, rimBottom: Colors.transparent, rim: 0, shadow: p.bar.shadow), radius: 32),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: DecoratedBox(
                  decoration: GlassDecoration(GlassLook(base: p.bar.base, top: p.bar.top, bottom: p.bar.bottom, rimTop: p.bar.rimTop, rimSide: p.bar.rimSide, rimBottom: p.bar.rimBottom, rim: p.bar.rim), radius: 32),
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: AnimatedAlign(
                            duration: const Duration(milliseconds: 380),
                            curve: soft,
                            alignment: AlignmentDirectional(2 * selected / (tabs.length - 1) - 1, 0),
                            child: FractionallySizedBox(widthFactor: 1 / tabs.length, heightFactor: 1, child: DecoratedBox(decoration: GlassDecoration(p.picked, radius: 27))),
                          ),
                        ),
                        MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.3,
                          child: Material(
                            type: MaterialType.transparency,
                            child: Row(
                              children: [
                                for (final (i, (icon, chosenIcon, label)) in tabs.indexed)
                                  Expanded(
                                    child: Semantics(
                                      container: true,
                                      button: true,
                                      selected: i == selected,
                                      inMutuallyExclusiveGroup: true,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(27),
                                        onTap: () => onSelected(i),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(i == selected ? chosenIcon : icon, size: 22, color: i == selected ? p.accent : p.dim),
                                              const SizedBox(height: 2),
                                              FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: Text(label, maxLines: 1, style: context.text.labelSmall!.copyWith(fontSize: 11, height: 1.35, fontWeight: FontWeight.w600, color: i == selected ? p.ink : p.dim)),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return CustomPaint(painter: EdgePainter.bottom(p, MediaQuery.sizeOf(context)), child: bar);
  }
}
