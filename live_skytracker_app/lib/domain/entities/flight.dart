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
  final int? source;

  // Professional Metadata (added in Phase 6)
  final String? airline;
  final String? aircraftType;
  final String? registration;
  final String? status;
  final double? riskScore;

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
    this.airline,
    this.aircraftType,
    this.registration,
    this.status,
    this.riskScore,
  });

  String get sourceText {
    switch (source) {
      case 0: return 'ADS-B';
      case 1: return 'ASTERIX';
      case 2: return 'FLARM';
      case 3: return 'MLAT';
      default: return 'Unknown';
    }
  }

  Flight copyWith({
    String? status,
    double? riskScore,
    String? airline,
    String? aircraftType,
  }) {
    return Flight(
      icao24: icao24,
      callsign: callsign,
      originCountry: originCountry,
      latitude: latitude,
      longitude: longitude,
      velocity: velocity,
      altitude: altitude,
      geoAltitude: geoAltitude,
      heading: heading,
      verticalRate: verticalRate,
      squawk: squawk,
      source: source,
      airline: airline ?? this.airline,
      aircraftType: aircraftType ?? this.aircraftType,
      registration: registration,
      status: status ?? this.status,
      riskScore: riskScore ?? this.riskScore,
    );
  }
}
