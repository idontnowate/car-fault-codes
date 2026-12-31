import 'package:material_ui/material_ui.dart';

import '../data/arabic.dart';
import '../data/lamps.dart';
import '../data/models.dart';
import '../data/search.dart';
import 'code_page.dart';
import 'lamp_picture.dart';
import 'lamps_page.dart';
import 'makes_page.dart';
import 'scope.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/page.dart';

/// Search by words, in Arabic or English, with the names used in the workshop.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.initial = ''});
  final String initial;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final _query = TextEditingController(text: widget.initial);
  static const _examples = ['تقطيع سلندر', 'حساس الكرنك', 'كتلايزر', 'بخاخ', 'خليط فقير', 'ثرموستات', 'گير', 'ثروتل', 'أبخرة الوقود', 'حساس الأوكسجين', 'بطارية', 'إيرباگ', 'ABS', 'شبكة CAN'];

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<CodeEntry> _results(AppScope scope) {
    final typed = _query.text.trim();
    final code = readCode(typed);
    if (code != null && code.length > 1) {
      final found = scope.db.lookup(code, scope.make);
      return code.length == 5 ? [?found.entry, ...found.others] : scope.db.startingWith(code, scope.make, limit: 150);
    }
    return typed.length < 2 ? const [] : searchText(scope.db, typed, scope.make);
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final results = _results(scope);
    final typed = _query.text.trim();
    final lit = typed.length < 2 || readCode(typed) != null ? const <Lamp>[] : searchLamps(typed).take(3).toList();
    return GlassPage(
      title: 'بحث بالكلام',
      body: PageWidth(
        child: Column(
          children: [
            Rise(0, child: Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 6), child: SearchField(controller: _query, hint: 'مثلاً: حساس الكرنك', autofocus: widget.initial.isEmpty, onChanged: () => setState(() {})))),
            Expanded(
              child: typed.length < 2
                  ? ListView(
                      children: [
                        const Rise(1, child: BlockTitle('جرّب تدور على', padding: EdgeInsets.fromLTRB(20, 14, 20, 12))),
                        Rise(
                          2,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 9,
                              children: [for (final e in _examples) Pill.text(e, onTap: () => setState(() => _query.text = e))],
                            ),
                          ),
                        ),
                        Rise(3, child: Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 0), child: Text('تگدر تكتب مثل ما تحچي: بلكات، نوزل، دينمو، بريك. البحث يعرف أسماء السوق.', style: context.text.bodySmall))),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16) + listEnd(context),
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount: lit.length + 1 + results.length,
                      separatorBuilder: (_, i) => i == lit.length ? const SizedBox.shrink() : const SizedBox(height: rowGap),
                      itemBuilder: (context, at) {
                        if (at < lit.length) {
                          final l = lit[at];
                          return GlassRow(leading: LampPlate(l, size: 46), title: 'لمبة ${l.name}', line: 'تگدر تسوق؟ ${l.drive}', onTap: () => openLamp(context, l));
                        }
                        final i = at - lit.length;
                        if (i > 0) {
                          final e = results[i - 1];
                          return CodeTile(entry: e, note: e.isGeneric ? null : scope.db.tableName(e.table), onTap: () => openEntry(context, e));
                        }
                        if (results.isEmpty && lit.isNotEmpty) return const SizedBox.shrink();
                        if (results.isEmpty) {
                          return EmptyNote(
                            icon: Icons.search_off,
                            title: 'ماكو نتيجة لـ«$typed»',
                            text: 'جرّب كلمة وحدة، مثل اسم القطعة، أو اكتب الكود نفسه.',
                            action: scope.make == null ? null : OutlinedButton(onPressed: () => scope.store.setMake(null), child: const Text('دوّر بكل السيارات')),
                          );
                        }
                        return Padding(
                          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${results.length >= 150 ? 'أول 150 نتيجة' : plural(results.length, 'نتيجة وحدة', 'نتيجتين', 'نتائج', 'نتيجة')}، ${scope.make == null ? 'بكل السيارات' : 'العامة وكودات ${scope.make!.ar}'}',
                                  style: context.text.bodySmall,
                                ),
                              ),
                              TextButton(onPressed: () => pickMake(context), child: const Text('تبديل السيارة')),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
