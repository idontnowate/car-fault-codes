/// Arabic text helpers for searching. People write the same word in many ways, so both the
/// stored text and the query go through [normalize].
library;

final _marks = RegExp('[\u064B-\u065F\u0670\u0640\u200C-\u200F]');
const _letters = {
  'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ٱ': 'ا', 'ة': 'ه', 'ى': 'ي', 'ی': 'ي', 'ئ': 'ي', 'ؤ': 'و', 'ء': '',
  'گ': 'ك', 'ک': 'ك', 'چ': 'ج', 'پ': 'ب', 'ڤ': 'ف', 'ژ': 'ز', //
  '٠': '0', '١': '1', '٢': '2', '٣': '3', '٤': '4', '٥': '5', '٦': '6', '٧': '7', '٨': '8', '٩': '9',
  '۰': '0', '۱': '1', '۲': '2', '۳': '3', '۴': '4', '۵': '5', '۶': '6', '۷': '7', '۸': '8', '۹': '9',
};

String normalize(String text) {
  final out = StringBuffer();
  for (final ch in text.replaceAll(_marks, '').toLowerCase().split('')) {
    out.write(_letters[ch] ?? ch);
  }
  return out.toString();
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
