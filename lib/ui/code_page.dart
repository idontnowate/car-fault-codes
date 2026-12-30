import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/models.dart';
import 'anatomy.dart';
import 'lists_page.dart';
import 'makes_page.dart';
import 'scope.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/page.dart';

/// Opens the explanation of [code] for the selected car.
void openCode(BuildContext context, String code) {
  Navigator.push(context, MaterialPageRoute<void>(builder: (_) => CodePage(code: code), settings: RouteSettings(name: '/code/$code')));
}

/// Opens one specific meaning.
void openEntry(BuildContext context, CodeEntry entry) {
  Navigator.push(context, MaterialPageRoute<void>(builder: (_) => CodePage(code: entry.code, table: entry.table), settings: RouteSettings(name: '/code/${entry.id}')));
}

class CodePage extends StatefulWidget {
  const CodePage({super.key, required this.code, this.table});
  final String code;

  /// show the meaning from this table instead of the one of the selected car
  final String? table;

  @override
  State<CodePage> createState() => _CodePageState();
}

class _CodePageState extends State<CodePage> {
  final _scroll = ScrollController();
  String? _table;
  String? _logged;

  @override
  void initState() {
    super.initState();
    _table = widget.table;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _log(CodeEntry entry) {
    if (_logged == entry.id) return;
    _logged = entry.id;
    final store = AppScope.of(context).store;
    WidgetsBinding.instance.addPostFrameCallback((_) => store.opened(entry.id));
  }

  /// Another meaning of the same code: shown from its beginning.
  void _pick(CodeEntry entry) {
    setState(() => _table = entry.table);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final scope = AppScope.of(context);
    final db = scope.db;
    final found = db.lookup(widget.code, scope.make);
    final entry = _table == null ? found.entry : db.entry(_table!, widget.code);
    if (entry != null) _log(entry);
    final others = [
      if (found.entry case final e? when e.table != entry?.table) e,
      ...found.others.where((e) => e.table != entry?.table),
    ];
    final saved = entry != null && scope.store.isFavourite(entry.id);
    return GlassPage(
      titleWidget: _ScrolledTitle(scroll: _scroll, child: CodeText(widget.code, size: 21)),
      actions: [
        if (entry != null) ...[
          IconButton(
            tooltip: 'نسخ الشرح',
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              await Clipboard.setData(ClipboardData(text: plainText(db, entry)));
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(const SnackBar(content: Text('انتسخ الشرح. تگدر تلصقه بالواتساب.')));
            },
            icon: const Icon(Icons.copy_rounded, size: 19),
          ),
          IconButton(
            tooltip: saved ? 'شيله من المحفوظ' : 'احفظ الكود',
            onPressed: () {
              HapticFeedback.selectionClick();
              scope.store.toggleFavourite(entry.id);
            },
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, move) => ScaleTransition(scale: move.drive(Tween(begin: .5, end: 1)), child: FadeTransition(opacity: move, child: child)),
              child: Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, key: ValueKey(saved), color: saved ? p.accent : p.ink),
            ),
          ),
        ],
      ],
      body: SingleChildScrollView(
        controller: _scroll,
        padding: listEnd(context, 0),
        child: PageWidth(
          child: entry == null
              ? _Choose(lookup: found, onPick: _pick)
              : RiseScope(key: ValueKey(entry.id), child: _Explanation(entry: entry, others: others, onPick: _pick)),
        ),
      ),
    );
  }
}

/// The code moves into the title bar once the large one is out of view.
class _ScrolledTitle extends StatelessWidget {
  const _ScrolledTitle({required this.scroll, required this.child});
  final ScrollController scroll;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: scroll,
        builder: (context, child) {
          final away = scroll.hasClients && scroll.positions.length == 1 && scroll.offset > 64;
          return AnimatedOpacity(opacity: away ? 1 : 0, duration: const Duration(milliseconds: 160), child: child);
        },
        child: child,
      );
}

