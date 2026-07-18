import 'dart:math';
import '../domain/entities/flight.dart';

class EtaService {
  /// Calculates Estimated Time of Arrival (ETA) in minutes
  /// Based on distance to destination and current groundspeed.
  /// Note: Destination coordinates would ideally come from flight metadata.
  /// For now, this is a rule-based engine.
  double calculateEta(Flight flight, double destLat, double destLon) {
    if (flight.latitude == null || flight.longitude == null || flight.velocity == null || flight.velocity! <= 0) {
      return -1; // Unknown
    }

    final double distanceKm = _calculateDistance(
      flight.latitude!,
      flight.longitude!,
      destLat,
      destLon,
    );

    // velocity is in m/s, convert to km/h
    final double speedKmh = flight.velocity! * 3.6;
    
    if (speedKmh < 50) return -1; // Likely taxiing or landed

    final double timeHours = distanceKm / speedKmh;
    return timeHours * 60; // Return minutes
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const p = 0.017453292519943295; // Math.PI / 180
    final a = 0.5 - cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a)); // 2 * R; R = 6371 km
  }
}
