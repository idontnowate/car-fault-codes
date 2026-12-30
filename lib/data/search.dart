import 'arabic.dart';
import 'database.dart';
import 'models.dart';

/// Words people use in the workshop -> the words used in the database.
/// Every string is compared after [normalize]. A spelling may contain a space.
const _synonyms = <List<String>, List<String>>{
  ['بلكات', 'بلك', 'بواجي', 'بوجيه', 'شمعات الاحتراق', 'spark plug', 'plugs']: ['تفويت', 'اشعال', 'spark'],
  ['تقطيع', 'يقطع', 'تقطع', 'تفتفه', 'تفتف', 'رجه', 'ترجف', 'misfire']: ['تفويت'],
  ['كير', 'قير', 'جير', 'كيربوكس', 'قيربوكس', 'ناقل', 'gearbox']: ['ناقل الحركه', 'كير', 'transmission'],
  ['كتلايزر', 'كاتلايزر', 'كتلايزور', 'دبه التلوث', 'دبه البيئه', 'علبه البيئه', 'دبه الرصاص', 'catalytic']: ['كتلايزر'],
  ['نوزل', 'نوزلات', 'نوازل', 'بخاخات', 'انجكتر', 'انجكترات', 'injector']: ['بخاخ'],
  ['بلف الماي', 'ترموستات', 'ثيرموستات', 'ترموستات']: ['ثرموستات'],
  ['طرمبه', 'بمبه', 'ترمبه', 'pump']: ['مضخه', 'طرمبه'],
  ['دينمو', 'داينمو', 'دينامو', 'مولد', 'alternator']: ['دينمو', 'مولد'],
  ['سلف', 'مارش', 'ستارتر', 'starter']: ['سلف', 'بادي'],
  ['سنسر', 'سنسور', 'سينسر', 'sensor']: ['حساس'],
  ['حساس الدخان', 'حساس دخان', 'حساس الشكمان', 'لمدا', 'لامبدا', 'اوكسجين', 'اكسجين', 'oxygen']: ['اوكسجين', 'o2'],
  ['ماي', 'حراره المحرك', 'حراره الماي', 'coolant']: ['سايل التبريد', 'تبريد', 'حراره'],
  ['رديتر', 'ردياتير', 'رادييتر', 'radiator']: ['راديتر', 'مروحه', 'تبريد'],
  ['كندشن', 'كوندشن', 'مكيف', 'تكييف', 'سبلت', 'ايركندشن']: ['مكيف', 'تكييف', 'مقصوره'],
  ['كمبرسر', 'كمبروسر', 'كومبريسر', 'compressor']: ['كمبروسر', 'كمبريسر', 'ضاغط'],
  ['بريك', 'بريكات', 'فرامل', 'فريم', 'brake']: ['فرامل', 'abs'],
  ['ستيرن', 'ستيرنك', 'سكان', 'مقود', 'steering']: ['مقود', 'ستيرنك'],
  ['كرنك', 'كرنكشفت', 'crank']: ['كرنك'],
  ['كامه', 'كامشفت', 'كام', 'كامات', 'cam']: ['كامات'],
  ['تايمنك', 'تايمن', 'سير', 'جنزير', 'timing']: ['توقيت', 'تايمنك'],
  ['توربو', 'توربين', 'تيربو', 'turbo']: ['تيربو'],
  ['ثروتل', 'بوابه الهواء', 'خانق', 'بوابه', 'throttle']: ['ثروتل', 'خانق', 'بوابه الهواء'],
  ['ايرباك', 'ايرباج', 'ايرباكات', 'وساده', 'وسايد', 'airbag']: ['وساده', 'وساي', 'ايرباك'],
  ['اسطوانه', 'اسطوانات', 'سلندر', 'سلندرات', 'بستم', 'cylinder']: ['سلندر'],
  ['بانزين', 'بنزين', 'وقود', 'فيول', 'كاز', 'ديزل', 'fuel']: ['وقود'],
  ['دهن', 'زيت', 'oil']: ['زيت'],
  ['باتري', 'بطاريه', 'battery']: ['بطاريه', 'جهد'],
  ['فلتر البييه', 'دي بي اف', 'سخام', 'dpf']: ['dpf', 'جزييات'],
  ['يوريا', 'ادبلو', 'adblue', 'def']: ['يوريا'],
  ['مفتاح', 'سويج', 'سويتش', 'switch']: ['مفتاح', 'سويج'],
  ['شمعات', 'شمعه', 'كلو', 'glow']: ['شمع'],
  ['دعسه', 'دواسه', 'pedal']: ['دواسه'],
  ['فقير', 'lean']: ['فقير'],
  ['غني', 'rich']: ['غني'],
  ['تاير', 'تايرات', 'اطار', 'اطارات', 'tire']: ['اطار', 'tire'],
  ['دبل', 'فورويل', 'فور ويل', '4x4', 'awd']: ['4x4', 'توزيع', 'نقل الحركه'],
  ['كلج', 'كلتش', 'كليج', 'دبرياج', 'clutch']: ['كلتش', 'كلج'],
  ['كويلات', 'كويل', 'coil']: ['كويل', 'اشعال'],
  ['هايبرد', 'هجين', 'hybrid']: ['هايبرد', 'الجهد العالي'],
  ['شبكه', 'كان', 'can']: ['شبكه', 'الاتصال'],
  ['نوك', 'طرق', 'knock']: ['طرق', 'knock'],
  ['راديو', 'مسجل', 'شاشه', 'radio']: ['راديو', 'مسجل', 'شاشه', 'صوت'],
  ['ماف', 'maf']: ['maf', 'تدفق الهواء'],
  ['ماب', 'map']: ['map', 'ضغط مجمع'],
  ['egr', 'اي جي ار']: ['egr'],
};

