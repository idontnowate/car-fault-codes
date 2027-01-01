import 'package:material_ui/material_ui.dart';

import '../data/arabic.dart';
import '../data/models.dart';
import 'car/gallery.dart';
import 'lists_page.dart';
import 'scope.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/page.dart';

/// Lets the user choose the car once; every screen then follows the choice.
Future<void> pickMake(BuildContext context) => Navigator.push(context, MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => const _PickPage()));

class _PickPage extends StatelessWidget {
  const _PickPage();

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    void choose(String? id) {
      scope.store.setMake(id);
      Navigator.pop(context);
    }

    return GlassPage(
      title: 'شنو سيارتك؟',
      body: MakeGrid(
        selected: scope.make?.id,
        onTap: (m) => choose(m.id),
        header: Rows(
          children: [
            GlassRow(
              onTap: () => choose(null),
              leading: const IconTile(Icons.public),
              title: 'كل السيارات',
              line: 'يعرض معاني الكود بكل الماركات',
              trailing: scope.make == null ? Icon(Icons.check_circle, color: context.palette.accent) : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Tab: browse the codes of each make.
class MakesPage extends StatelessWidget {
  const MakesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    return GlassPage(
      title: 'الماركات',
      body: MakeGrid(
        selected: scope.make?.id,
        flies: true,
        onTap: (m) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => MakePage(make: m))),
        header: Rows(
          children: [
            GlassRow(
              leading: const IconTile(Icons.public),
              title: 'الكودات العامة',
              line: '${codesCount(scope.db.genericCount)}، تشتغل على كل السيارات',
              onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const TablePage(table: 'generic', title: 'الكودات العامة'))),
            ),
            GlassRow(
              leading: const IconTile(Icons.settings_outlined),
              title: 'تصفّح حسب القطعة',
              line: 'حساسات، بخاخات، گير، فرامل، وشنو شغل كل قطعة',
              onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PartsPage())),
            ),
            GlassRow(leading: const IconTile(Icons.view_in_ar_rounded), title: 'القطع من داخل', line: '$galleryLine، ثلاثية الأبعاد', onTap: () => openGallery(context)),
          ],
        ),
      ),
    );
  }
}

/// Other ways people write the names.
const _spellings = {
  'toyota': 'تيوتا تايوتا',
  'hyundai': 'هونداي هيونداى هوندي هيوندي',
  'mercedes': 'مارسيدس مرسيدز بنز',
  'chevrolet': 'شفروليت شيفروليه شفرليت شوفرليت شيفروليت شفر',
  'bmw': 'بي ام بيام بمو',
  'volkswagen': 'فولكسواگن فلكس فوكس واگن فولكس واغن',
  'gmc': 'جمس جي ام سي',
  'mitsubishi': 'متسوبيشي ميتسوبيشى',
  'dodge': 'دوج دوتج',
  'chrysler': 'كرايسلر كلايسلر',
  'peugeot': 'بيجو پيجو',
  'landrover': 'رنج روفر رينج لاند',
  'infiniti': 'انفنتي',
  'lexus': 'لكزز ليكزس',
  'daewoo': 'دايو ديو',
  'ssangyong': 'سانگ يونگ سانج يونج',
  'ikco': 'سمند ايران خودرو',
  'saipa': 'سايبا برايد',
  'citroen': 'ستروين سيتروين',
  'nissan': 'نيسن',
  'mazda': 'مازده',
  'geely': 'جيلي',
  'haval': 'هافال گريت وول جريت وول',
  'mg': 'ام جي',
  'byd': 'بي واي دي',
  'jac': 'جاك',
};

/// All makes with their emblems, grouped by where they come from, with a filter on top.
class MakeGrid extends StatefulWidget {
  const MakeGrid({super.key, required this.onTap, this.selected, this.header, this.flies = false});
  final ValueChanged<CarMake> onTap;
  final String? selected;
  final Widget? header;

  /// the emblem moves to the page of the make
  final bool flies;

  @override
  State<MakeGrid> createState() => _MakeGridState();
}

