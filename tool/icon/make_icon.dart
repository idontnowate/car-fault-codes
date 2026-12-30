// Draws the app icon in every size Android, iOS and the web need, from the same sign as the opening animation (lib/ui/mark.dart).
//
// Usage: flutter test tool/icon/make_icon.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:kashif_aatal/ui/mark.dart';
import 'package:material_ui/material_ui.dart';

enum Shape { square, rounded, circle }

/// [share] is the part of the side that the drawing square of the sign takes.
Future<ui.Image> draw(int side, {Shape shape = Shape.square, bool ground = true, bool sign = true, bool plain = false, double share = 1}) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final all = Rect.fromLTWH(0, 0, side.toDouble(), side.toDouble());
  switch (shape) {
    case Shape.square:
    case Shape.rounded:
      canvas.clipRRect(RRect.fromRectAndRadius(all, Radius.circular(shape == Shape.rounded ? side * .23 : 0)));
    case Shape.circle:
      canvas.clipPath(Path()..addOval(all));
  }
  if (ground) Mark.ground(canvas, all);
  if (sign) {
    // thicker lines where there are few pixels
    final stroke = side < 40 ? 27.0 : (side < 80 ? 21.0 : 17.0);
    // the middle of the engine is a little above the middle of its square
    final box = Rect.fromCenter(center: all.center.translate(0, side * share * .004), width: side * share, height: side * share);
    if (plain) canvas.saveLayer(all, Paint()..colorFilter = const ColorFilter.mode(Colors.white, BlendMode.srcIn));
    Mark.paint(canvas, box, stroke: stroke, fill: plain ? 0 : 1, glow: plain ? 0 : 1);
    if (plain) canvas.restore();
  }
  return recorder.endRecording().toImage(side, side);
}

int crc32(List<int> bytes) {
  var crc = 0xFFFFFFFF;
  for (final b in bytes) {
    crc ^= b;
    for (var i = 0; i < 8; i++) {
      crc = crc & 1 == 1 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}

/// The App Store refuses icons with an alpha channel, and Flutter always writes one.
Future<Uint8List> opaquePng(ui.Image image) async {
  final rgba = (await image.toByteData())!.buffer.asUint8List();
  final w = image.width, h = image.height;
  final rows = Uint8List((w * 3 + 1) * h);
  for (var y = 0, o = 0; y < h; y++) {
    rows[o++] = 0;
    for (var x = 0; x < w; x++) {
      final i = (y * w + x) * 4;
      rows.setRange(o, o += 3, rgba, i);
    }
  }
  final out = BytesBuilder()..add([137, 80, 78, 71, 13, 10, 26, 10]);
  void chunk(String type, List<int> data) {
    final body = [...ascii.encode(type), ...data];
    out
      ..add((ByteData(4)..setUint32(0, data.length)).buffer.asUint8List())
      ..add(body)
      ..add((ByteData(4)..setUint32(0, crc32(body))).buffer.asUint8List());
  }

  chunk('IHDR', [...(ByteData(8)..setUint32(0, w)..setUint32(4, h)).buffer.asUint8List(), 8, 2, 0, 0, 0]);
  chunk('IDAT', ZLibEncoder(level: 9).convert(rows));
  chunk('IEND', const []);
  return out.takeBytes();
}

Future<void> save(Future<ui.Image> image, String path, {bool opaque = false}) async {
  final im = await image;
  final bytes = opaque ? await opaquePng(im) : (await im.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(bytes);
}

void main() {
  test('icons', () async {
    const res = 'android/app/src/main/res';
    for (final (name, k) in const [('mdpi', 1.0), ('hdpi', 1.5), ('xhdpi', 2.0), ('xxhdpi', 3.0), ('xxxhdpi', 4.0)]) {
      final old = (48 * k).round(), layer = (108 * k).round();
      await save(draw(old, shape: Shape.rounded, share: 1.12), '$res/mipmap-$name/ic_launcher.png');
      await save(draw(old, shape: Shape.circle, share: 1.02), '$res/mipmap-$name/ic_launcher_round.png');
      // phones cut the layers of an adaptive icon to their own shape; only the middle is sure to be seen
      await save(draw(layer, sign: false), '$res/mipmap-$name/ic_launcher_background.png', opaque: true);
      await save(draw(layer, ground: false, share: .8), '$res/mipmap-$name/ic_launcher_foreground.png');
      await save(draw(layer, ground: false, plain: true, share: .8), '$res/mipmap-$name/ic_launcher_monochrome.png');
    }
    const ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
    for (final Map entry in jsonDecode(File('$ios/Contents.json').readAsStringSync())['images']) {
      if (entry['filename'] == null) continue;
      final side = (double.parse(entry['size'].split('x')[0]) * int.parse((entry['scale'] ?? '1x')[0])).round();
      await save(draw(side, share: 1.18), '$ios/${entry['filename']}', opaque: true);
    }
    for (final side in const [192, 512]) {
      await save(draw(side, shape: Shape.rounded, share: 1.08), 'web/icons/Icon-$side.png');
      await save(draw(side, share: .92), 'web/icons/Icon-maskable-$side.png', opaque: true);
    }
    await save(draw(32, shape: Shape.rounded, share: 1.2), 'web/favicon.png');
  });
}
