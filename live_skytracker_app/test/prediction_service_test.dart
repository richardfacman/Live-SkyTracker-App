import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:live_skytracker_app/ai/prediction_service.dart';
import 'package:live_skytracker_app/ai/eta_service.dart';
import 'package:live_skytracker_app/ai/risk_service.dart';
import 'package:live_skytracker_app/ai/fuel_service.dart';
import 'package:live_skytracker_app/ai/anomaly_service.dart';
import 'package:live_skytracker_app/ai/trajectory_service.dart';
import 'package:live_skytracker_app/ai/weather_service.dart';
import 'package:live_skytracker_app/domain/entities/flight.dart';

void main() {
  setUpAll(() async {
    dotenv.testLoad(fileInput: 'OPENWEATHER_API_KEY=test_key');
  });

  group('PredictionService Tests', () {
    late PredictionService service;

    setUp(() {
      service = PredictionService(
        etaService: EtaService(),
        riskService: RiskService(),
        fuelService: FuelService(),
        anomalyService: AnomalyService(),
        trajectoryService: TrajectoryService(),
        weatherService: WeatherService(),
      );
    });

    test('Should detect emergency status for Squawk 7700', () async {
      final flight = Flight(
        icao24: 'test1',
        callsign: 'TEST7700',
        originCountry: 'USA',
        squawk: '7700',
      );

      final analysis = await service.analyzeFlight(flight);
      expect(analysis['status'], 'EMERGENCY');
      expect(analysis['risk_score'], greaterThan(70));
    });

    test('Should detect climbing status', () async {
      final flight = Flight(
        icao24: 'test2',
        callsign: 'CLIMB1',
        originCountry: 'USA',
        verticalRate: 15.0,
      );

      final analysis = await service.analyzeFlight(flight);
      expect(analysis['status'], 'CLIMBING');
    });

    test('Should estimate high fuel for low altitude', () async {
      final flight = Flight(
        icao24: 'test3',
        callsign: 'LOW1',
        originCountry: 'USA',
        altitude: 2000.0,
        velocity: 200.0,
      );

      final analysis = await service.analyzeFlight(flight);
      expect(analysis['fuel_kg_hr'], greaterThan(3000));
    });
  });
}
