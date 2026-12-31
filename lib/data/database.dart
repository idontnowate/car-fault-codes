import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'arabic.dart';
import 'models.dart';

const _dir = 'assets/db/';

/// Reads JSON straight from the bytes of a file.
final _json = utf8.decoder.fuse(json.decoder);

/// What the database knows about a code for the selected car.
class Lookup {
  const Lookup(this.code, this.entry, this.others);
  final String code;

  /// the meaning that applies to the selected make, or the standard meaning
  final CodeEntry? entry;

  /// meanings of the same code for other makes
  final List<CodeEntry> others;

  bool get isEmpty => entry == null && others.isEmpty;
}

/// All codes and texts, loaded once at start. Nothing here needs the internet.
class CodeDatabase {
  CodeDatabase._({
    required this.tables,
    required this.parts,
    required this.faults,
    required this.causes,
    required this.symptoms,
    required this.steps,
    required this.typical,
    required this.explanations,
    required this.familyNames,
    required this.makes,
    required this.popular,
    required this.groups,
    required this.uniqueCodes,
  }) {
    for (final MapEntry(key: name, value: rows) in tables.entries) {
      _index[name] = {for (final e in rows) e.code: e};
    }
  }

  /// table name -> entries sorted by code
  final Map<String, List<CodeEntry>> tables;
  final List<Part> parts;
  final List<FaultKind> faults;
  final List<Cause> causes;
  final List<String> symptoms;
  final List<String> steps;
  final Map<int, String> typical;
  final List<Explanation> explanations;
  final Map<String, String> familyNames;
  final List<CarMake> makes;
  final List<String> popular;
  final List<(String, String)> groups;
  final int uniqueCodes;

  final _index = <String, Map<String, CodeEntry>>{};
  final _ordered = <String, List<CodeEntry>>{};
  final _english = <String, Future<Map<String, String>>>{};

  int get totalEntries => tables.values.fold(0, (n, rows) => n + rows.length);
  int get genericCount => tables['generic']!.length;
  Iterable<CodeEntry> get all => tables.values.expand((rows) => rows);

  static List<String> _tableNames(Uint8List kb) => ((_json.convert(kb) as Map<String, dynamic>)['counts'] as Map<String, dynamic>).keys.toList();

  static Future<CodeDatabase> load([AssetBundle? bundle]) async {
    final b = bundle ?? rootBundle;
    Future<Uint8List> read(String name) async => Uint8List.sublistView(await b.load('$_dir$name'));
    final kb = await read('kb.json');
    final names = await compute(_tableNames, kb); // away from the thread that draws the opening animation
    final files = await Future.wait([for (final n in names) read('codes_$n.json')]);
    return compute(_parse, (kb, Map.fromIterables(names, files)));
  }

  /// A whole table the way people look for codes: engine first, then brakes, body and network.
  List<CodeEntry> list(String table) => _ordered[table] ??= [
        for (final system in const ['P', 'C', 'B', 'U']) ...tables[table]!.where((e) => e.code[0] == system),
      ];

  CodeEntry? entry(String table, String code) => _index[table]?[code];

  CodeEntry? byId(String id) {
    final cut = id.indexOf(':');
    return cut < 0 ? null : entry(id.substring(0, cut), id.substring(cut + 1));
  }

  CarMake? make(String? id) => makes.where((m) => m.id == id).firstOrNull;

  /// The meaning of [code] for [make] (or for no make in particular).
  Lookup lookup(String code, CarMake? make) {
    final family = make?.family;
    final entry = (family == null ? null : this.entry(family, code)) ?? this.entry('generic', code);
    return Lookup(code, entry, [
      for (final t in tables.keys)
        if (t != 'generic' && t != entry?.table)
          ?this.entry(t, code),
    ]);
  }

