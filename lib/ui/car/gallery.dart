import 'package:material_ui/material_ui.dart';

import '../../car/inside/contents.dart';
import '../../car/inside/links.dart';
import '../../car/inside/parts.dart';
import '../../car/inside/work.dart' show Inside;
import '../../data/arabic.dart';
import '../scope.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/page.dart';
import 'inside_page.dart';

void openGallery(BuildContext context) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const GalleryPage(), settings: const RouteSettings(name: '/parts')));

/// How many parts can be opened, and how many pieces they have together.
String get galleryLine => '${thousands(contents.length)} قطعة و${thousands(contents.values.fold(0, (sum, names) => sum + 1 + '|'.allMatches(names).length))} جزء';

/// The small picture of an opened part. It was drawn before: a wall of 3D models would be too much for a phone.
class PartThumb extends StatelessWidget {
  const PartThumb(this.id, {super.key, this.width = 62, this.height = 44});
  final String id;
  final double width, height;

  @override
  Widget build(BuildContext context) => Image.asset('assets/parts/${context.palette.dark ? 'dark' : 'light'}/$id.webp', width: width, height: height, fit: BoxFit.contain, excludeFromSemantics: true);
}

/// All parts that can be opened, by system, with a search that knows every inner piece.
class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final _query = TextEditingController();
  int? _group;

  /// What is searched: the names of a part, also those of the database, and the names of its pieces.
  late final Map<String, (String, List<String>)> _keys = () {
    final called = {for (final p in AppScope.of(context).db.parts) p.id: p.name};
    return {
      for (final MapEntry(key: id, value: names) in contents.entries) id: (normalize([insides[id]!.name, for (final comp in compsOf(id)) ?called[comp]].join(' ')), [for (final n in names.split('|')) normalize(n)]),
    };
  }();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  /// The parts whose name has all of [words] first, then the ones with such a piece, with the numbers of these pieces.
  List<(Inside, List<int>)> _find(List<String> words) {
    bool has(String key) => words.every(key.contains);
    final parts = <(Inside, List<int>)>[], pieces = <(Inside, List<int>)>[];
    for (final (_, group) in insideGroups) {
      for (final part in group) {
        final (name, names) = _keys[part.id]!;
        final found = [for (final (i, n) in names.indexed) if (has(n)) i];
        if (has(name)) {
          parts.add((part, const []));
        } else if (found.isNotEmpty) {
          pieces.add((part, found));
        }
      }
    }
    return parts + pieces;
  }

  Widget _grid(List<(Inside, List<int>)> parts) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 220 * (scale > 1.3 ? 1.5 : 1), mainAxisExtent: 130 + 58 * scale, mainAxisSpacing: rowGap, crossAxisSpacing: rowGap),
        itemCount: parts.length,
        itemBuilder: (context, i) => _Tile(part: parts[i].$1, found: parts[i].$2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = normalize(_query.text).split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList(), found = words.isEmpty ? const <(Inside, List<int>)>[] : _find(words);
    return GlassPage(
      title: 'القطع من داخل',
      body: PageWidth(
        width: 980,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 0), child: Text('$galleryLine. كل جزء باسمه وشغله وشنو يخرب بيه.', style: context.text.bodySmall)),
                  Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), child: SearchField(controller: _query, hint: 'قطعة أو جزء، مثل: فحمات', onChanged: () => setState(() {}))),
                  if (words.isEmpty)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(16, 11, 16, 0),
                      child: Row(
                        children: [
                          for (final (i, label) in [(null, 'الكل'), for (final (i, (name, _)) in insideGroups.indexed) (i, name)])
                            Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: Pill.text(label, selected: _group == i, onTap: () => setState(() => _group = i))),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (words.isEmpty) ...[
              for (final (i, (name, parts)) in insideGroups.indexed)
                if (_group == null || _group == i) ...[
                  SliverToBoxAdapter(child: BlockTitle(name, note: plural(parts.length, 'قطعة وحدة', 'قطعتين', 'قطع', 'قطعة'))),
                  _grid([for (final p in parts) (p, const [])]),
                ],
            ] else if (found.isEmpty)
              const SliverToBoxAdapter(child: EmptyNote(icon: Icons.search_off, title: 'ماكو نتيجة', text: 'جرّب كلمة أقصر، مثل: سبرنگ، جلدة، فيشة.'))
            else ...[
              SliverToBoxAdapter(
                child: Padding(padding: const EdgeInsets.fromLTRB(20, 13, 20, 9), child: Text(plural(found.length, 'قطعة وحدة', 'قطعتين', 'قطع', 'قطعة'), style: context.text.labelSmall)),
              ),
              _grid(found),
            ],
            SliverPadding(padding: listEnd(context)),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.part, required this.found});
  final Inside part;

  /// numbers of the pieces that were searched for
  final List<int> found;

  @override
  Widget build(BuildContext context) {
    final names = contents[part.id]!.split('|');
    return Semantics(
      button: true,
      child: Glass(
        radius: 20,
        onTap: () => openInside(context, part.id, piece: found.firstOrNull),
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PartThumb(part.id, width: double.infinity, height: 114),
            const Spacer(),
            Text(part.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.titleSmall!.copyWith(height: 1.35)),
            Text(
              found.isEmpty ? piecesCount(part.id) : [for (final i in found) names[i]].join('، '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelSmall!.copyWith(color: found.isEmpty ? null : context.palette.accent),
            ),
          ],
        ),
      ),
    );
  }
}
