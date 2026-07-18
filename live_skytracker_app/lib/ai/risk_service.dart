import '../domain/entities/flight.dart';

class RiskService {
  /// Calculates a safety/risk score from 0 (Safe) to 100 (High Risk)
  double calculateRiskScore(Flight flight) {
    double score = 0;

    // 1. Check for Emergency Squawk
    if (flight.squawk == '7700') score += 80; // General Emergency
    if (flight.squawk == '7600') score += 60; // Radio Failure
    if (flight.squawk == '7500') score += 100; // Hijack

    // 2. High Vertical Rate (Sudden Descent/Climb)
    if (flight.verticalRate != null) {
      final double absVertRate = flight.verticalRate!.abs();
      if (absVertRate > 25) score += 20; // Over 5000 fpm
      if (absVertRate > 40) score += 40; // Over 8000 fpm
    }

    // 3. Low Altitude at High Speed
    if (flight.altitude != null && flight.altitude! < 1000 && flight.velocity != null && flight.velocity! > 100) {
      score += 30;
    }

    return score.clamp(0, 100);
  }
}