  /// Codes that start with [prefix], those of the selected make first.
  List<CodeEntry> startingWith(String prefix, CarMake? make, {int limit = 60}) {
    final out = <CodeEntry>[];
    for (final t in {?make?.family, 'generic', if (make == null) ...tables.keys}) {
      final rows = tables[t]!;
      for (var i = _lowerBound(rows, prefix); i < rows.length && rows[i].code.startsWith(prefix); i++) {
        out.add(rows[i]);
        if (out.length >= limit) return out;
      }
    }
    return out;
  }

  static int _lowerBound(List<CodeEntry> rows, String code) {
    var lo = 0, hi = rows.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      rows[mid].code.compareTo(code) < 0 ? lo = mid + 1 : hi = mid;
    }
    return lo;
  }

  Part part(CodeEntry e) => parts[e.comp];

  Explanation? handWritten(CodeEntry e) => e.why < 0 ? null : explanations[e.why];

  /// Why the code appeared, in Arabic: written by hand for the common codes, composed for the others.
  String why(CodeEntry e) => handWritten(e)?.why ?? faults[e.fault].explain(e.partClass, part(e));

  String tableName(String table) => switch (table) {
        'generic' => 'عام لكل السيارات',
        'other' => 'الماركة غير محددة بالمصدر، أغلبها فورد',
        _ => familyNames[table] ?? table,
      };

  /// Longer English description, only for the standard codes. Kept in small files that are read on demand.
  Future<String?> english(CodeEntry e, [AssetBundle? bundle]) async {
    if (!e.isGeneric) return null;
    final shard = e.code.substring(0, 3);
    final texts = await (_english[shard] ??= (bundle ?? rootBundle)
        .loadString('${_dir}en/$shard.json', cache: false)
        .then((s) => (jsonDecode(s) as Map<String, dynamic>).cast<String, String>())
        .catchError((Object _) => <String, String>{}));
    return texts[e.code];
  }
}

CodeDatabase _parse((Uint8List, Map<String, Uint8List>) input) {
  final (kbBytes, files) = input;
  final kb = _json.convert(kbBytes) as Map<String, dynamic>;
  List<String> strings(Object? v) => (v as List).cast<String>();
  final parts = [for (final p in kb['comps'] as List) Part(p[0], p[1], p[2], p[3], p[4])];
  final partKeys = [for (final p in parts) normalize(p.name)];

  CodeEntry entry(String table, List<dynamic> r) => CodeEntry(
        table: table,
        code: r[0],
        ar: r[1],
        en: r[2],
        comp: r[3],
        fault: r[4],
        partClass: r[5],
        severity: Severity.values[(r[6] as int) - 1],
        flags: r[7],
        difficulty: r[8],
        causes: (r[9] as List).cast<int>(),
        ownCauses: r[10] == 1,
        symptoms: (r[11] as List).cast<int>(),
        steps: (r[12] as List).cast<int>(),
        why: r[13],
        related: strings(r[14]),
        variants: [for (final v in r[15] as List) (v[0] as String, v[1] as String)],
        partKey: partKeys[r[3]],
      );

  return CodeDatabase._(
    tables: {
      for (final f in files.entries)
        f.key: [for (final r in _json.convert(f.value)! as List) entry(f.key, r as List)],
    },
    parts: parts,
    faults: [for (final f in kb['faults'] as List) FaultKind(f[0], f[1], (f[2] as Map).cast<String, String>())],
    causes: [for (final c in kb['causes'] as List) Cause(c[0], c[1])],
    symptoms: strings(kb['symptoms']),
    steps: strings(kb['steps']),
    typical: {for (final t in (kb['typical'] as Map).entries) int.parse(t.key): t.value as String},
    explanations: [for (final w in kb['whys'] as List) Explanation(w[0], w[1])],
    familyNames: (kb['families'] as Map).cast<String, String>(),
    makes: [
      for (final m in kb['makes'] as List) CarMake(m[0], m[1], m[2], (m[3] as String).isEmpty ? null : m[3], m[4]),
    ],
    popular: strings(kb['popular']),
    groups: [for (final g in kb['groups'] as List) (g[0] as String, g[1] as String)],
    uniqueCodes: kb['uniqueCodes'],
  );
}
