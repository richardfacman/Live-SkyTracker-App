import '../domain/entities/flight.dart';

class FuelService {
  /// Estimates fuel consumption and CO2 emissions
  /// Rule-based based on altitude and speed for a generic narrow-body aircraft.
  Map<String, double> estimateImpact(Flight flight) {
    if (flight.velocity == null || flight.altitude == null) {
      return {'fuel_rate': 0, 'co2_rate': 0};
    }

    // Rough approximation for a B737/A320
    // Base rate ~2500 kg/hr in cruise
    double fuelRateKgHr = 2500;
    
    // Altitude factor: Higher is usually more efficient
    if (flight.altitude! < 10000) fuelRateKgHr *= 1.5;
    if (flight.altitude! < 5000) fuelRateKgHr *= 2.0;
    
    // Speed factor
    final double speedKmh = flight.velocity! * 3.6;
    if (speedKmh > 900) fuelRateKgHr *= 1.2;

    // CO2 is roughly 3.16x fuel mass
    final double co2RateKgHr = fuelRateKgHr * 3.16;

    return {
      'fuel_rate': fuelRateKgHr,
      'co2_rate': co2RateKgHr,
    };
  }
}
