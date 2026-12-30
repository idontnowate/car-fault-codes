import 'package:material_ui/material_ui.dart';

import '../data/store.dart';
import 'code_page.dart';
import 'scan_result_page.dart';
import 'scope.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/page.dart';

/// Saved codes, earlier readings of the car, and the codes opened lately.
class SavedPage extends StatelessWidget {
  const SavedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final scope = AppScope.of(context);
    final saved = [for (final id in scope.store.favourites) ?scope.db.byId(id)];
    final opened = [for (final id in scope.store.history) ?scope.db.byId(id)];
    final scans = scope.store.scans;
    return GlassPage(
      title: 'المحفوظ',
      body: PageWidth(
        child: ListView(
          padding: listEnd(context),
          children: [
            if (saved.isEmpty && opened.isEmpty && scans.isEmpty)
              const Rise(0, child: EmptyNote(icon: Icons.bookmark_border_rounded, title: 'بعد ماكو شي محفوظ', text: 'افتح أي كود واضغط على علامة الحفظ فوق، ويصير هنا حتى توريه للفيتر.')),
            if (saved.isNotEmpty) ...[
              const Rise(0, child: BlockTitle('كودات حفظتها', padding: EdgeInsets.fromLTRB(20, 6, 20, 10))),
              Rows(
                order: 1,
                children: [
                  for (final e in saved)
                    CodeTile(
                      entry: e,
                      note: e.isGeneric ? null : scope.db.tableName(e.table),
                      onTap: () => openEntry(context, e),
                      trailing: IconButton(
                        tooltip: 'شيله من المحفوظ',
                        style: bareIconButton,
                        onPressed: () => scope.store.toggleFavourite(e.id),
                        icon: Icon(Icons.bookmark_rounded, color: p.accent),
                      ),
                    ),
                ],
              ),
            ],
            if (scans.isNotEmpty) ...[
              const Rise(2, child: BlockTitle('قراءات السيارة')),
              Rows(
                order: 3,
                children: [
                  for (final s in scans)
                    GlassRow(
                      onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ScanResultPage(record: s))),
                      leading: switch (scope.db.make(s.makeId)) {
                        final make? => MakeLogo(make),
                        null => IconTile(s.total == 0 ? Icons.check_circle_outline : Icons.car_repair),
                      },
                      title: s.total == 0 ? 'ماكو كودات' : codesCount(s.total),
                      line: [scope.db.make(s.makeId)?.ar, when(s)].nonNulls.join('، '),
                      trailing: IconButton(tooltip: 'حذف القراءة', style: bareIconButton, onPressed: () => scope.store.removeScan(s), icon: Icon(Icons.delete_outline, color: p.dim)),
                    ),
                ],
              ),
            ],
            if (opened.isNotEmpty) ...[
              Rise(4, child: BlockTitle('آخر الكودات اللي فتحتها', action: TextButton(onPressed: scope.store.clearHistory, child: const Text('مسح القائمة')))),
              Rows(
                order: 5,
                children: [for (final e in opened) CodeTile(entry: e, note: e.isGeneric ? null : scope.db.tableName(e.table), onTap: () => openEntry(context, e))],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String when(ScanRecord s) {
  final t = s.time.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${ltr('${t.year}/${t.month}/${t.day}')} الساعة ${ltr('${two(t.hour)}:${two(t.minute)}')}';
}