/// The code in large letters with its title, in the light of its group.
class _CodeCard extends StatelessWidget {
  const _CodeCard({required this.code, required this.child, this.make});
  final String code;
  final Widget child;
  final CarMake? make;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Block(
      look: p.hero,
      radius: 28,
      glow: p.glow(systemColors[code[0]]!),
      padding: const EdgeInsets.fromLTRB(19, 17, 19, 17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FittedBox(fit: BoxFit.scaleDown, child: CodeText(code, size: 42)),
                ),
              ),
              if (make != null) Padding(padding: const EdgeInsetsDirectional.only(start: 12), child: MakeLogo(make!, width: 58, height: 50)),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

/// Shown when the code only exists for certain makes and none of them is selected.
class _Choose extends StatelessWidget {
  const _Choose({required this.lookup, required this.onPick});
  final Lookup lookup;
  final ValueChanged<CodeEntry> onPick;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final make = scope.make;
    final standard = isStandardCode(lookup.code);
    if (lookup.isEmpty) {
      return EmptyNote(
        icon: Icons.search_off,
        title: 'هذا الكود مو موجود بالقاعدة',
        text: standard ? 'تأكد من كتابة الكود. إذا متأكد منه فهو محجوز وما إله معنى منشور.' : 'هذا كود خاص بالشركة المصنّعة، ومعناه ما منشور بالمصادر المفتوحة. جهاز الوكالة يقرا معناه.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        Rise(
          0,
          child: _CodeCard(
            code: lookup.code,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(make == null ? 'هذا كود خاص، معناه حسب ماركة السيارة' : 'ما لگينا هذا الكود بقائمة ${make.ar}', style: context.text.titleLarge),
                const SizedBox(height: 4),
                Text(
                  make == null ? 'نفس الرقم ممكن يعني عطل مختلف من شركة لشركة. اختار معنى سيارتك:' : 'هذي معانيه بماركات ثانية. لا تعتمد عليها إلا إذا سيارتك من نفس المجموعة.',
                  style: context.text.bodySmall!.copyWith(fontSize: 14),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Rows(order: 1, children: [for (final e in lookup.others) CodeTile(entry: e, note: scope.db.tableName(e.table), onTap: () => onPick(e))]),
        if (make == null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton.icon(
              onPressed: () => pickMake(context),
              icon: const Icon(Icons.directions_car_outlined),
              label: const Text('اختار سيارتك مرة وحدة'),
            ),
          ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _Explanation extends StatelessWidget {
  const _Explanation({required this.entry, required this.others, required this.onPick});
  final CodeEntry entry;
  final List<CodeEntry> others;
  final ValueChanged<CodeEntry> onPick;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final db = scope.db;
    final p = context.palette;
    final part = db.part(entry);
    final hand = db.handWritten(entry);
    final notes = legend(entry.ar);
    final typical = db.typical[entry.comp];
    final samePart = part.id == 'other' ? 0 : db.tables['generic']!.where((e) => e.comp == entry.comp).length;
    final tone = p.of(entry.severity);
    // the emblem of the user's own car, or of the only make the meaning belongs to
    final owners = [for (final m in db.makes) if (!entry.isGeneric && m.family == entry.table) m];
    final make = owners.contains(scope.make) ? scope.make : (owners.length == 1 ? owners.single : null);
    final tags = [
      if (entry.lightsMil) (Icons.warning_amber_rounded, 'يشعل لمبة التشيك'),
      if (entry.needsDriveCycles) (Icons.replay, 'يظهر بعد أكثر من دورة سواقة'),
      if (entry.limpMode) (Icons.speed, 'ممكن السيارة تدخل وضع الحماية'),
      if (entry.emissions) (Icons.cloud_outlined, 'يأثر على فحص العادم'),
    ];
    const between = Padding(padding: EdgeInsets.symmetric(vertical: 15), child: Divider());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        // ---- what it is
        Rise(
          0,
          child: _CodeCard(
            code: entry.code,
            make: make,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.title, style: context.text.headlineSmall),
                const SizedBox(height: 3),
                Text(entry.en, textDirection: TextDirection.ltr, textAlign: TextAlign.left, style: context.text.bodySmall),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    Tag(entry.isGeneric ? 'كود عام: نفس المعنى بكل السيارات' : 'كود خاص: ${db.tableName(entry.table)}'),
                    for (final (icon, label) in tags) Tag(label, icon: icon),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 11),
        // ---- can I drive
        Rise(
          1,
          child: Block(
            tone: tone,
            padding: const EdgeInsets.fromLTRB(13, 13, 16, 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconTile(
                  switch (entry.severity) {
                    Severity.low => Icons.check_circle_outline,
                    Severity.medium => Icons.error_outline,
                    Severity.high => Icons.warning_amber_rounded,
                    Severity.critical => Icons.dangerous_outlined,
                  },
                  color: tone,
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('تگدر تسوق؟ ${entry.severity.label}', style: context.text.titleMedium!.copyWith(color: tone, fontWeight: FontWeight.w700)),
                      Text(entry.severity.advice, style: context.text.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // ---- why it appeared
        Rise(2, child: BlockTitle('ليش ظهر هذا الكود؟', note: hand == null ? 'شرح عام حسب نوع العطل' : null)),
        Rise(
          3,
          child: Block(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(db.why(entry), style: context.text.bodyLarge),
                if (hand != null && hand.first.isNotEmpty) ...[
                  between,
                  Text('ابدي منين؟', style: context.text.titleMedium),
                  const SizedBox(height: 4),
                  Text(hand.first, style: context.text.bodyLarge),
                ],
              ],
            ),
          ),
        ),
        // ---- causes
        if (entry.causes.isNotEmpty) ...[
          Rise(
            4,
            child: BlockTitle(
              'الأسباب المحتملة',
              note: entry.ownCauses ? 'مرتبة من الأكثر احتمال. اضغط على السبب حتى تعرف شلون تتأكد.' : 'أسباب معتادة لهذا النوع من الأعطال، مو مذكورة لهذا الكود بالتحديد.',
            ),
          ),
          Rows(order: 5, children: [for (final c in entry.causes) _CauseRow(cause: db.causes[c ~/ 3], likelihood: Likelihood.values[c % 3])]),
        ],
        // ---- symptoms
        if (entry.symptoms.isNotEmpty) ...[
          const BlockTitle('شنو ممكن تلاحظ على السيارة؟'),
          Block(
            child: Column(
              children: [
                for (final (i, s) in entry.symptoms.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 9),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(padding: const EdgeInsets.only(top: 9), child: Container(width: 6, height: 6, decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle))),
                        const SizedBox(width: 12),
                        Expanded(child: Text(db.symptoms[s], style: context.text.bodyMedium)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
        // ---- checking
        const BlockTitle('شلون تفحص؟', note: 'بالترتيب، من الأسهل والأرخص.'),
        Block(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, s) in entry.steps.indexed)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 15),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StepNumber(i + 1),
                      const SizedBox(width: 13),
                      Expanded(child: Padding(padding: const EdgeInsets.only(top: 2), child: Text(db.steps[s], style: context.text.bodyMedium))),
                    ],
                  ),
                ),
              if (typical != null) ...[
                between,
                Text('قراءات تقريبية للمقارنة', style: context.text.titleSmall),
                const SizedBox(height: 4),
                Text(typical, style: context.text.bodyMedium),
              ],
              if (entry.difficultyLevel > 0) ...[
                between,
                Text('صعوبة التصليح', style: context.text.titleSmall),
                const SizedBox(height: 4),
                Text(
                  switch (entry.difficultyLevel) {
                    1 => 'سهل${entry.diy ? '، ممكن تسويه بنفسك إذا عندك عدة بسيطة.' : '، بس الأفضل عند فيتر.'}',
                    2 => 'متوسط${entry.diy ? '، ممكن بنفسك إذا عندك خبرة وعدة.' : '، يحتاج فيتر.'}',
                    3 => 'صعب، يحتاج فيتر متمرس وجهاز فحص.',
                    _ => 'للورشة المختصة فقط.',
                  },
                  style: context.text.bodyMedium,
                ),
              ],
            ],
          ),
        ),
        // ---- the part
        if (part.what.isNotEmpty || samePart > 1) ...[
          BlockTitle('شنو هي القطعة؟', note: part.name),
          Rows(
            children: [
              if (part.what.isNotEmpty) Glass(radius: 22, padding: const EdgeInsets.all(17), child: SizedBox(width: double.infinity, child: Text(part.what, style: context.text.bodyMedium))),
              if (samePart > 1) GlassRow(leading: const IconTile(Icons.format_list_bulleted_rounded), title: 'كل كودات هذي القطعة (${thousands(samePart)})', onTap: () => openPart(context, entry.comp)),
            ],
          ),
        ],
        // ---- reading the code itself
        const BlockTitle('معنى خانات الكود'),
        Block(
          child: Column(
            children: [
              for (final (i, piece) in dissect(entry.code, entry).indexed)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
                  child: Row(
                    children: [
                      Tile(width: 54, height: 40, child: CodeText(piece.chars, size: 18)),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [Text(piece.title, style: context.text.labelSmall), Text(piece.meaning, style: context.text.bodyMedium!.copyWith(height: 1.5))],
                        ),
                      ),
                    ],
                  ),
                ),
              if (notes.isNotEmpty) between,
              for (final (i, (word, text)) in notes.indexed)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text.rich(TextSpan(style: context.text.bodyMedium, children: [TextSpan(text: '$word: ', style: TextStyle(fontWeight: FontWeight.w700, color: p.ink)), TextSpan(text: text)])),
                  ),
                ),
            ],
          ),
        ),
        // ---- other meanings
        if (entry.variants.isNotEmpty) ...[
          const BlockTitle('معاني ثانية لنفس الكود', note: 'نفس الماركة، حسب الموديل أو السنة.'),
          Block(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, v) in entry.variants.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Text(v.$1, style: context.text.bodyMedium), Text(v.$2, textDirection: TextDirection.ltr, style: context.text.labelSmall)],
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (others.isNotEmpty) ...[
          const BlockTitle('معناه بماركات ثانية', note: 'نفس الرقم يعني شي مختلف من شركة لشركة.'),
          Rows(children: [for (final e in others) CodeTile(entry: e, note: db.tableName(e.table), onTap: () => onPick(e))]),
        ],
        if (entry.related.isNotEmpty) ...[
          const BlockTitle('كودات تجي وياه أو قريبة منه'),
          Rows(
            children: [
              for (final r in entry.related)
                if (db.entry('generic', r) case final e?) CodeTile(entry: e, onTap: () => openEntry(context, e)),
            ],
          ),
        ],
        if (entry.isGeneric) Padding(padding: const EdgeInsets.only(top: 24), child: _English(entry: entry)),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Text('الشرح يساعدك تفهم الكود وتناقش الفيتر، وما يغني عن فحص السيارة. لا تبدّل قطعة بس لأن اسمها مذكور بالكود.', style: context.text.bodySmall),
        ),
      ],
    );
  }
}

