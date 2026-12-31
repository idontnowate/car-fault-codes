import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/database.dart';
import 'data/store.dart';
import 'ui/intro.dart';
import 'ui/mark.dart';
import 'ui/page_ready.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge); // the backdrop reaches behind the phone's bars
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const ['IBM Plex'], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  runApp(const Start());
}

/// Reads the database behind the opening animation, then shows the app.
class Start extends StatefulWidget {
  const Start({super.key, this.load = _read});
  final Future<(CodeDatabase, UserStore)> Function() load;

  static Future<(CodeDatabase, UserStore)> _read() => (CodeDatabase.load(), UserStore.open()).wait;

  @override
  State<Start> createState() => _StartState();
}

class _StartState extends State<Start> {
  (CodeDatabase, UserStore)? _loaded;
  bool _failed = false;

  /// building the app takes a moment, so it waits for the part of the animation where nothing moves
  bool _show = false;

  /// in a browser the page plays the animation itself while it downloads (web/index.html)
  bool _done = kIsWeb;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_failed) setState(() => _failed = false);
    try {
      final loaded = await widget.load();
      if (!mounted) return;
      setState(() => _loaded = loaded);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => pageReady());
  }

  @override
  Widget build(BuildContext context) {
    final app = _loaded;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (app != null && (_show || _done)) KashifApp(db: app.$1, store: app.$2),
          if (_failed)
            _Failed(onAgain: _load)
          else if (app == null && _done)
            const ColoredBox(color: Mark.night)
          else if (!_done)
            AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.transparent, systemNavigationBarContrastEnforced: false),
              child: Intro(
                ready: app != null,
                onQuiet: () => setState(() => _show = true),
                onDone: () => setState(() => _done = true),
              ),
            ),
        ],
      ),
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.onAgain});
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: Mark.night,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const MarkPicture(size: 140),
            const Text('ما انفتحت قاعدة الكودات', style: TextStyle(fontFamily: 'PlexArabic', fontSize: 18, color: Color(0xFFF5F5F7))),
            const SizedBox(height: 18),
            Semantics(
              button: true,
              child: GestureDetector(
                onTap: onAgain,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
                  decoration: BoxDecoration(color: const Color(0xFFF5F5F7), borderRadius: BorderRadius.circular(99)),
                  child: const Text('حاول مرة ثانية', style: TextStyle(fontFamily: 'PlexArabic', fontSize: 15, fontWeight: FontWeight.w600, color: Mark.night)),
                ),
              ),
            ),
          ],
        ),
      );
}
