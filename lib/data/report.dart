import '../car/places.dart';
import 'database.dart';
import 'models.dart';
import 'store.dart';

const _from = 'من تطبيق كاشف الأعطال';

/// The explanation of a code as text, for sending to someone. Each line begins with an Arabic word, so that
/// it reads from right to left in every app.
String codeText(CodeDatabase db, CodeEntry e) {
  final hand = db.handWritten(e), place = placeOf(db, e);
  return [
    'كود ${e.code}: ${e.ar}',
    if (!e.isGeneric) 'خاص: ${db.tableName(e.table)}',
    '',
    'الخطورة: ${e.severity.label}. ${e.severity.advice}',
    '',
    if (!place.vague) 'المكان: ${place.name}. ${place.text}',
    'ليش ظهر: ${db.why(e)}',
    if (hand != null && hand.first.isNotEmpty) 'ابدي منين: ${hand.first}',
    if (e.causes.isNotEmpty) ...['', 'الأسباب المحتملة:', for (final c in e.causes) '• ${db.causes[c ~/ 3].text}'],
    '',
    'الاسم الإنكليزي: ${e.en}',
    _from,
  ].join('\n');
}

/// One reading of the car as text, for the mechanic. The chassis number stays out: it says whose car it is.
String scanText(CodeDatabase db, ScanRecord r, {bool demo = false}) {
  final make = db.make(r.makeId);
  final t = r.time.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  List<String> group(String title, List<String> codes) => [
    if (codes.isNotEmpty) ...['', '$title:'],
    for (final code in codes)
      if (db.lookup(code, make).entry case final e?) ...[
        '• كود $code: ${e.ar}',
        '   الخطورة: ${e.severity.label}${e.causes.isEmpty ? '' : '. أول شي يتفحص: ${db.causes[e.causes.first ~/ 3].text}'}',
      ] else
        '• كود $code: كود خاص بالشركة',
  ];
  return [
    if (demo) 'تجربة على سيارة وهمية',
    make == null ? 'تقرير فحص السيارة' : 'تقرير فحص سيارة ${make.ar}',
    'التاريخ: ${t.year}/${t.month}/${t.day} الساعة ${two(t.hour)}:${two(t.minute)}',
    if (r.total == 0) ...['', 'كمبيوتر المحرك ما مخزّن أي كود.'],
    ...group('كودات مؤكدة', r.stored),
    ...group('كودات معلّقة (ظهرت مرة وبعدها ما تأكدت)', r.pending),
    ...group('كودات دائمة (تروح وحدها بعد التصليح)', [for (final c in r.permanent) if (!r.stored.contains(c)) c]),
    '',
    _from,
  ].join('\n');
}
