/// Arabic text helpers for searching. People write the same word in many ways, so both the
/// stored text and the query go through [normalize].
library;

import 'dart:typed_data';

/// Marks above and below letters, and the line that only stretches a word.
const _marks = '\u064B\u064C\u064D\u064E\u064F\u0650\u0651\u0652\u0653\u0654\u0655\u0656\u0657\u0658\u0659\u065A\u065B\u065C\u065D\u065E\u065F\u0670\u0640';
const _letters = {
  'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ٱ': 'ا', 'ة': 'ه', 'ى': 'ي', 'ی': 'ي', 'ئ': 'ي', 'ؤ': 'و', 'ء': '',
  'گ': 'ك', 'ک': 'ك', 'چ': 'ج', 'پ': 'ب', 'ڤ': 'ف', 'ژ': 'ز', //
  '٠': '0', '١': '1', '٢': '2', '٣': '3', '٤': '4', '٥': '5', '٦': '6', '٧': '7', '٨': '8', '٩': '9',
  '۰': '0', '۱': '1', '۲': '2', '۳': '3', '۴': '4', '۵': '5', '۶': '6', '۷': '7', '۸': '8', '۹': '9',
};

/// What becomes of each of the 256 characters of the Arabic block, 0 for those that are left out.
final _arabic = () {
  final table = Uint16List.fromList([for (var i = 0; i < 256; i++) 0x600 + i]);
  for (final MapEntry(:key, :value) in _letters.entries) {
    table[key.codeUnitAt(0) - 0x600] = value.isEmpty ? 0 : value.codeUnitAt(0);
  }
  for (final mark in _marks.codeUnits) {
    table[mark - 0x600] = 0;
  }
  return table;
}();

String normalize(String text) {
  final lower = text.toLowerCase();
  final out = Uint16List(lower.length);
  var n = 0;
  for (var i = 0; i < lower.length; i++) {
    var ch = lower.codeUnitAt(i);
    if (ch >= 0x600 && ch < 0x700) ch = _arabic[ch - 0x600];
    if (ch == 0 || ch >= 0x200C && ch <= 0x200F) continue; // the second are invisible: joiners and directions
    out[n++] = ch;
  }
  return String.fromCharCodes(out, 0, n);
}

/// The code a person most likely means, or null: "p 0301", "P0301", "0301", "301", "٠٣٠١", "پ0301".
/// A partial code ("P03") is returned as typed so that lists can be filtered by it.
String? readCode(String input) {
  var t = normalize(input).replaceAll(RegExp(r'[\s\-_.]'), '').toUpperCase();
  if (t.isEmpty) return null;
  // the letter typed with an Arabic keyboard
  t = t.replaceFirst(RegExp('^(?:ب|بي)(?=[0-9])'), 'P');
  // most codes are engine codes, and people leave out the first characters: 420 is P0420
  if (RegExp(r'^\d{4}$').hasMatch(t)) t = 'P$t';
  if (RegExp(r'^\d{3}$').hasMatch(t)) t = 'P0$t';
  return RegExp(r'^[PCBU](?:[0-3][0-9A-F]{0,3})?$').hasMatch(t) ? t : null;
}

bool isFullCode(String? code) => code != null && code.length == 5;