class _CauseRow extends StatefulWidget {
  const _CauseRow({required this.cause, required this.likelihood});
  final Cause cause;
  final Likelihood likelihood;

  @override
  State<_CauseRow> createState() => _CauseRowState();
}

class _CauseRowState extends State<_CauseRow> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final level = 3 - widget.likelihood.index;
    final label = const ['احتمال كبير', 'احتمال متوسط', 'احتمال قليل'][widget.likelihood.index];
    return Semantics(
      expanded: _open,
      child: Glass(
        radius: 18,
        onTap: () => setState(() => _open = !_open),
        padding: const EdgeInsets.fromLTRB(16, 13, 12, 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var i = 1; i <= 3; i++)
                          Container(
                            width: 5,
                            height: 5.0 + i * 4,
                            margin: const EdgeInsetsDirectional.only(end: 3),
                            decoration: BoxDecoration(color: i <= level ? p.accent : p.ink.withValues(alpha: .16), borderRadius: BorderRadius.circular(2)),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text(widget.cause.text, style: context.text.bodyMedium!.copyWith(fontWeight: FontWeight.w500, color: p.ink)), Text(label, style: context.text.labelSmall)],
                  ),
                ),
                AnimatedRotation(turns: _open ? .5 : 0, duration: const Duration(milliseconds: 220), curve: soft, child: Icon(Icons.expand_more, color: p.faint)),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 240),
              curve: soft,
              alignment: Alignment.topCenter,
              child: _open
                  ? Padding(
                      padding: const EdgeInsetsDirectional.only(start: 35, top: 9, end: 8),
                      child: Align(alignment: AlignmentDirectional.centerStart, child: Text(widget.cause.tip, style: context.text.bodyMedium!.copyWith(color: p.dim))),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}

