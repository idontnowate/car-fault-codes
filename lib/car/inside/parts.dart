import '../model.dart';
import 'air.dart';
import 'body.dart';
import 'brakes.dart';
import 'climate.dart';
import 'cooling.dart';
import 'electric.dart';
import 'engine.dart';
import 'exhaust.dart';
import 'fuel.dart';
import 'gearbox.dart';
import 'hybrid.dart';
import 'rest.dart';
import 'safety.dart';
import 'work.dart';

/// All parts that can be opened, by the system they belong to.
final insideGroups = <(String, List<Inside>)>[
  ('المحرك والإشعال', [...engineParts, ..._only(restParts, 'belt_drive')]),
  ('الوقود', _all(fuelParts, but: 'brake_press')),
  ('الهواء', [...airParts, ..._only(restParts, 'intercooler')]),
  ('العادم', [...exhaustParts, ..._only(restParts, 'manifold muffler')]),
  ('التبريد والزيت', [..._all(coolingParts, but: 'brake_level trans_pump'), ..._only(restParts, 'oil_filter')]),
  ('الگير', [...gearboxParts, ..._only(coolingParts, 'trans_pump')]),
  ('البريك والمقود والتعليق', [...brakeParts, ..._only(coolingParts, 'brake_level'), ..._only(fuelParts, 'brake_press'), ..._only(restParts, 'wheel cv_joint arm')]),
  ('الأمان', [...safetyParts, ..._only(restParts, 'radar')]),
  ('الكهرباء', electricParts),
  ('المكيّف', [...climateParts, ..._only(restParts, 'condenser')]),
  ('البدي', bodyParts),
  ('الهايبرد والكهربائية', hybridParts),
];

/// Some parts are built next to others that look like them, and belong to another system.
List<Inside> _only(List<Inside> parts, String ids) => [for (final p in parts) if (ids.split(' ').contains(p.id)) p];
List<Inside> _all(List<Inside> parts, {required String but}) => [for (final p in parts) if (!but.split(' ').contains(p.id)) p];

final insides = {for (final (_, parts) in insideGroups) for (final p in parts) p.id: p};

(CarModel, List<Bit>, List<int>) buildPart(String id) {
  final k = Work();
  insides[id]!.build(k);
  return k.done();
}
