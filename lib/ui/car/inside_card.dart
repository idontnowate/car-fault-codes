import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../car/inside/links.dart';
import '../../car/inside/parts.dart';
import '../../data/models.dart';
import '../scope.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'garage.dart';
import 'inside_page.dart';
import 'photo.dart';
import 'place_card.dart';
import 'view.dart';

/// The part of a code cut open, with the piece glowing in it that the code points to first. It is a still picture:
/// one car that moves is enough for a page.
class InsideCard extends StatefulWidget {
  const InsideCard({super.key, required this.entry});
  final CodeEntry entry;

  @override
  State<InsideCard> createState() => _InsideCardState();
}

class _InsideCardState extends State<InsideCard> with AutomaticKeepAliveClientMixin {
  /// the part of the code, and others that belong to the same trouble
  late List<String> _parts;
  Opened? _part;
  List<int> _suspects = const [];
  bool _begun = false;

  /// its picture is not made again when the page scrolls back to it
  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_begun) return;
    _begun = true;
    final db = AppScope.of(context).db, fault = Fault(db, widget.entry);
    _parts = partsFor(db.part(widget.entry).id, fail: fault.fail, title: widget.entry.ar);
    void come(Opened part) {
      _part = part;
      _suspects = suspectsOf(db, part, fault);
    }

    if (Workshop.ready(_parts.first) case final part?) return come(part);
    Workshop.get(_parts.first).then((part) {
      if (mounted) setState(() => come(part));
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final part = _part, inside = insides[_parts.first]!, text = context.text;
    void open([int? piece]) => openInside(context, inside.id, entry: widget.entry, piece: piece);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BlockTitle('القطعة من داخل', note: part != null && _suspects.isEmpty ? null : 'الجزء اللي يلمع هو أول واحد تشك بيه.'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Glass(
            radius: 24,
            look: context.palette.hero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 218,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Semantics(
                        image: true,
                        label: '${inside.name} مقطوعة من النص${part == null || _suspects.isEmpty ? '' : '، والجزء المضوي بيها هو ${part.bits[_suspects.first].name}'}',
                        child: InkWell(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                          onTap: open,
                          child: part == null ? null : PartPicture(part: part, hot: _suspects),
                        ),
                      ),
                      PositionedDirectional(bottom: 10, end: 10, child: LargerButton(open)),
                    ],
                  ),
                ),
                Divider(height: 1, color: context.palette.line),
                Padding(
                  padding: const EdgeInsets.fromLTRB(17, 14, 17, 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(inside.name, style: text.titleMedium!.copyWith(fontSize: 16, fontWeight: FontWeight.w700)),
                      if (part != null && _suspects.isNotEmpty) ...[
                        Text('ابدي بالأول:', style: text.bodyMedium),
                        const SizedBox(height: 3),
                        for (final i in _suspects) SuspectRow(number: i + 1, bit: part.bits[i], onTap: () => open(i)),
                      ] else
                        Text(inside.works, style: text.bodyMedium),
                      const SizedBox(height: 9),
                      OutlinedButton.icon(onPressed: open, icon: const Icon(Icons.view_in_ar_rounded, size: 18), label: Text('افتحها وشوف ${piecesCount(inside.id)}')),
                      if (_parts.length > 1) ...[
                        const SizedBox(height: 15),
                        Text('قطع ثانية إلها علاقة', style: text.labelMedium!.copyWith(color: context.palette.dim)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [for (final id in _parts.skip(1)) Pill.text(insides[id]!.name, onTap: () => openInside(context, id, entry: widget.entry))],
                        ),
                      ],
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

/// An opened part drawn once, with the numbers of the [hot] pieces beside it.
class PartPicture extends StatefulWidget {
  const PartPicture({super.key, required this.part, required this.hot});
  final Opened part;
  final List<int> hot;

  @override
  State<PartPicture> createState() => _PartPictureState();
}

class _PartPictureState extends State<PartPicture> {
  Photo? _photo;
  (Size, double, bool)? _asked;

  /// room for the numbers at both sides
  static const _side = 38.0;

  void _take(Size size, double ratio, bool dark) {
    final key = (size, ratio, dark);
    if (key == _asked || size.isEmpty) return;
    _asked = key;
    photograph(widget.part, size, ratio: ratio, dark: dark, hot: widget.hot).then((photo) {
      if (!mounted || key != _asked) return photo.image.dispose();
      setState(() {
        _photo?.image.dispose();
        _photo = photo;
      });
    });
  }

  @override
  void dispose() {
    _photo?.image.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette, ratio = math.max(2.0, MediaQuery.devicePixelRatioOf(context)), photo = _photo;
    return LayoutBuilder(
      builder: (context, box) {
        _take(Size(box.maxWidth - 2 * _side, box.maxHeight), ratio, p.dark);
        return AnimatedOpacity(
          opacity: photo == null ? 0 : 1,
          duration: const Duration(milliseconds: 260),
          child: photo == null ? null : CustomPaint(size: Size.infinite, painter: _PicturePainter(photo, widget.hot, p, context.text.labelLarge!, _side)),
        );
      },
    );
  }
}

class _PicturePainter extends CustomPainter {
  const _PicturePainter(this.photo, this.hot, this.palette, this.style, this.side);
  final Photo photo;
  final List<int> hot;
  final Palette palette;
  final TextStyle style;
  final double side;

  @override
  void paint(Canvas canvas, Size size) {
    final image = photo.image;
    canvas.drawImageRect(image, Offset.zero & Size(image.width.toDouble(), image.height.toDouble()), Rect.fromLTWH(side, 0, size.width - 2 * side, size.height), Paint()..filterQuality = FilterQuality.medium);
    // each number stands at the nearer side, as high as its piece, below the ones that are there already
    final marks = <(Mark, Rect, Offset)>[], low = {true: 14.0, false: 14.0};
    final order = [for (final (i, at) in photo.places.indexed) (hot[i], at + Offset(side, 0))]..sort((a, b) => a.$2.dy.compareTo(b.$2.dy));
    for (final (i, at) in order) {
      final left = at.dx < size.width / 2, y = math.max(low[left]!, math.min(at.dy - 12.5, size.height - 40));
      low[left] = y + 31;
      marks.add((Mark(i, i + 1, '', color: hotColour(palette)), Rect.fromLTWH(left ? 11 : size.width - 36, y, 25, 25), at));
    }
    drawMarks(canvas, marks, palette: palette, style: style, middle: size.width / 2);
  }

  @override
  bool shouldRepaint(_PicturePainter old) => old.photo != photo || old.palette != palette;
}
