import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../core/constants/app_constants.dart';
import '../models/flight_model.dart';

abstract class FlightRemoteDataSource {
  Future<List<FlightModel>> fetchFlights();
}

class OpenSkyRemoteDataSource implements FlightRemoteDataSource {
  final Dio _dio;
  final Logger _logger = Logger();
  int _currentProxyIndex = 0;

  OpenSkyRemoteDataSource(this._dio) {
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 90);
    
    // Add auth if available in .env
    final username = dotenv.env['OPENSKY_USERNAME'];
    final password = dotenv.env['OPENSKY_PASSWORD'];
    if (username != null && password != null && username.isNotEmpty) {
      final auth = 'Basic ${base64Encode(utf8.encode('$username:$password'))}';
      _dio.options.headers['Authorization'] = auth;
    }

    _dio.interceptors.add(RetryInterceptor(
      dio: _dio,
      logPrint: (message) => _logger.w(message),
      retries: 2,
      retryDelays: const [Duration(seconds: 5), Duration(seconds: 10)],
      retryableExtraStatuses: {429, 500, 503},
    ));
  }

  @override
  Future<List<FlightModel>> fetchFlights() async {
    String targetUrl = AppConstants.openSkyUrl;
    if (kIsWeb) {
      final String proxy = AppConstants.proxies[_currentProxyIndex];
      targetUrl = proxy.contains('allorigins') 
          ? '$proxy${Uri.encodeComponent(AppConstants.openSkyUrl)}' 
          : '$proxy${AppConstants.openSkyUrl}';
    }

    try {
      _logger.d("Fetching flights from: $targetUrl");
      final response = await _dio.get(targetUrl);
      
      if (response.statusCode == 200 && response.data != null) {
        // Move heavy parsing to background isolate
        return await compute(_parseFlights, response.data);
      }
      
      _rotateProxy();
      throw Exception("Failed to load flights: ${response.statusCode}");
    } catch (e) {
      _rotateProxy();
      rethrow;
    }
  }

  static List<FlightModel> _parseFlights(dynamic data) {
    dynamic decodedData;
    if (data is Map && data.containsKey('contents')) {
      decodedData = json.decode(data['contents']);
    } else if (data is String) {
      decodedData = json.decode(data);
    } else {
      decodedData = data;
    }

    final List<dynamic>? states = (decodedData is Map) ? decodedData['states'] : null;
    if (states == null) return [];

    return states
        .where((s) => s is List && s.length > 6 && s[5] != null && s[6] != null)
        .map((s) => FlightModel.fromRawList(s))
        .toList();
  }

  void _rotateProxy() {
    if (kIsWeb) {
      _currentProxyIndex = (_currentProxyIndex + 1) % AppConstants.proxies.length;
      _logger.i("Rotating proxy to index: $_currentProxyIndex");
    }
  }
}