class _MakeGridState extends State<MakeGrid> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final db = AppScope.of(context).db;
    final q = normalize(_query.text).trim();
    bool fits(CarMake m) => normalize('${m.ar} ${m.en} ${_spellings[m.id] ?? ''}').contains(q);
    final sections = [
      if (q.isEmpty) ('الأكثر استخدام', [for (final id in db.popular) ?db.make(id)]),
      for (final (key, name) in db.groups)
        (name, [for (final m in db.makes) if (m.group == key && fits(m) && !(q.isEmpty && db.popular.contains(m.id))) m]),
    ].where((s) => s.$2.isNotEmpty).toList();
    final scaler = MediaQuery.textScalerOf(context);

    return PageWidth(
      width: 860,
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 14), child: SearchField(controller: _query, hint: 'اكتب اسم الماركة', onChanged: () => setState(() {}))),
          ),
          if (q.isEmpty && widget.header != null) SliverToBoxAdapter(child: widget.header),
          for (final (name, makes) in sections) ...[
            SliverToBoxAdapter(child: BlockTitle(name, padding: const EdgeInsets.fromLTRB(20, 20, 20, 10))),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid.builder(
                itemCount: makes.length,
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 104 * (1 + (scaler.scale(1) - 1) * .8).clamp(1, 2) + 16,
                  mainAxisSpacing: 9,
                  crossAxisSpacing: 9,
                  mainAxisExtent: 98 + scaler.scale(37),
                ),
                itemBuilder: (context, i) {
                  final m = makes[i];
                  return _MakeTile(make: m, chosen: m.id == widget.selected, count: m.family == null ? null : db.tables[m.family]!.length, flies: widget.flies, onTap: () => widget.onTap(m));
                },
              ),
            ),
          ],
          if (sections.isEmpty)
            const SliverToBoxAdapter(
              child: EmptyNote(icon: Icons.directions_car_outlined, title: 'ما لگينا هذه الماركة', text: 'اختار «كل السيارات». الكودات العامة تشتغل على أي سيارة بيها فيشة OBD-II.'),
            ),
          SliverPadding(padding: listEnd(context)),
        ],
      ),
    );
  }
}

class _MakeTile extends StatelessWidget {
  const _MakeTile({required this.make, required this.chosen, required this.count, required this.flies, required this.onTap});
  final CarMake make;
  final bool chosen;

  /// how many codes of its own it has, null for none
  final int? count;
  final bool flies;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final logo = MakeLogo(make, width: double.infinity, height: 68);
    return Semantics(
      button: true,
      selected: chosen,
      child: Glass(
        look: chosen ? p.picked : null,
        radius: 21,
        glow: p.glow(makeColor(make.id), .55),
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                flies ? Hero(tag: 'make ${make.id}', child: logo) : logo,
                if (chosen)
                  PositionedDirectional(
                    top: -3,
                    end: -3,
                    child: DecoratedBox(decoration: const BoxDecoration(color: Color(0xFF0B0B0C), shape: BoxShape.circle), child: Icon(Icons.check_circle, size: 19, color: Palette.darkMode.accent)),
                  ),
              ],
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(make.ar, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleSmall!.copyWith(height: 1.4)),
                  Text(count == null ? 'كودات عامة' : codesCount(count!), maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.labelSmall!.copyWith(fontSize: 11.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One make: its own codes and the standard ones.
class MakePage extends StatefulWidget {
  const MakePage({super.key, required this.make});
  final CarMake make;

  @override
  State<MakePage> createState() => _MakePageState();
}

class _MakePageState extends State<MakePage> {
  late bool _own = widget.make.family != null;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final scope = AppScope.of(context);
    final db = scope.db;
    final make = widget.make;
    final chosen = scope.make?.id == make.id;
    final own = make.family == null ? const <CodeEntry>[] : db.list(make.family!);
    final siblings = [for (final m in db.makes) if (m.family != null && m.family == make.family && m.id != make.id) m.ar];
    return GlassPage(
      title: make.ar,
      body: CodeList(
        entries: _own ? own : db.list('generic'),
        header: own.isEmpty
            ? 'ماكو قائمة مفتوحة منشورة للكودات الخاصة بـ${make.ar}. الكودات العامة هنا تشتغل عليها كاملة.'
            : (_own && siblings.isNotEmpty ? 'هذه القائمة مشتركة ويا: ${siblings.join('، ')}' : null),
        top: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Glass(
                look: p.hero,
                radius: 28,
                glow: p.glow(makeColor(make.id)),
                padding: const EdgeInsets.all(15),
                child: Row(
                  children: [
                    Hero(tag: 'make ${make.id}', child: MakeLogo(make, width: 104, height: 84)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(make.ar, style: context.text.headlineSmall!.copyWith(height: 1.3)),
                          Text(make.en, textDirection: TextDirection.ltr, style: context.text.bodySmall),
                          const SizedBox(height: 9),
                          if (chosen)
                            Tag('سيارتك', icon: Icons.check_circle, color: p.link)
                          else
                            FilledButton(
                              onPressed: () => scope.store.setMake(make.id),
                              style: const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(64, 40)), padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 18, vertical: 6))),
                              child: const Text('هذي سيارتي'),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (own.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Seg(
                  options: [(true, 'كودات خاصة (${thousands(own.length)})'), (false, 'كودات عامة (${thousands(db.genericCount)})')],
                  value: _own,
                  onChanged: (v) => setState(() => _own = v),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