final _lookup = {
  for (final e in _synonyms.entries)
    for (final word in e.key) normalize(word): e.value.map(normalize).toList(),
};
final _phrases = _lookup.keys.where((k) => k.contains(' ')).toList()..sort((a, b) => b.length - a.length);

/// Codes that bring most cars to the workshop. They come first when they fit the words.
const _frequent = {
  'P0300', 'P0301', 'P0302', 'P0303', 'P0304', 'P0420', 'P0430', 'P0171', 'P0174', 'P0172', 'P0175', 'P0440', 'P0442', 'P0455', 'P0456', 'P0457', 'P0446', //
  'P0128', 'P0117', 'P0118', 'P0116', 'P0217', 'P0135', 'P0141', 'P0131', 'P0132', 'P0133', 'P0136', 'P0335', 'P0336', 'P0340', 'P0341', 'P0016', 'P0011', //
  'P0401', 'P0402', 'P0403', 'P0505', 'P0506', 'P0507', 'P0700', 'P0705', 'P0715', 'P0720', 'P0730', 'P0741', 'P0750', 'P0562', 'P0563', 'P0620', 'P0113', //
  'P0101', 'P0102', 'P0106', 'P0107', 'P0121', 'P0122', 'P2135', 'P2138', 'P0325', 'P0327', 'P0299', 'P0234', 'P0087', 'P0190', 'P0201', 'P0202', 'P0230', //
  'P0351', 'P0352', 'P0480', 'P0500', 'P0520', 'P0524', 'P0532', 'P0571', 'P0601', 'P0606', 'P0615', 'P2002', 'P2463', 'P0A80', 'C0035', 'C0040', 'U0100', 'U0121', //
};

const _stop = {'كود', 'رمز', 'عطل', 'خلل', 'مشكله', 'سياره', 'السياره', 'في', 'من', 'على', 'مال', 'ال', 'the', 'of', 'code'};

/// The alternatives accepted for each word of a query.
List<List<String>> parseQuery(String query) {
  var q = ' ${normalize(query).replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')} ';
  final groups = <List<String>>[];
  for (final p in _phrases) {
    for (final spelling in [p, 'ال$p']) {
      if (q.contains(' $spelling ')) {
        q = q.replaceFirst(' $spelling ', ' ');
        groups.add(_lookup[p]!);
      }
    }
  }
  final words = q.split(' ').where((w) => w.isNotEmpty).toList();
  for (final w in words) {
    if (words.length + groups.length > 1 && _stop.contains(w)) continue;
    final bare = _strip(w);
    groups.add(_lookup[w] ?? _lookup[bare] ?? [bare]);
  }
  return groups;
}

String _strip(String w) {
  for (final p in const ['وال', 'بال', 'لل', 'ال']) {
    if (w.startsWith(p) && w.length - p.length >= 3) return w.substring(p.length);
  }
  return w;
}

/// Short Latin names such as ABS must stand alone, or they turn up inside "absolute".
int _find(String key, String word) {
  bool latin(int i) => i >= 0 && i < key.length && key.codeUnitAt(i) >= 97 && key.codeUnitAt(i) <= 122;
  var at = key.indexOf(word);
  if (word.length > 3 || word.codeUnitAt(0) > 122) return at;
  while (at >= 0 && (latin(at - 1) || latin(at + word.length))) {
    at = key.indexOf(word, at + 1);
  }
  return at;
}

/// Codes whose title, part or English name contains every word of [query], best match first.
List<CodeEntry> searchText(CodeDatabase db, String query, CarMake? make, {int limit = 150}) {
  final groups = parseQuery(query);
  if (groups.isEmpty || groups.every((g) => g.every((w) => w.length < 2))) return const [];
  final whole = normalize(query).trim();
  final hits = <(double, CodeEntry)>[];
  for (final MapEntry(key: table, value: rows) in db.tables.entries) {
    final own = table == make?.family;
    if (make != null && !own && table != 'generic') continue; // another make's list would only confuse
    for (final e in rows) {
      final key = e.searchKey;
      final titleEnd = key.indexOf(' | ');
      var score = own ? 2.0 : table == 'generic' ? 1.5 : 0.0;
      var all = true;
      for (final g in groups) {
        var best = 0.0;
        for (final w in g) {
          final at = _find(key, w);
          if (at < 0) continue;
          final atWordStart = at == 0 || key.codeUnitAt(at - 1) == 32 || key.startsWith('ال', at >= 2 ? at - 2 : 0);
          final s = (at < titleEnd ? 3.0 : 1.0) + (atWordStart ? 1.0 : 0.0) + (at < 24 ? .5 : 0);
          if (s > best) best = s;
        }
        if (best == 0) {
          all = false;
          break;
        }
        score += best;
      }
      if (!all) continue;
      if (whole.length > 3 && key.startsWith(whole)) score += 1;
      if (e.why >= 0) score += 1;
      if (e.isGeneric && _frequent.contains(e.code)) score += 2;
      score -= titleEnd / 400; // shorter titles are closer to what was asked
      hits.add((score, e));
    }
  }
  hits.sort((a, b) => a.$1 != b.$1 ? b.$1.compareTo(a.$1) : a.$2.code.compareTo(b.$2.code));
  return [for (final h in hits.take(limit)) h.$2];
}
