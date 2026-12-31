import 'package:flutter_test/flutter_test.dart';
import 'package:kashif_aatal/obd/elm327.dart';
import 'package:kashif_aatal/obd/live.dart';
import 'package:kashif_aatal/obd/wifi_io.dart';

/// Checks the reading against an ELM327 that this project did not write, for example the
/// Python package ELM327-emulator in network mode, or a real Wi-Fi adapter:
///
///   flutter test test/external_emulator_test.dart --dart-define=ELM=127.0.0.1:35000
///
/// With EXPECT=P0301,P0171 the stored codes are compared as well. CLEAR=yes also clears them.
/// The second test reads the gauges for five seconds; start the engine for it.
const _address = String.fromEnvironment('ELM');
const _expect = String.fromEnvironment('EXPECT');
const _clear = String.fromEnvironment('CLEAR');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('reads an external adapter', () async {
    final parts = _address.split(':');
    final elm = Elm327(await connectWifi(parts[0], int.parse(parts[1])));
    addTearDown(elm.close);
    final r = await elm.read();
    // ignore: avoid_print
    print('${r.adapter}, ${r.protocol}, lamp ${r.lamp}, ${r.voltage} V, VIN ${r.vin}\nstored ${r.stored}\npending ${r.pending}\npermanent ${r.permanent}\nincomplete ${r.incomplete}');
    if (_expect.isNotEmpty) expect(r.stored, _expect.split(','));
    expect(r.incomplete, isFalse);
    if (_clear == 'yes') {
      await elm.clear();
      expect((await elm.read()).stored, isEmpty);
    }
  }, skip: _address.isEmpty ? 'no address given' : false, timeout: const Timeout(Duration(minutes: 2)));

  test('reads its gauges', () async {
    final parts = _address.split(':');
    final elm = Elm327(await connectWifi(parts[0], int.parse(parts[1])));
    addTearDown(elm.close);
    await elm.open();
    final feed = LiveFeed(elm)..start();
    await Future<void>.delayed(const Duration(seconds: 5));
    await feed.stop();
    for (final i in feed.items) {
      // ignore: avoid_print
      print('${i.name}: ${feed.values[i]?.toStringAsFixed(i.digits)} ${i.unit}, ${feed.past(i).length} times');
    }
    expect(feed.problem, isNull);
    expect(feed.items, containsAll([Live.rpm, Live.speed, Live.coolant]));
    expect(feed.past(Live.rpm).length, greaterThan(5));
    // and the codes can be read right after it
    expect((await elm.read()).incomplete, isFalse);
  }, skip: _address.isEmpty ? 'no address given' : false, timeout: const Timeout(Duration(minutes: 2)));
}
