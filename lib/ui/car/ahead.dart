import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../car/build.dart';
import '../../car/fails.dart';
import 'garage.dart';
import 'view.dart';

/// Gets the usual car ready while the user is still looking at the first screen, so that nobody waits for it later.
/// In a browser the car is also drawn for a moment, a few points large and behind everything: the graphics card of a computer
/// has to prepare itself for every new kind of drawing, and that would hold up the first page with a car on it.
class CarAhead extends StatefulWidget {
  const CarAhead({super.key});

  @override
  State<CarAhead> createState() => _CarAheadState();
}

class _CarAheadState extends State<CarAhead> {
  Timer? _timer;
  Car? _car;

  @override
  void initState() {
    super.initState();
    if (!Garage.atOnce) _timer = Timer(const Duration(milliseconds: 1500), _start);
  }

  Future<void> _start() async {
    final car = await Garage.get(Layout.inline);
    if (!kIsWeb || !mounted) return;
    setState(() => _car = car);
    _timer = Timer(const Duration(milliseconds: 900), () => setState(() => _car = null));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final car = _car;
    if (car == null) return const SizedBox.shrink();
    final piece = car.focus.find(const ['cylinder_1']);
    return Align(
      alignment: Alignment.topLeft,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final view in [
              CarView(car: car, spot: Spot(piece, fail: Fail.misfire, label: '1'), fly: false),
              CarView(car: car, pins: [Pin(piece.first, 1, const Color(0xFFFF5A3C))], fly: false),
            ])
              SizedBox.square(dimension: 4, child: view),
          ],
        ),
      ),
    );
  }
}
