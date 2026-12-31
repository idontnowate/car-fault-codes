import 'package:material_ui/material_ui.dart';

import 'data/database.dart';
import 'data/store.dart';
import 'ui/home_page.dart';
import 'ui/lamps_page.dart';
import 'ui/makes_page.dart';
import 'ui/saved_page.dart';
import 'ui/scan_page.dart';
import 'ui/scope.dart';
import 'ui/theme.dart';
import 'ui/widgets/page.dart';
import 'ui/widgets/tab_bar.dart';

class KashifApp extends StatelessWidget {
  const KashifApp({super.key, required this.db, required this.store, this.home});
  final CodeDatabase db;
  final UserStore store;

  /// replaces the start screen, for tests
  final Widget? home;

  @override
  Widget build(BuildContext context) => AppScope(
        db: db,
        store: store,
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) => MaterialApp(
            title: 'كاشف الأعطال',
            debugShowCheckedModeBanner: false,
            theme: lightTheme,
            darkTheme: darkTheme,
            themeMode: ThemeMode.values.byName(store.look),
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: home ?? const Shell(),
          ),
        ),
      );
}

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with SingleTickerProviderStateMixin {
  late final _change = AnimationController(vsync: this, duration: const Duration(milliseconds: 300), value: 1);
  late final _move = _change.drive(CurveTween(curve: soft));
  int _tab = 0;

  static const _tabs = [
    (Icons.dialpad_rounded, Icons.dialpad_rounded, 'الكود'),
    (Icons.lightbulb_outline_rounded, Icons.lightbulb_rounded, 'اللمبات'),
    (Icons.sensors_rounded, Icons.sensors_rounded, 'قراءة السيارة'),
    (Icons.directions_car_outlined, Icons.directions_car_filled, 'الماركات'),
    (Icons.bookmark_border_rounded, Icons.bookmark_rounded, 'المحفوظ'),
  ];

  @override
  void dispose() {
    _change.dispose();
    super.dispose();
  }

  void _go(int tab) {
    if (tab == _tab) return;
    setState(() => _tab = tab);
    MediaQuery.disableAnimationsOf(context) ? _change.value = 1 : _change.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: _tab == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _go(0);
        },
        child: Backdrop(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            extendBody: true,
            body: FadeTransition(
              opacity: _move,
              child: SlideTransition(
                position: _move.drive(Tween(begin: const Offset(0, .012), end: Offset.zero)),
                child: IndexedStack(
                  index: _tab,
                  children: [
                    for (final (i, page) in const [HomePage(), LampsPage(), ScanPage(), MakesPage(), SavedPage()].indexed)
                      TickerMode(enabled: i == _tab, child: HeroMode(enabled: i == _tab, child: ExcludeFocus(excluding: i != _tab, child: page))),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: GlassTabBar(tabs: _tabs, selected: _tab, onSelected: _go),
          ),
        ),
      );
}
