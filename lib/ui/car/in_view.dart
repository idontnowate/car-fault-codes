import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// For a thing in a list that moves by itself: knows if enough of it can be seen to be watched.
/// Whatever moves where nobody looks only costs battery.
mixin InView<T extends StatefulWidget> on State<T> {
  ScrollPosition? _list;

  /// always true outside of a list
  bool get inView => _inView;
  bool _inView = true;

  /// It has come into view, or it has left.
  void viewChanged();

  /// To be called in didChangeDependencies. Without [on] it counts as seen.
  void watchView({bool on = true}) {
    final list = on ? Scrollable.maybeOf(context)?.position : null;
    if (list != _list) {
      _list?.removeListener(_moved);
      _list = list?..addListener(_moved);
    }
    _inView = list == null;
    if (list != null) _moved();
  }

  /// The list tells it before it has moved its things, so the look has to wait for the next picture.
  void _moved() {
    if (_asked) return;
    _asked = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _asked = false;
      _look();
    });
  }

  bool _asked = false;

  void _look() {
    if (!mounted || _list == null) return;
    final box = context.findRenderObject(), area = Scrollable.maybeOf(context)?.context.findRenderObject();
    if (box is! RenderBox || area is! RenderBox || !box.hasSize || !area.hasSize) return;
    final top = box.localToGlobal(Offset.zero, ancestor: area).dy, inside = math.min(top + box.size.height, area.size.height) - math.max(top, 0);
    final now = inside > box.size.height * .45;
    if (now == _inView) return;
    _inView = now;
    viewChanged();
  }

  @override
  void dispose() {
    _list?.removeListener(_moved);
    super.dispose();
  }
}
