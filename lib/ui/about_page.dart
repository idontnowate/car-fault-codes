import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/lamps.dart';
import 'mark.dart';
import 'scope.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/page.dart';

const appVersion = '1.2.0';

/// The choice of dark or light, and what the app is made of.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final scope = AppScope.of(context);
    final db = scope.db;
    List<Widget> block(int order, String title, List<String> lines) => [
          Rise(order, child: BlockTitle(title)),
          Rise(
            order + 1,
            child: Block(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final (i, l) in lines.indexed) Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : 10), child: Text(l, style: context.text.bodyMedium))],
              ),
            ),
          ),
        ];
    return GlassPage(
      title: 'الإعدادات',
      body: PageWidth(
        child: ListView(
          padding: listEnd(context),
          children: [
            const Rise(0, child: BlockTitle('المظهر', padding: EdgeInsets.fromLTRB(20, 6, 20, 10))),
            Rise(
              1,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Seg(options: const [('dark', 'داكن'), ('light', 'فاتح'), ('system', 'حسب الموبايل')], value: scope.store.look, onChanged: scope.store.setLook),
              ),
            ),
            const SizedBox(height: 22),
            Rise(
              2,
              child: Block(
                look: p.hero,
                radius: 28,
                glow: p.glow(const Color(0xFF8B5CF5)),
                child: Row(
                  children: [
                    Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(color: Mark.night, borderRadius: BorderRadius.circular(22)),
                      child: const Center(child: MarkPicture(size: 70)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('كاشف الأعطال', style: context.text.titleLarge),
                          Text('الإصدار ${ltr(appVersion)}', style: context.text.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ...block(3, 'شنو بيه', [
              '${thousands(db.uniqueCodes)} كود مختلف، منها ${thousands(db.genericCount)} كود عام يشتغل على كل السيارات، والباقي كودات خاصة حسب الماركة.',
              '${db.makes.length} ماركة. اللي ماكو إلها قائمة مفتوحة منشورة تلگي جواها «كودات عامة» فقط.',
              '${lamps.length} لمبة من لمبات الطبلون: شنو معناها، تگدر تسوق لو لا، وشنو تسوي.',
              'من توصل قطعة ${ltr('ELM327')}: قراءة الكودات ومسحها، وعدادات مباشرة، وتقرير تدزه للفيتر.',
              'كلشي مخزّن داخل الموبايل ويشتغل بدون إنترنت. التطبيق ما يرسل أي معلومة عنك أو عن سيارتك، إلا إذا انت شاركتها.',
            ]),
            ...block(5, 'شلون انكتب الشرح', [
              'الكودات الأكثر شيوع إلها شرح مكتوب إلها خصيصاً.',
              'باقي الكودات شرحها ينبني من نوع القطعة ونوع العطل، وتلگي عليها عبارة «شرح عام حسب نوع العطل».',
              'العناوين مترجمة للعربي من الأصل الإنكليزي، والأصل مكتوب تحت كل عنوان حتى تگدر تتأكد.',
            ]),
            ...block(7, 'قبل لا تعتمد عليه', [
              'الكود يدلّك على الدائرة أو المنظومة اللي بيها الخلل، ومو دائماً على القطعة التالفة. الفحص قبل التبديل يوفر عليك.',
              'الكودات الخاصة تختلف حسب الموديل والسنة. إذا المعنى ما يطابق سيارتك، دليل الشركة هو الصحيح.',
              'لا تشتغل على الإيرباگ أو على كيبلات الجهد العالي البرتقالية بالهايبرد. هاي شغلة مختص.',
            ]),
            const BlockTitle('المصادر والرخص'),
            Rows(
              children: [
                GlassRow(
                  title: 'مصادر البيانات والشعارات والخطوط',
                  line: 'OBDex، dtc-database، car-logos-dataset، IBM Plex',
                  onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const _NoticePage())),
                ),
                GlassRow(title: 'رخص البرمجيات المستخدمة', onTap: () => showLicensePage(context: context, applicationName: 'كاشف الأعطال', applicationVersion: appVersion)),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: Text('أسماء الشركات وشعاراتها ملك أصحابها، ومعروضة حتى تعرف ماركة سيارتك بس. التطبيق مستقل، وما تابع لأي شركة سيارات.', style: context.text.bodySmall),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoticePage extends StatelessWidget {
  const _NoticePage();

  @override
  Widget build(BuildContext context) => GlassPage(
        title: 'المصادر',
        body: FutureBuilder(
          future: rootBundle.loadString('NOTICE.md'),
          builder: (context, snap) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0) + listEnd(context),
            child: Directionality(textDirection: TextDirection.ltr, child: SizedBox(width: double.infinity, child: SelectableText(snap.data ?? '', style: context.text.bodySmall!.copyWith(color: context.palette.ink2)))),
          ),
        ),
      );
}
