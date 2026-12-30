/// Turns the text an ELM327 prints into diagnostic messages and fault codes.
///
/// The adapter is used with headers on (ATH1), so every line starts with the address of the
/// computer that sent it. That keeps the answers of the engine and the gearbox apart.
library;

import 'dart:typed_data';

/// One complete answer of one computer. [data] starts with the service byte, e.g. 43 for service 03.
class ObdMessage {
  const ObdMessage(this.ecu, this.data);
  final String ecu;
  final Uint8List data;

  @override
  String toString() => '$ecu:${[for (final b in data) b.toRadixString(16).padLeft(2, '0')].join(' ')}';
}

/// Everything read from one command.
class ObdReply {
  const ObdReply(this.messages, {this.incomplete = false, this.error});
  final List<ObdMessage> messages;

  /// a long answer lost some of its frames on the way
  final bool incomplete;

  /// text such as "UNABLE TO CONNECT", or null
  final String? error;

  bool get noData => error == 'NO DATA';
}

const _errors = [
  'UNABLE TO CONNECT',
  'NO DATA',
  'BUS INIT: ERROR',
  'BUS INIT: ...ERROR',
  'BUS INIT:ERROR',
  'CAN ERROR',
  'BUS ERROR',
  'BUS BUSY',
  'FB ERROR',
  'DATA ERROR',
  'RX ERROR',
  'BUFFER FULL',
  'STOPPED',
  'LV RESET',
  'LP ALERT',
  'ACT ALERT',
  'ERR',
  '?',
];

final _hex = RegExp(r'^[0-9A-F]+$');

/// True for the four CAN protocols of the ELM327 (6 to 9), which nearly all cars since 2008 use.
bool isCan(String? protocol) => protocol != null && '6789'.contains(protocol);

/// [protocol] is the last digit of the ATDPN answer, or null when the adapter did not say.
ObdReply parseReply(String text, String? protocol) {
  String? error;
  final frames = <(String, Uint8List)>[];
  final can = <bool>{};
  for (final raw in text.split(RegExp(r'[\r\n>]+'))) {
    final upper = raw.trim().toUpperCase();
    if (upper.isEmpty) continue;
    final line = upper.replaceAll(RegExp(r'\s+'), '');
    if (!_hex.hasMatch(line)) {
      for (final e in _errors) {
        if (upper.contains(e)) {
          error ??= e;
          break;
        }
      }
      continue; // "SEARCHING...", "BUS INIT: OK" and damaged lines
    }
    final canLine = protocol != null ? isCan(protocol) : _looksLikeCan(line);
    final frame = canLine ? _canFrame(line) : _legacyFrame(line);
    if (frame == null) continue;
    can.add(canLine);
    frames.add(frame);
  }
  if (frames.isEmpty) return ObdReply(const [], error: error);
  if (can.contains(false)) {
    return ObdReply([for (final f in frames) ObdMessage(f.$1, f.$2)], error: error == 'NO DATA' ? null : error);
  }
  return _assemble(frames, error);
}

/// 11-bit lines have an odd number of digits (three for the address), 29-bit lines start with the priority byte 18.
bool _looksLikeCan(String line) => line.length.isOdd && line.startsWith('7') || line.startsWith('18DAF1');

Uint8List _bytes(String hex) => Uint8List.fromList([for (var i = 0; i + 1 < hex.length; i += 2) int.parse(hex.substring(i, i + 2), radix: 16)]);

(String, Uint8List)? _canFrame(String line) {
  final head = line.length.isOdd ? 3 : 8;
  if (line.length < head + 2) return null;
  return (line.substring(0, head), _bytes(line.substring(head)));
}

/// J1850, ISO 9141 and KWP: three header bytes, the data, one checksum byte.
(String, Uint8List)? _legacyFrame(String line) {
  if (line.length < 10 || line.length.isOdd) return null;
  final all = _bytes(line);
  return (line.substring(4, 6), Uint8List.sublistView(all, 3, all.length - 1));
}

