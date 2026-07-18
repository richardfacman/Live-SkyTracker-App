import '../../domain/entities/flight.dart';

class FlightModel extends Flight {
  FlightModel({
    required super.icao24,
    required super.callsign,
    required super.originCountry,
    super.latitude,
    super.longitude,
    super.velocity,
    super.altitude,
    super.geoAltitude,
    super.heading,
    super.verticalRate,
    super.squawk,
    super.source,
  });

  factory FlightModel.fromRawList(List<dynamic> list) {
    return FlightModel(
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
