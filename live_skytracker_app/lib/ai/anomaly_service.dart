import '../domain/entities/flight.dart';

class AnomalyService {
  /// Detects abnormal flight behavior
  bool isAnomalyDetected(Flight flight) {
    // 1. Squawk emergency codes
    if (['7700', '7600', '7500'].contains(flight.squawk)) return true;

    // 2. Unrealistic vertical rates for civil aviation
    if (flight.verticalRate != null && flight.verticalRate!.abs() > 50) return true; // > 10,000 fpm

    // 3. Unrealistic speeds
    final double speedKmh = (flight.velocity ?? 0) * 3.6;
    if (speedKmh > 1200) return true; // Supersonic anomaly for civil planes

    return false;
  }
}
