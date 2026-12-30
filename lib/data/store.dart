import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One finished reading of a car.
class ScanRecord {
  const ScanRecord({required this.time, required this.makeId, required this.vin, required this.stored, required this.pending, required this.permanent});
  final DateTime time;
  final String? makeId;
  final String? vin;
  final List<String> stored;
  final List<String> pending;
  final List<String> permanent;

  int get total => {...stored, ...pending, ...permanent}.length;

  Map<String, dynamic> toJson() => {
        't': time.toIso8601String(),
        'm': makeId,
        'v': vin,
        's': stored,
        'p': pending,
        'a': permanent,
      };

  static ScanRecord? fromJson(Object? json) {
    try {
      final j = json as Map<String, dynamic>;
      List<String> list(String k) => ((j[k] ?? const []) as List).cast<String>();
      return ScanRecord(time: DateTime.parse(j['t']), makeId: j['m'], vin: j['v'], stored: list('s'), pending: list('p'), permanent: list('a'));
    } catch (_) {
      return null; // a damaged record is dropped instead of stopping the app
    }
  }
}

/// What the user chose and saved. It stays on the phone.
class UserStore extends ChangeNotifier {
  UserStore(this._prefs)
      : _makeId = _prefs?.getString('make'),
        _look = _prefs?.getString('look'),
        favourites = [...?_prefs?.getStringList('favourites')],
        history = [...?_prefs?.getStringList('history')],
        scans = [
          for (final s in _prefs?.getStringList('scans') ?? const <String>[]) ?ScanRecord.fromJson(_decode(s)),
        ];

  /// null when the storage cannot be used: the app then works, but keeps nothing after it is closed
  final SharedPreferences? _prefs;

  static Future<UserStore> open() async {
    try {
      return UserStore(await SharedPreferences.getInstance());
    } catch (_) {
      return UserStore(null);
    }
  }

  static Object? _decode(String s) {
    try {
      return jsonDecode(s);
    } on FormatException {
      return null;
    }
  }

  String? _makeId;
  String? get makeId => _makeId;

  /// ids of saved codes ("generic:P0301"), newest first
  final List<String> favourites;

  /// ids of codes opened lately, newest first
  final List<String> history;
  final List<ScanRecord> scans;

  void setMake(String? id) {
    if (id == _makeId) return;
    _makeId = id;
    id == null ? _prefs?.remove('make') : _prefs?.setString('make', id);
    notifyListeners();
  }

  static const looks = ['dark', 'light', 'system'];
  String? _look;

  /// dark unless the user chose light, or to follow the phone
  String get look => looks.contains(_look) ? _look! : looks.first;

  void setLook(String look) {
    if (look == this.look) return;
    _look = look;
    _prefs?.setString('look', look);
    notifyListeners();
  }

  /// address of the Wi-Fi adapter used last
  (String, int) get wifiAddress => (_prefs?.getString('wifiHost') ?? '192.168.0.10', _prefs?.getInt('wifiPort') ?? 35000);

  void saveWifiAddress(String host, int port) {
    _prefs
      ?..setString('wifiHost', host)
      ..setInt('wifiPort', port);
  }

  bool isFavourite(String id) => favourites.contains(id);

  void toggleFavourite(String id) {
    favourites.remove(id) ? null : favourites.insert(0, id);
    _prefs?.setStringList('favourites', favourites);
    notifyListeners();
  }

  void opened(String id) {
    if (history.firstOrNull == id) return;
    history
      ..remove(id)
      ..insert(0, id);
    if (history.length > 40) history.removeRange(40, history.length);
    _prefs?.setStringList('history', history);
    notifyListeners();
  }

  void clearHistory() {
    history.clear();
    _prefs?.remove('history');
    notifyListeners();
  }

  void addScan(ScanRecord record) {
    scans.insert(0, record);
    if (scans.length > 20) scans.removeRange(20, scans.length);
    _saveScans();
  }

  void removeScan(ScanRecord record) {
    scans.remove(record);
    _saveScans();
  }

  void _saveScans() {
    _prefs?.setStringList('scans', [for (final s in scans) jsonEncode(s.toJson())]);
    notifyListeners();
  }
}
