// Draws the small pictures of the opened parts and writes down the names of their pieces. Started by part_pictures.sh.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kashif_aatal/car/inside/parts.dart';
import 'package:kashif_aatal/ui/car/garage.dart';
import 'package:kashif_aatal/ui/car/photo.dart';

void main() {
  test('pictures', () async {
    final out = Platform.environment['OUT']!, names = StringBuffer();
    for (final MapEntry(key: id, value: inside) in insides.entries) {
      final (model, bits, owner) = buildPart(id);
      final part = Opened(inside, model, bits, owner);
      names.writeln("  '$id': '${bits.map((b) => b.name).join('|')}',");
      for (final dark in const [true, false]) {
        final photo = await photograph(part, const Size(180, 126), ratio: 6, dark: dark);
        final png = await photo.image.toByteData(format: ui.ImageByteFormat.png);
        File('$out/${dark ? 'dark' : 'light'}-$id.png').writeAsBytesSync(png!.buffer.asUint8List());
        photo.image.dispose();
      }
    }
    File('lib/car/inside/contents.dart').writeAsStringSync('''
/// The names of the inner pieces of each part, to search in them and to count them without building every part.
/// Made by tool/part_pictures.sh.
const contents = <String, String>{
$names};
''');
  }, timeout: const Timeout(Duration(minutes: 5)));
}
