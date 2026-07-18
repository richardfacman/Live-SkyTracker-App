import 'dart:math';
import 'package:latlong2/latlong.dart';
import '../domain/entities/flight.dart';

class TrajectoryService {
  /// Predicts the position of the aircraft in N minutes
  LatLng predictFuturePosition(Flight flight, int minutesAhead) {
    if (flight.latitude == null || flight.longitude == null || 
        flight.velocity == null || flight.heading == null) {
      return LatLng(flight.latitude ?? 0, flight.longitude ?? 0);
    }

    final double distanceKm = (flight.velocity! * 3.6) * (minutesAhead / 60);
    final double bearing = flight.heading!;
    
    return _calculateNewCoordinate(
      flight.latitude!,
      flight.longitude!,
      bearing,
      distanceKm,
    );
  }

  LatLng _calculateNewCoordinate(double lat, double lon, double bearing, double distanceKm) {
    const double radius = 6371; // Earth radius in km
    final double distRatio = distanceKm / radius;
    final double bearingRad = bearing * pi / 180;
    final double latRad = lat * pi / 180;
    final double lonRad = lon * pi / 180;

    final double newLatRad = asin(sin(latRad) * cos(distRatio) +
        cos(latRad) * sin(distRatio) * cos(bearingRad));

    final double newLonRad = lonRad + atan2(
        sin(bearingRad) * sin(distRatio) * cos(latRad),
        cos(distRatio) - sin(latRad) * sin(newLatRad));

    return LatLng(newLatRad * 180 / pi, newLonRad * 180 / pi);
  }
}
