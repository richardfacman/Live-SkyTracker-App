import '../domain/entities/flight.dart';
import 'eta_service.dart';
import 'risk_service.dart';
import 'fuel_service.dart';
import 'anomaly_service.dart';
import 'trajectory_service.dart';

import 'weather_service.dart';

class PredictionService {
  final EtaService etaService;
  final RiskService riskService;
  final FuelService fuelService;
  final AnomalyService anomalyService;
  final TrajectoryService trajectoryService;
  final WeatherService weatherService;

  PredictionService({
    required this.etaService,
    required this.riskService,
    required this.fuelService,
    required this.anomalyService,
    required this.trajectoryService,
    required this.weatherService,
  });

  /// Comprehensive flight analysis
  Future<Map<String, dynamic>> analyzeFlight(Flight flight) async {
    final risk = riskService.calculateRiskScore(flight);
    final impact = fuelService.estimateImpact(flight);
    final isAnomaly = anomalyService.isAnomalyDetected(flight);
    
    Map<String, dynamic> weather = {};
    if (flight.latitude != null && flight.longitude != null) {
      weather = await weatherService.getFlightWeather(flight.latitude!, flight.longitude!);
    }
    
    return {
      'risk_score': risk,
      'fuel_kg_hr': impact['fuel_rate'],
      'co2_kg_hr': impact['co2_rate'],
      'is_anomaly': isAnomaly,
      'status': _determineStatus(flight),
      'weather': weather,
    };
  }

  String _determineStatus(Flight flight) {
    if (flight.squawk == '7700') return 'EMERGENCY';
    if (flight.velocity != null && flight.velocity! < 10) return 'TAXIING';
    
    if (flight.verticalRate != null) {
      if (flight.verticalRate! > 2) return 'CLIMBING';
      if (flight.verticalRate! < -2) return 'DESCENDING';
    }
    
    if (flight.altitude != null && flight.altitude! > 8000) return 'CRUISING';
    
    return 'EN ROUTE';
  }
}
