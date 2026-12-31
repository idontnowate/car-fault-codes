import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('navigator')
external _Navigator get _navigator;

extension type _Navigator(JSObject _) implements JSObject {
  external JSPromise<JSAny?> share(_Data data);
}

extension type _Data._(JSObject _) implements JSObject {
  external factory _Data({String text});
}

/// Opens the browser's own list of apps. False when it has none, or when the page may not use it.
Future<bool> shareFromBrowser(String text) async {
  if (!_navigator.has('share')) return false;
  try {
    await _navigator.share(_Data(text: text)).toDart;
    return true;
  } catch (e) {
    return '$e'.contains('AbortError'); // closed by the user
  }
}
