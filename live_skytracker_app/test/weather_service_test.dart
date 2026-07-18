import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:live_skytracker_app/ai/weather_service.dart';

void main() {
  setUpAll(() async {
    dotenv.testLoad(fileInput: 'OPENWEATHER_API_KEY=test_key');
  });

  group('WeatherService Tests', () {
    late WeatherService service;

    setUp(() {
      service = WeatherService();
    });

    test('Should analyze weather data structure correctly', () async {
      final result = await service.getFlightWeather(0, 0); 
      
      expect(result.containsKey('turbulence_score'), true);
      expect(result.containsKey('severity'), true);
      expect(result.containsKey('visibility_score'), true);
    });
  });
}
