import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kashif_aatal/data/arabic.dart';
import 'package:kashif_aatal/data/database.dart';
import 'package:kashif_aatal/data/models.dart';
import 'package:kashif_aatal/data/search.dart';
import 'package:kashif_aatal/data/vin.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late CodeDatabase db;
  setUpAll(() async => db = await CodeDatabase.load());

  group('database', () {
    test('has the expected size', () {
      expect(db.genericCount, greaterThan(9500));
      expect(db.totalEntries, greaterThan(14900));
      expect(db.uniqueCodes, {for (final e in db.all) e.code}.length);
      expect(db.makes.length, greaterThan(60));
    });

    test('every entry is complete and points to existing texts', () {
      final arabic = RegExp('[\u0621-\u064A]');
      final code = RegExp(r'^[PCBU][0-3][0-9A-F]{3}$');
      for (final e in db.all) {
        final where = '${e.table} ${e.code}';
        expect(code.hasMatch(e.code), isTrue, reason: where);
        expect(arabic.hasMatch(e.ar), isTrue, reason: '$where has no Arabic title');
        expect(e.en.trim(), isNotEmpty, reason: where);
        expect(arabic.hasMatch(db.why(e)), isTrue, reason: '$where has no explanation');
        expect(db.why(e), isNot(contains('{')), reason: where);
        expect(e.comp, inInclusiveRange(0, db.parts.length - 1), reason: where);
        expect(e.causes.every((c) => c >= 0 && c ~/ 3 < db.causes.length), isTrue, reason: where);
        expect(e.symptoms.every((s) => s >= 0 && s < db.symptoms.length), isTrue, reason: where);
        expect(e.steps, isNotEmpty, reason: where);
        expect(e.steps.every((s) => s >= 0 && s < db.steps.length), isTrue, reason: where);
        expect(e.why, lessThan(db.explanations.length), reason: where);
        for (final r in e.related) {
          expect(db.entry('generic', r), isNotNull, reason: '$where relates to unknown $r');
        }
      }
    });

    test('tables are sorted and have no code twice', () {
      for (final rows in db.tables.values) {
        for (var i = 1; i < rows.length; i++) {
          expect(rows[i - 1].code.compareTo(rows[i].code), lessThan(0), reason: '${rows[i].table} ${rows[i].code}');
        }
      }
    });

    test('makes point to existing tables and groups', () {
      final groups = {for (final g in db.groups) g.$1};
      for (final m in db.makes) {
        expect(m.family == null || db.tables.containsKey(m.family), isTrue, reason: m.id);
        expect(groups, contains(m.group), reason: m.id);
        expect(m.monogram, isNotEmpty);
      }
      for (final p in db.popular) {
        expect(db.make(p), isNotNull, reason: p);
      }
      final page = File('web/flutter_bootstrap.js').readAsStringSync();
      expect(RegExp(r"const tables = \[(.*)\]").firstMatch(page)![1]!.replaceAll("'", '').split(', ').toSet(), db.tables.keys.toSet(), reason: 'in a browser the page downloads them beside the app');
    });

    test('english details exist for standard codes', () async {
      final text = await db.english(db.entry('generic', 'P0420')!);
      expect(text, isNotNull);
      expect(text!.length, greaterThan(80));
    });
  });

  group('lookup', () {
    test('a standard code is the same for every make', () {
      for (final m in [null, db.make('toyota'), db.make('chery')]) {
        final r = db.lookup('P0301', m);
        expect(r.entry!.table, 'generic');
        expect(r.entry!.severity, Severity.high);
      }
    });

    test('General Motors gives four standard numbers to its wheel sensors', () {
      for (final (code, side) in const [('C0035', 'أمام يسار'), ('C0040', 'أمام يمين'), ('C0045', 'خلف يسار'), ('C0050', 'خلف يمين')]) {
        final e = db.lookup(code, db.make('chevrolet')).entry!;
        expect((e.table, e.ar.contains('سرعة العجلة ($side)'), db.handWritten(e) != null), ('gm', true, true), reason: code);
        expect(db.lookup(code, db.make('gmc')).entry!.table, 'gm');
        expect(db.lookup(code, db.make('toyota')).entry!.table, 'generic');
        final open = db.lookup(code, null);
        expect((open.entry!.table, open.others.map((e) => e.table).contains('gm')), ('generic', true));
      }
    });

    test('a make code uses the table of the selected make', () {
      expect(db.lookup('P1135', db.make('lexus')).entry!.table, 'toyota');
      expect(db.lookup('P1326', db.make('kia')).entry!.table, 'hyundai');
    });

    test('without a make, make codes are offered as other meanings', () {
      final r = db.lookup('P1135', null);
      expect(r.entry, isNull);
      expect(r.others.map((e) => e.table), contains('toyota'));
    });

    test('unknown codes are empty', () => expect(db.lookup('P3FFF', null).isEmpty, isTrue));

    test('prefix lists are sorted and limited', () {
      final list = db.startingWith('P030', null, limit: 10);
      expect(list.first.code, 'P0300');
      expect(list.length, 10);
    });
  });

  group('typed codes', () {
    final cases = {
      'P0301': 'P0301', 'p 0301': 'P0301', '0301': 'P0301', '٠٣٠١': 'P0301', 'پ0301': 'P0301', 'ب0301': 'P0301', 'p0a80': 'P0A80', 'u0100': 'U0100',
      'P03': 'P03', 'C': 'C', 'P0301X': null, 'P4301': null, 'بخاخ': null, '': null, 'بنزين': null, 'P-0420': 'P0420', '301': 'P0301', //
    };
    cases.forEach((typed, want) => test('"$typed"', () => expect(readCode(typed), want)));
  });

  test('texts are compared without marks and in one spelling', () {
    expect(normalize('مُحَرِّك أمـــامي'), 'محرك امامي');
    expect(normalize('گير آلي، چك، ٣٥٪'), 'كير الي، جك، 35٪');
    expect(normalize('دبة\u200Cالتلوث ABS'), 'دبهالتلوث abs');
    expect(db.entry('generic', 'P0420')!.searchKey, endsWith('| catalyst system efficiency below threshold bank 1'));
  });

  group('search', () {
    List<String> codes(String q, {String? make}) => [for (final e in searchText(db, q, db.make(make))) e.code];

    test('finds trade words', () {
      expect(codes('تقطيع سلندر 3').take(5), contains('P0303'));
      expect(codes('كتلايزر').take(6), contains('P0420'));
      expect(codes('دبة التلوث').take(6), contains('P0420'));
      expect(codes('ثرموستات').take(6), contains('P0128'));
      expect(codes('بخاخ').take(20), contains('P0201'));
      expect(codes('نوزلات').take(20), contains('P0201'));
      expect(codes('حساس الكرنك').take(6), contains('P0335'));
      expect(codes('misfire').take(12), contains('P0300'));
    });

    test('puts the codes people meet first', () {
      expect(codes('تقطيع').take(5), contains('P0300'));
      expect(codes('خليط فقير').first, 'P0171');
      expect(codes('گير', make: 'hyundai').first, 'P0700');
      expect(codes('ABS').take(10).any((c) => c.startsWith('P01')), isFalse, reason: 'abs is not absolute');
    });

    test('keeps to the selected make and the standard codes', () {
      final tables = {for (final e in searchText(db, 'سولينويد', db.make('toyota'))) e.table};
      expect(tables.difference({'toyota', 'generic'}), isEmpty);
    });

    test('is quick enough to run while typing', () {
      final t = Stopwatch()..start();
      for (final q in ['حساس', 'بخاخ وقود', 'gear ratio', 'ابواب', 'ضغط زيت المحرك']) {
        searchText(db, q, null);
      }
      expect(t.elapsedMilliseconds / 5, lessThan(120));
    });
  });

  group('chassis number', () {
    final cases = {
      'JTDBR32E720123456': 'toyota', 'KMHDN46D06U123456': 'hyundai', 'KNADM4A35D6123456': 'kia', '2C3CDXBG5EH123456': 'dodge', '1C4RJFAG5FC123456': 'jeep', //
      'JTHBK262662123456': 'lexus', 'XXXXX': null, 'JT': null,
    };
    cases.forEach((vin, make) => test(vin, () => expect(makeFromVin(vin), make)));
    test('every make exists', () {
      for (final v in ['WBAXX', 'WDBXX', 'LVVXX', 'NAAXX', 'NASXX', 'LSJXX', 'SALXX']) {
        expect(db.make(makeFromVin(v)), isNotNull, reason: v);
      }
    });
  });
}
