import 'package:material_ui/material_ui.dart';

import '../data/report.dart';
import '../data/store.dart';
import 'car/place_card.dart';
import 'code_page.dart';
import 'saved_page.dart';
import 'scope.dart';
import 'share.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/page.dart';

/// The codes of one reading, grouped the way the car reports them.
class ScanCodes extends StatelessWidget {
  const ScanCodes({super.key, required this.record});
  final ScanRecord record;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final make = scope.db.make(record.makeId) ?? scope.make;
    final groups = [
      ('كودات مؤكدة', 'العطل تكرر والكمبيوتر خزّنه.', record.stored),
      ('كودات معلّقة', 'ظهر مرة وبعده ما تأكد. ممكن يروح وحده أو يصير مؤكد.', record.pending),
      ('كودات دائمة', 'ما تنمسح بالجهاز، تروح وحدها بعد التصليح والسواقة.', record.permanent),
    ];
    final known = {for (final (_, _, codes) in groups) for (final c in codes) ?scope.db.lookup(c, make).entry};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (known.isNotEmpty) FaultMap(key: ValueKey(known.map((e) => e.id).join(' ')), entries: known.toList()),
        if (record.total == 0)
          const EmptyNote(icon: Icons.check_circle_outline, title: 'كمبيوتر المحرك ما مخزّن أي كود', text: 'هذا الفحص يقرا كودات المحرك والگير القياسية. كودات الـABS والإيرباگ تحتاج جهاز خاص بالماركة.'),
        for (final (title, note, codes) in groups)
          if (codes.isNotEmpty) ...[
            BlockTitle(title, note: note),
            Rows(
              children: [
                for (final code in codes)
                  if (scope.db.lookup(code, make).entry case final e?)
                    CodeTile(entry: e, note: e.isGeneric ? null : scope.db.tableName(e.table), onTap: () => openEntry(context, e))
                  else
                    GlassRow(
                      onTap: () => openCode(context, code),
                      leading: Tile(width: 76, height: 40, child: CodeText(code, size: 16.5)),
                      title: 'كود خاص بالشركة',
                      line: scope.db.lookup(code, make).isEmpty ? 'ما إله شرح بالقاعدة' : 'اضغط حتى تشوف معانيه حسب الماركة',
                    ),
              ],
            ),
          ],
      ],
    );
  }
}

class ScanResultPage extends StatelessWidget {
  const ScanResultPage({super.key, required this.record});
  final ScanRecord record;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final db = AppScope.of(context).db;
    final make = db.make(record.makeId);
    return GlassPage(
      title: 'قراءة محفوظة',
      actions: [IconButton(tooltip: 'مشاركة التقرير', onPressed: () => shareText(context, scanText(db, record)), icon: const Icon(Icons.share_rounded, size: 19))],
      body: PageWidth(
        child: ListView(
          padding: listEnd(context),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: GlassRow(
                leading: make == null ? const IconTile(Icons.car_repair) : MakeLogo(make, width: 54, height: 48),
                glow: make == null ? null : p.glow(makeColor(make.id), .8),
                title: make?.ar ?? (record.total == 0 ? 'ماكو كودات' : codesCount(record.total)),
                line: [when(record), if (record.vin != null) 'رقم الشاصي ${ltr(record.vin!)}'].join('، '),
              ),
            ),
            ScanCodes(record: record),
          ],
        ),
      ),
    );
  }
}