/// Joins the frames of long answers (ISO 15765-2).
ObdReply _assemble(List<(String, Uint8List)> frames, String? error) {
  final done = <ObdMessage>[];
  final open = <String, (int, BytesBuilder, int)>{};
  var incomplete = false;
  for (final (ecu, f) in frames) {
    switch (f[0] >> 4) {
      case 0: // the whole answer in one frame
        final length = f[0] & 15;
        if (length == 0 || length > f.length - 1) {
          incomplete = true;
          break;
        }
        done.add(ObdMessage(ecu, Uint8List.sublistView(f, 1, 1 + length)));
      case 1: // first of several
        if (f.length < 3) {
          incomplete = true;
          break;
        }
        if (open.containsKey(ecu)) incomplete = true;
        open[ecu] = ((f[0] & 15) << 8 | f[1], BytesBuilder()..add(Uint8List.sublistView(f, 2)), 1);
      case 2: // the rest, numbered 1..15, 0, 1...
        final started = open[ecu];
        if (started == null || started.$3 != f[0] & 15) {
          incomplete = true;
          open.remove(ecu);
          break;
        }
        final (length, buffer, next) = started;
        buffer.add(Uint8List.sublistView(f, 1));
        if (buffer.length >= length) {
          done.add(ObdMessage(ecu, Uint8List.sublistView(buffer.takeBytes(), 0, length)));
          open.remove(ecu);
        } else {
          open[ecu] = (length, buffer, (next + 1) & 15);
        }
    }
  }
  return ObdReply(done, incomplete: incomplete || open.isNotEmpty, error: error == 'NO DATA' ? null : error);
}

/// "P0301" from its two bytes, or null for the filler 0000.
String? decodeDtc(int high, int low) {
  if (high == 0 && low == 0) return null;
  String hex(int v, int digits) => v.toRadixString(16).toUpperCase().padLeft(digits, '0');
  return '${'PCBU'[high >> 6]}${high >> 4 & 3}${hex(high & 15, 1)}${hex(low, 2)}';
}

/// Codes in the answers to service 03, 07 or 0A, in the order reported.
List<String> readDtcs(ObdReply reply, int service, String? protocol) {
  final codes = <String>[];
  for (final m in reply.messages) {
    if (m.data.isEmpty || m.data[0] != service + 0x40) continue;
    // on CAN the byte after the service is the number of codes
    final can = protocol != null ? isCan(protocol) : m.data.length.isEven;
    var i = can ? 2 : 1;
    final end = can && m.data.length > 1 ? (2 + m.data[1] * 2).clamp(0, m.data.length) : m.data.length;
    for (; i + 1 < end; i += 2) {
      final code = decodeDtc(m.data[i], m.data[i + 1]);
      if (code != null) codes.add(code);
    }
  }
  return codes;
}

/// Lamp state and number of stored codes over all computers (service 01, item 01).
({bool lamp, int count})? readMonitor(ObdReply reply) {
  var lamp = false, count = 0, found = false;
  for (final m in reply.messages) {
    if (m.data.length < 3 || m.data[0] != 0x41 || m.data[1] != 1) continue;
    found = true;
    lamp |= m.data[2] & 0x80 != 0;
    count += m.data[2] & 0x7F;
  }
  return found ? (lamp: lamp, count: count) : null;
}

/// Chassis number (service 09, item 02), or null when the car does not give a usable one.
String? readVin(ObdReply reply) {
  final byEcu = <String, List<ObdMessage>>{};
  for (final m in reply.messages) {
    if (m.data.length > 3 && m.data[0] == 0x49 && m.data[1] == 2) (byEcu[m.ecu] ??= []).add(m);
  }
  for (final parts in byEcu.values) {
    // older protocols send five numbered pieces of four letters
    parts.sort((a, b) => a.data[2] - b.data[2]);
    final text = String.fromCharCodes([for (final p in parts) ...p.data.skip(3).where((c) => c > 32 && c < 127)]);
    final vin = RegExp(r'[A-HJ-NPR-Z0-9]{17}$').firstMatch(text.toUpperCase());
    if (vin != null) return vin[0];
  }
  return null;
}

String protocolName(String? protocol) => switch (protocol) {
      '1' => 'SAE J1850 PWM',
      '2' => 'SAE J1850 VPW',
      '3' => 'ISO 9141-2',
      '4' || '5' => 'ISO 14230-4 (KWP)',
      '6' => 'CAN 11/500',
      '7' => 'CAN 29/500',
      '8' => 'CAN 11/250',
      '9' => 'CAN 29/250',
      _ => '',
    };
