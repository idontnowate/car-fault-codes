/// Finds the make from the first three characters of the chassis number (WMI).
library;

const _wmi = {
  'toyota': 'JT 2T 4T 5T MR0 MHF SB1 VNK NMT 6T1 AHT LFM LVG RKL',
  'lexus': 'JTH JTJ 2T2 58A',
  'hyundai': 'KMH KMF KMJ KM8 5NP 5NM MAL NLH TMA LBE',
  'genesis': 'KMT KMU',
  'kia': 'KNA KNC KND KNE 5XX 5XY U5Y LJD 3KP',
  'nissan': 'JN1 JN3 JN6 JN8 1N4 1N6 3N1 3N8 5N1 SJN MDH VSK MNT LGB',
  'infiniti': 'JNK JNR JNX 5N3 3PC',
  'mitsubishi': 'JA3 JA4 JMA JMB JMY 4A3 4A4 MMB MMC MMT ML3 XMC',
  'honda': 'JHM JHL JHG 1HG 2HG 2HK 3HG 5FN 5J6 19X SHH SHS MRH LHG LVH',
  'acura': 'JH4 19U 2HN 5J8',
  'mazda': 'JM1 JM3 JM7 JMZ 4F2 4F4 1YV 3MZ MM7 MM8',
  'subaru': 'JF1 JF2 4S3 4S4',
  'suzuki': 'JS2 JS3 JS4 JSA TSM MA3 2S3',
  'isuzu': 'JAA JAL JAC MPA 4S2',
  'daihatsu': 'JDA',
  'ssangyong': 'KPT KPA KPB',
  'chevrolet': '1G1 1GC 1GN 1GA 1GB 2G1 2GC 2GN 3G1 3GC 3GN KL1 KL7 KL8 6G1 8AG 9BG',
  'gmc': '1GK 1GT 1GD 2GK 2GT 3GK 3GT',
  'cadillac': '1G6 1GY 2G6 3GY',
  'buick': '1G4 2G4 3G5 KL4 LRB 5GA',
  'pontiac': '1G2 2G2 6G2 5Y2 KL2',
  'hummer': '5GR 5GT 5GN',
  'ford': '1FA 1FB 1FC 1FD 1FM 1FT 1ZV 2FA 2FM 2FT 3FA 3FE 3FM 3FT WF0 NM0 MAJ 6FP LVS',
  'lincoln': '1LN 2LM 3LN 5LM 5L1',
  'mercury': '1ME 2ME 3ME 4M2',
  'chrysler': '1A4 2A4 2A8',
  'dodge': '1B3 1D3 1D4 1D7 1D8 2B3 2D4 2D8 3D3 3D4 3D7 2D3 1B7',
  'jeep': '1J4 1J8 ZAC',
  'ram': '3C6 3C7',
  'mercedes': 'WDB WDC WDD WDF W1K W1N W1V 4JG 55S WMX',
  'bmw': 'WBA WBS WBX WBY 4US 5UX 5YM 3MW LBV',
  'mini': 'WMW',
  'volkswagen': 'WVW WVG WV1 WV2 1VW 3VW 9BW LSV LFV XW8 AAV',
  'audi': 'WAU WA1 WUA TRU',
  'skoda': 'TMB',
  'seat': 'VSS',
  'porsche': 'WP0 WP1',
  'jaguar': 'SAJ',
  'landrover': 'SAL',
  'volvo': 'YV1 YV4 LYV 7JR',
  'peugeot': 'VF3 VR3 8AD',
  'citroen': 'VF7 VR7',
  'renault': 'VF1 VF2 KNM X7L MEE',
  'opel': 'W0L W0V',
  'fiat': 'ZFA NM4 9BD',
  'tesla': '5YJ 7SA LRW XP7',
  'lada': 'XTA',
  'chery': 'LVV LVT',
  'geely': 'L6T LB3',
  'mg': 'LSJ SDP',
  'haval': 'LGW',
  'changan': 'LS5 LS4',
  'jac': 'LJ1',
  'byd': 'LGX LC0',
  'gac': 'LMG',
  'baic': 'LNB',
  'faw': 'LFP',
  'saipa': 'NAS',
  'ikco': 'NAA',
};

final _byPrefix = {
  for (final e in _wmi.entries)
    for (final prefix in e.value.split(' ')) prefix: e.key,
};

/// Make id for a chassis number, or null when the prefix is not known.
String? makeFromVin(String vin) {
  final v = vin.trim().toUpperCase();
  if (v.length < 5) return null;
  // one factory code for several makes: the fifth character is the make
  if (RegExp('^[123]C[3467]').hasMatch(v)) {
    return const {'C': 'chrysler', 'D': 'dodge', 'J': 'jeep', 'R': 'ram', 'F': 'fiat'}[v[4]];
  }
  return _byPrefix[v.substring(0, 3)] ?? _byPrefix[v.substring(0, 2)];
}
