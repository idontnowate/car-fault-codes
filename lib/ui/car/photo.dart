import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../car/look.dart';
import '../../car/model.dart';
import '../../car/scene.dart';
import 'garage.dart';

/// A still picture of an opened part, and where in it each of the pieces is that somebody asked for.
class Photo {
  const Photo(this.image, this.places);
  final ui.Image image;
  final List<Offset> places;
}

/// Draws [part] once, cut open, with [ratio] points for each one of [size]. The first piece of [hot] glows in it.
/// For pages that are scrolled: a picture costs nothing there, a second 3D view would.
Future<Photo> photograph(Opened part, Size size, {required double ratio, required bool dark, List<int> hot = const []}) async {
  final focus = part.focus, pieces = part.model.pieces, first = hot.take(1).toList();
  bool has(int i) => pieces[i].only != Extra.lid;
  var pose = focus.fit(const Pose(), size);
  var front = const <int>{};
  if (hot.isNotEmpty) {
    final best = focus.pose(first, size, has: has);
    pose = focus.fit(pose.copy(yaw: best.yaw, pitch: best.pitch), size);
    front = focus.before(first, Eye(pose, size).near, has: has);
  }
  double show(int i) => !has(i) ? Show.none : (first.contains(i) ? Show.hot : (front.contains(i) ? Show.ghost : Show.solid));
  final eye = Eye(pose, size), recorder = ui.PictureRecorder();
  part.scene
    ..prepare(eye, CarLook(dark), show, least: .4, mood: hot.isEmpty ? Mood.car : Mood.fault)
    ..paint(Canvas(recorder)..scale(ratio));
  final drawing = recorder.endRecording();
  final image = await drawing.toImage((size.width * ratio).ceil(), (size.height * ratio).ceil());
  drawing.dispose();
  Offset seen(int i) {
    final (x, y, _) = eye.see(pieces[i].markAt(Motion.rest));
    return Offset(x, y);
  }

  return Photo(image, [for (final i in hot) seen(i)]);
}
