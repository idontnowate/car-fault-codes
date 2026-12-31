import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../obd/platform.dart';
import 'share_none.dart' if (dart.library.js_interop) 'share_web.dart';

/// Hands [text] to WhatsApp or any other app the user picks. Where the phone offers no such list, it is copied.
Future<void> shareText(BuildContext context, String text) async {
  final messenger = ScaffoldMessenger.of(context);
  if (await CarLink.share(text) || await shareFromBrowser(text)) return;
  await _copy(messenger, text);
}

Future<void> copyText(BuildContext context, String text) => _copy(ScaffoldMessenger.of(context), text);

Future<void> _copy(ScaffoldMessengerState messenger, String text) async {
  var done = true;
  try {
    await Clipboard.setData(ClipboardData(text: text));
  } on PlatformException {
    done = false; // a browser can refuse it
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(done ? 'انتسخ. تگدر تلصقه بالواتساب.' : 'المتصفح ما يسمح بالنسخ.')));
}
