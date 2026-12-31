import 'dart:js_interop';

@JS('kashifReady')
external JSFunction? get _ready;

/// Tells the page (web/index.html) that the first screen is drawn, so it can take its opening animation away.
void pageReady() => _ready?.callAsFunction();
