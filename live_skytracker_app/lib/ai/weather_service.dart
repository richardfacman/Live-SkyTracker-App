import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class WeatherService {
  final Dio _dio = Dio();
  final String _apiKey = dotenv.env['OPENWEATHER_API_KEY'] ?? '';

  Future<Map<String, dynamic>> getFlightWeather(double lat, double lon) async {
    if (_apiKey.isEmpty || _apiKey == 'YOUR_OPENWEATHER_API_KEY_HERE') {
      return _getMockWeather();
    }

    try {
      final response = await _dio.get(
        'https://api.openweathermap.org/data/2.5/weather',
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'appid': _apiKey,
          'units': 'metric',
        },
      );

      if (response.statusCode == 200) {
        return _analyzeWeather(response.data);
      }
    } catch (e) {
      // Fallback to mock
    }
    return _getMockWeather();
  }

  Map<String, dynamic> _analyzeWeather(dynamic data) {
    final windSpeed = data['wind']['speed']?.toDouble() ?? 0.0;
    final rain = data['rain']?['1h']?.toDouble() ?? 0.0;
    final visibility = data['visibility']?.toDouble() ?? 10000.0;
    final clouds = data['clouds']['all']?.toInt() ?? 0;
    
    double turbulenceScore = (windSpeed * 2) + (clouds / 10);
    double rainRisk = rain > 0 ? (rain * 20).clamp(0, 100) : 0;
    double visibilityScore = (visibility / 100).clamp(0, 100);
    
    return {
      'wind_speed': windSpeed,
      'rain': rain,
      'visibility': visibility,
      'turbulence_score': turbulenceScore.clamp(0, 100),
      'rain_risk': rainRisk,
      'visibility_score': visibilityScore,
      'description': data['weather']?[0]?['description'] ?? 'Clear',
      'severity': (turbulenceScore + rainRisk) > 50 ? 'HIGH' : 'LOW',
    };
  }

  Map<String, dynamic> _getMockWeather() {
    return {
      'wind_speed': 5.0,
      'rain': 0.0,
      'visibility': 10000.0,
      'turbulence_score': 15.0,
      'rain_risk': 0.0,
      'visibility_score': 100.0,
      'description': 'Mock Clear Sky',
      'severity': 'LOW',
    };
  }
}
