class Flight {
  final String icao24;
  final String callsign;
  final String originCountry;
  final double? latitude;
  final double? longitude;
  final double? velocity; // groundspeed m/s
  final double? altitude; // baro altitude meters
  final double? geoAltitude; // WGS84 altitude meters
  final double? heading; // true track degrees
  final double? verticalRate; // m/s
  final String? squawk;
  final int? source; // 0=ADS-B, 3=MLAT etc.

  Flight({
    required this.icao24,
    required this.callsign,
    required this.originCountry,
    this.latitude,
    this.longitude,
    this.velocity,
    this.altitude,
    this.geoAltitude,
    this.heading,
    this.verticalRate,
    this.squawk,
    this.source,
  });

  factory Flight.fromRawList(List<dynamic> list) {
    return Flight(
      icao24: list[0] as String,
      callsign: (list[1] as String?)?.trim() ?? '',
      originCountry: list[2] as String,
      longitude: (list[5] as num?)?.toDouble(),
      latitude: (list[6] as num?)?.toDouble(),
      altitude: (list[7] as num?)?.toDouble(),
      velocity: (list[9] as num?)?.toDouble(),
      heading: (list[10] as num?)?.toDouble(),
      verticalRate: (list[11] as num?)?.toDouble(),
      geoAltitude: (list[13] as num?)?.toDouble(),
      squawk: list[14] as String?,
      source: list[16] as int?,
    );
  }

  String get sourceText {
    switch (source) {
      case 0: return 'ADS-B';
      case 1: return 'ASTERIX';
      case 2: return 'FLARM';
      case 3: return 'MLAT';
      default: return 'Unknown';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'icao24': icao24,
      'callsign': callsign,
      'originCountry': originCountry,
      'latitude': latitude,
      'longitude': longitude,
      'velocity': velocity,
      'altitude': altitude,
      'geoAltitude': geoAltitude,
      'heading': heading,
      'verticalRate': verticalRate,
      'squawk': squawk,
      'source': source,
    };
  }
}
