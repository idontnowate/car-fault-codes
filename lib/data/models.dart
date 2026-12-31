/// The tables built by tool/build_db.py, as typed objects.
library;

import 'arabic.dart';

/// How serious a code is for the driver.
enum Severity {
  low('بسيط', 'تگدر تسوق عادي، صلّحه من يصير عندك وقت.'),
  medium('متوسط', 'تگدر تسوق، بس لا تأجّل التصليح.'),
  high('مهم', 'سوق بحذر لأقرب فيتر، وتجنّب السرعة والسفر.'),
  critical('خطر', 'وقّف بمكان أمين وطفّي السيارة. لا تكمّل السواقة.');

  const Severity(this.label, this.advice);
  final String label;
  final String advice;
}

/// One meaning of one code. The same code can have other meanings in other tables.
class CodeEntry {
  CodeEntry({
    required this.table,
    required this.code,
    required this.ar,
    required this.en,
    required this.comp,
    required this.fault,
    required this.partClass,
    required this.severity,
    required this.flags,
    required this.difficulty,
    required this.causes,
    required this.ownCauses,
    required this.symptoms,
    required this.steps,
    required this.why,
    required this.related,
    required this.variants,
    required this.partKey,
  });

  /// "generic", a make family such as "toyota", or "other" (make not recorded in the source).
  final String table;
  final String code;
  final String ar;

  /// [ar] with a number kept on the line of its word: "سلندر 1", "بنك 2"
  String get title => ar.replaceAll(_beforeNumber, '\u00A0');
  static final _beforeNumber = RegExp(r' (?=[0-9A-Z]{1,2}(?![0-9A-Za-z/]))');

  final String en;
  final int comp;
  final int fault;
  final String partClass;
  final Severity severity;
  final int flags;
  final int difficulty;

  /// index of the cause * 3 + likelihood (0 high, 1 medium, 2 low)
  final List<int> causes;

  /// true when the source names the causes for this very code, false when they are the usual ones of the part
  final bool ownCauses;
  final List<int> symptoms;
  final List<int> steps;

  /// index of the hand-written explanation, or -1
  final int why;
  final List<String> related;
  final List<(String, String)> variants;

  /// normalised name of the part
  final String partKey;

  /// Normalised Arabic title, part name and English title. Made for the first search and not at the start of the app.
  late final String searchKey = '${normalize(ar)} | $partKey | ${en.toLowerCase()}';

  bool get isGeneric => table == 'generic';
  bool get lightsMil => flags & 1 != 0;
  bool get emissions => flags & 2 != 0;
  bool get needsDriveCycles => flags & 4 != 0;
  bool get limpMode => flags & 8 != 0;
  bool get diy => difficulty > 10;

  /// 0 unknown, 1 easy, 2 medium, 3 hard, 4 workshop only
  int get difficultyLevel => difficulty % 10;

  /// Identifies this meaning in the saved lists.
  String get id => '$table:$code';
}

enum Likelihood { high, medium, low }

class Part {
  const Part(this.id, this.kind, this.name, this.inText, this.what);
  final String id;
  final String kind;
  final String name;

  /// the name as it reads inside a sentence
  final String inText;

  /// what the part does, may be empty
  final String what;
}

class FaultKind {
  const FaultKind(this.id, this.label, this.texts);
  final String id;
  final String label;
  final Map<String, String> texts;

  String explain(String partClass, Part part) => (texts[partClass] ?? texts['*'] ?? '').replaceAll('{x}', part.inText);
}

class Cause {
  const Cause(this.text, this.tip);
  final String text;
  final String tip;
}

class Explanation {
  const Explanation(this.why, this.first);
  final String why;

  /// what to check first
  final String first;
}

class CarMake {
  const CarMake(this.id, this.ar, this.en, this.family, this.group);
  final String id;
  final String ar;
  final String en;

  /// table with the codes of this make, or null when there is no open list for it
  final String? family;
  final String group;

  String get monogram {
    final letters = en.replaceAll(RegExp('[^A-Za-z]'), '');
    if (en == en.toUpperCase() && letters.length <= 4) return letters;
    final words = en.split(RegExp(r'[\s-]+')).where((w) => w.isNotEmpty).toList();
    return (words.length > 1 ? words[0][0] + words[1][0] : letters.substring(0, 2)).toUpperCase();
  }
}