/// Longer technical text from the data source, read from disk only when it is opened.
class _English extends StatefulWidget {
  const _English({required this.entry});
  final CodeEntry entry;

  @override
  State<_English> createState() => _EnglishState();
}

class _EnglishState extends State<_English> {
  Future<String?>? _text;

  @override
  Widget build(BuildContext context) => Fold(
        title: 'تفاصيل فنية للفيتر (إنكليزي)',
        onOpen: () => _text ??= AppScope.of(context).db.english(widget.entry),
        builder: (context) => FutureBuilder(
          future: _text,
          builder: (context, snap) => snap.connectionState != ConnectionState.done
              ? const Padding(padding: EdgeInsets.all(12), child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2)))
              : Directionality(
                  textDirection: snap.data == null ? TextDirection.rtl : TextDirection.ltr,
                  child: SizedBox(width: double.infinity, child: SelectableText(snap.data ?? 'ماكو تفاصيل إضافية لهذا الكود بالمصدر.', style: context.text.bodyMedium)),
                ),
        ),
      );
}

/// The explanation as text for sending to someone.
String plainText(CodeDatabase db, CodeEntry e) {
  final hand = db.handWritten(e);
  return [
    '${e.code}: ${e.ar}',
    e.en,
    if (!e.isGeneric) 'خاص: ${db.tableName(e.table)}',
    '',
    'الخطورة: ${e.severity.label}. ${e.severity.advice}',
    '',
    'ليش ظهر: ${db.why(e)}',
    if (hand != null && hand.first.isNotEmpty) 'ابدي منين: ${hand.first}',
    if (e.causes.isNotEmpty) ...['', 'الأسباب المحتملة:', for (final c in e.causes) '- ${db.causes[c ~/ 3].text}'],
    '',
    'من تطبيق كاشف الأعطال',
  ].join('\n');
}
