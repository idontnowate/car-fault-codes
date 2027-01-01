import 'package:material_ui/material_ui.dart';

import '../car/inside/links.dart';
import '../car/inside/parts.dart';
import '../data/arabic.dart';
import '../data/models.dart';
import 'anatomy.dart';
import 'car/car_page.dart';
import 'car/gallery.dart';
import 'car/inside_page.dart';
import 'code_page.dart';
import 'scope.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/page.dart';

/// Long list of codes with a filter by system and by words.
class CodeList extends StatefulWidget {
  const CodeList({super.key, required this.entries, this.header, this.top});
  final List<CodeEntry> entries;

  /// a note about the list
  final String? header;

  /// what stands above the list and scrolls with it
  final Widget? top;

  @override
  State<CodeList> createState() => _CodeListState();
}

class _CodeListState extends State<CodeList> {
  final _query = TextEditingController();
  String? _system;
  late var _shown = widget.entries;

  @override
  void didUpdateWidget(CodeList old) {
    super.didUpdateWidget(old);
    if (old.entries == widget.entries) return;
    if (_system != null && !widget.entries.any((e) => e.code[0] == _system)) _system = null;
    _select();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _filter() => setState(_select);

  void _select() {
    final typed = _query.text.trim();
    final code = readCode(typed);
    final words = normalize(typed).split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    _shown = [
      for (final e in widget.entries)
        if ((_system == null || e.code[0] == _system) && (words.isEmpty || code != null && e.code.startsWith(code) || words.every(e.searchKey.contains))) e,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final present = {for (final e in widget.entries) e.code[0]};
    return PageWidth(
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.top != null) widget.top!,
                if (widget.header != null) Padding(padding: EdgeInsets.fromLTRB(20, widget.top == null ? 4 : 14, 20, 0), child: Text(widget.header!, style: context.text.bodySmall)),
                Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), child: SearchField(controller: _query, hint: 'كود أو كلمة داخل هذه القائمة', onChanged: _filter)),
                if (present.length > 1)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 11, 16, 0),
                    child: Row(
                      children: [
                        for (final s in [null, ...systems.keys.where(present.contains)])
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: Pill.text(
                              s == null ? 'الكل' : '${ltr(s)}  ${systems[s]!.$1}',
                              selected: _system == s,
                              onTap: () {
                                _system = s;
                                _filter();
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                Padding(padding: const EdgeInsets.fromLTRB(20, 13, 20, 9), child: Text(codesCount(_shown.length), style: context.text.labelSmall)),
              ],
            ),
          ),
          if (_shown.isEmpty)
            const SliverToBoxAdapter(child: EmptyNote(icon: Icons.search_off, title: 'ماكو نتيجة', text: 'جرّب كلمة أقصر، أو اختار «الكل».'))
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.separated(
                itemCount: _shown.length,
                separatorBuilder: (_, _) => const SizedBox(height: rowGap),
                itemBuilder: (context, i) => CodeTile(entry: _shown[i], onTap: () => openEntry(context, _shown[i])),
              ),
            ),
          SliverPadding(padding: listEnd(context)),
        ],
      ),
    );
  }
}

class TablePage extends StatelessWidget {
  const TablePage({super.key, required this.table, required this.title, this.header});
  final String table;
  final String title;
  final String? header;

  @override
  Widget build(BuildContext context) => GlassPage(title: title, body: CodeList(entries: AppScope.of(context).db.list(table), header: header));
}

void openPart(BuildContext context, int part) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => PartPage(part: part)));

/// What a part does, and every code about it.
class PartPage extends StatefulWidget {
  const PartPage({super.key, required this.part});
  final int part;

  @override
  State<PartPage> createState() => _PartPageState();
}

class _PartPageState extends State<PartPage> {
  String? _family;
  List<CodeEntry>? _entries;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final p = scope.db.parts[widget.part], inside = partsFor(p.id).first;
    final family = scope.make?.family;
    // kept while the page is open: a new list would undo what was typed in its filter
    if (_entries == null || family != _family) {
      _family = family;
      _entries = [
        if (family != null) ...scope.db.list(family).where((e) => e.comp == widget.part),
        ...scope.db.list('generic').where((e) => e.comp == widget.part),
      ];
    }
    return GlassPage(
      title: p.name,
      body: CodeList(
        top: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Column(
            children: [
              GlassRow(leading: const IconTile(Icons.view_in_ar_rounded), title: 'وين مكانها؟', line: 'شوفها على مجسم السيارة', onTap: () => openCar(context, part: widget.part)),
              const SizedBox(height: rowGap),
              GlassRow(leading: PartThumb(inside), title: 'شوفها من داخل', line: '${insides[inside]!.name}، ${piecesCount(inside)}', onTap: () => openInside(context, inside)),
            ],
          ),
        ),
        header: p.what.isEmpty ? null : p.what,
        entries: _entries!,
      ),
    );
  }
}

/// All parts, most codes first.
class PartsPage extends StatefulWidget {
  const PartsPage({super.key});

  @override
  State<PartsPage> createState() => _PartsPageState();
}

class _PartsPageState extends State<PartsPage> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final db = AppScope.of(context).db;
    final count = List.filled(db.parts.length, 0);
    for (final e in db.tables['generic']!) {
      count[e.comp]++;
    }
    final q = normalize(_query.text).trim();
    final parts = [
      for (final (i, p) in db.parts.indexed)
        if (count[i] > 0 && p.id != 'other' && (q.isEmpty || normalize('${p.name} ${p.what}').contains(q))) i,
    ]..sort((a, b) => count[b] - count[a]);
    return GlassPage(
      title: 'القطع',
      body: PageWidth(
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16) + listEnd(context),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          itemCount: parts.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: rowGap),
          itemBuilder: (context, i) {
            if (i == 0) {
              return Padding(padding: const EdgeInsets.only(top: 4, bottom: 3), child: SearchField(controller: _query, hint: 'اكتب اسم القطعة', onChanged: () => setState(() {})));
            }
            final part = db.parts[parts[i - 1]];
            return GlassRow(
              onTap: () => openPart(context, parts[i - 1]),
              title: part.name,
              line: part.what.isEmpty ? null : part.what,
              lineMaxLines: 2,
              trailing: Tag(thousands(count[parts[i - 1]])),
            );
          },
        ),
      ),
    );
  }
}
