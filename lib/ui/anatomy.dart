import '../data/models.dart';

/// What each character of a code says, in the order it is read.
class CodePiece {
  const CodePiece(this.chars, this.title, this.meaning);
  final String chars;
  final String title;
  final String meaning;
}

const systems = {
  'P': ('المحرك والگير', 'المحرك، الوقود، الإشعال، العادم، الگير، ومنظومة الهايبرد'),
  'C': ('الفرامل والشاصي', 'ABS، مانع الانزلاق، المقود، التعليق، حساسات العجلات'),
  'B': ('البدي والإيرباگ', 'الوسائد الهوائية، المكيّف، الأبواب والزجاج، الإضاءة'),
  'U': ('شبكة الكمبيوترات', 'الاتصال بين كمبيوترات السيارة (CAN)'),
};

const _powertrain = {
  '0': 'الوقود والهواء والعادم',
  '1': 'الوقود والهواء',
  '2': 'الوقود والبخاخات',
  '3': 'الإشعال وتفويت الاشتعال',
  '4': 'العادم والكتلايزر وأبخرة الوقود',
  '5': 'السرعة والخمول والمدخلات المساعدة',
  '6': 'كمبيوتر المحرك ودوائره',
  '7': 'الگير',
  '8': 'الگير',
  '9': 'الگير',
  'A': 'منظومة الهايبرد والكهرباء',
  'B': 'منظومة الهايبرد والكهرباء',
  'C': 'منظومة الهايبرد والكهرباء',
  'D': 'منظومة الهايبرد والكهرباء',
  'E': 'منظومة الهايبرد والكهرباء',
  'F': 'منظومة الهايبرد والكهرباء',
};

/// True when the code has one meaning for all makes. P2xxx and P34xx to P39xx are standard too,
/// so the table the entry came from decides whenever there is one.
bool isStandardCode(String code) {
  if (code.length < 2) return true;
  return switch (code[1]) {
    '0' => true,
    '1' => false,
    '2' => code[0] == 'P',
    _ => code[0] == 'U' || code[0] == 'P' && code.length > 2 && '456789ABCDEF'.contains(code[2]),
  };
}

List<CodePiece> dissect(String code, [CodeEntry? entry]) {
  final out = <CodePiece>[];
  if (code.isEmpty) return out;
  out.add(CodePiece(code[0], 'النظام', systems[code[0]]!.$1));
  if (code.length > 1) {
    final standard = entry?.isGeneric ?? isStandardCode(code);
    out.add(CodePiece(code[1], 'النوع', standard ? 'عام: نفس المعنى بكل السيارات' : 'خاص: المعنى يختلف حسب الماركة'));
  }
  if (code.length > 2) {
    final area = code[0] == 'P' && '02'.contains(code[1]) ? _powertrain[code[2]] : null;
    if (area != null) {
      out.add(CodePiece(code[2], 'المجموعة', area));
      if (code.length > 3) out.add(CodePiece(code.substring(3), 'رقم العطل', 'العطل المحدد داخل المجموعة'));
    } else {
      out.add(CodePiece(code.substring(2), 'رقم العطل', 'العطل المحدد داخل النظام'));
    }
  }
  return out;
}

/// Short notes for words that need explaining in a title.
List<(String, String)> legend(String title) => [
      if (title.contains('بنك'))
        ('بنك 1 وبنك 2', 'بنك 1 هو جهة المحرك اللي بيها السلندر رقم 1، وبنك 2 الجهة المقابلة (بمحركات V6 وV8). محرك 4 سلندر عنده بنك 1 فقط.'),
      if (RegExp('حساس [12]').hasMatch(title))
        ('حساس 1 وحساس 2', 'حساس 1 قبل الكتلايزر (يم المحرك)، وحساس 2 بعد الكتلايزر.'),
      if (title.contains('تماس مع الموجب') || title.contains('إشارة مرتفعة'))
        ('إشارة مرتفعة', 'الجهد الواصل للكمبيوتر أعلى من الطبيعي: سلك لامس كهرباء، أو دائرة مقطوعة، أو قطعة تالفة.'),
      if (title.contains('تماس مع الأرضي') || title.contains('إشارة منخفضة'))
        ('إشارة منخفضة', 'الجهد الواصل للكمبيوتر أوطأ من الطبيعي: سلك لامس البدن، أو تغذية ما توصل، أو قطعة تالفة.'),
      if (title.contains('سلندر')) ('رقم السلندر', 'السلندر 1 غالباً أول سلندر من جهة القوايش، بس الترتيب يختلف حسب المحرك. تأكد من مخطط سيارتك.'),
    ];
