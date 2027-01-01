import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/common.dart';

/// A 3D view that fills the page, with a pane of glass over its lower edge, or beside it on a wide screen.
class Showroom extends StatefulWidget {
  const Showroom({super.key, required this.view, required this.panel, this.most = .56});

  /// The view, given what of it lies behind the pane. Null while it is being made.
  final Widget Function(EdgeInsets cover)? view;
  final Widget panel;

  /// how much of the height the pane may take on a phone
  final double most;

  @override
  State<Showroom> createState() => _ShowroomState();
}

class _ShowroomState extends State<Showroom> {
  double _low = 200;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth > 760, end = MediaQuery.paddingOf(context).bottom + 10, most = wide ? box.maxHeight - 20 - end : box.maxHeight * widget.most;
          return Stack(
            fit: StackFit.expand,
            children: [
              if (widget.view case final view?)
                view(wide ? const EdgeInsets.only(right: 408) : EdgeInsets.only(bottom: _low + end))
              else
                Padding(padding: EdgeInsets.only(bottom: wide ? 0 : _low), child: const Center(child: SizedBox.square(dimension: 30, child: CircularProgressIndicator(strokeWidth: 2.6)))),
              Positioned(
                left: wide ? null : 10,
                right: wide ? 16 : 10,
                width: wide ? 380 : null,
                top: wide ? 10 : null,
                bottom: wide ? null : end,
                child: _Measured(
                  onHeight: (h) => h == _low || wide ? null : setState(() => _low = h),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: math.max(150, most)),
                    child: Glass(
                      look: context.palette.bar,
                      radius: 26,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(26),
                        child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(0, 14, 0, 8), child: widget.panel),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
}

/// Reports the height of its child.
class _Measured extends SingleChildRenderObjectWidget {
  const _Measured({required this.onHeight, required super.child});
  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMeasured(onHeight);

  @override
  void updateRenderObject(BuildContext context, _RenderMeasured renderObject) => renderObject.onHeight = onHeight;
}

class _RenderMeasured extends RenderProxyBox {
  _RenderMeasured(this.onHeight);
  ValueChanged<double> onHeight;
  double? _told;

  @override
  void performLayout() {
    super.performLayout();
    if (size.height == _told) return;
    final height = _told = size.height;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached) onHeight(height);
    });
  }
}
