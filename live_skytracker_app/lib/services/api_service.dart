import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:logger/logger.dart';
import '../models/flight_model.dart';

class ApiService {
  final Dio _dio = Dio();
  final Logger _logger = Logger();

  // Optimized Proxies
  final List<String> _proxies = [
    'https://api.allorigins.win/get?url=', // Use /get instead of /raw for better reliability
    'https://corsproxy.io/?',
    'https://thingproxy.freeboard.io/fetch/',
  ];
  int _currentProxyIndex = 0;

  ApiService() {
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 90);
    _dio.options.headers = {
      'Accept': 'application/json',
    };

    _dio.interceptors.add(RetryInterceptor(
      dio: _dio,
      logPrint: (message) => _logger.w(message),
      retries: 2,
      retryDelays: const [Duration(seconds: 5), Duration(seconds: 10)],
      retryableExtraStatuses: {429, 500, 503},
    ));
  }

  Future<List<Flight>> fetchLiveFlights() async {
    final box = Hive.box('flight_cache');
    // Using a bounding box if global is too slow/large
    const String openSkyUrl = 'https://opensky-network.org/api/states/all?lamin=15.0&lamax=30.0&lomin=70.0&lomax=110.0';
    
    String targetUrl = openSkyUrl;
    if (kIsWeb) {
      final String proxy = _proxies[_currentProxyIndex];
      targetUrl = proxy.contains('allorigins') 
          ? '$proxy${Uri.encodeComponent(openSkyUrl)}' 
          : '$proxy$openSkyUrl';
    }

    try {
      _logger.d("Fetching via proxy[$_currentProxyIndex]: $targetUrl");
      
      final response = await _dio.get(targetUrl);
      
      if (response.statusCode == 200 && response.data != null) {
        dynamic decodedData;
        
        // 1. AllOrigins specific handling (it wraps the response in a 'contents' field)
        if (response.data is Map && response.data.containsKey('contents')) {
          final String innerBody = response.data['contents'];
          decodedData = json.decode(innerBody);
        } else if (response.data is String) {
          final String body = response.data.trim();
          if (!body.startsWith('{') && !body.startsWith('[')) {
            throw Exception("Invalid JSON body");
          }
          decodedData = json.decode(body);
        } else {
          decodedData = response.data;
        }

        // 2. OpenSky specific parsing
        final List<dynamic>? states = (decodedData is Map) ? decodedData['states'] : null;
        
        if (states == null || states.isEmpty) {
          _logger.i("API returned empty states list.");
          return _loadFromCache(box);
        }

        final List<Flight> flights = [];
        for (var s in states) {
          if (s is List && s.length > 6 && s[5] != null && s[6] != null) {
            flights.add(Flight.fromRawList(s));
          }
        }

        // Save to cache
        await box.put('last_flights', states.take(200).toList());
        await box.put('last_update', DateTime.now().toIso8601String());

        _logger.i("Successfully synced ${flights.length} flights.");
        return flights;
      }
      
      _rotateProxy();
      return _loadFromCache(box);
    } catch (e) {
      _logger.e("Sync Error: $e");
      _rotateProxy();
      return _loadFromCache(box);
    }
  }

  List<Flight> _loadFromCache(Box box) {
    final List<dynamic>? cachedStates = box.get('last_flights');
    if (cachedStates == null) return [];
    
    return cachedStates
        .map((flightData) => Flight.fromRawList(flightData))
        .toList();
  }

  void _rotateProxy() {
    if (kIsWeb) {
      _currentProxyIndex = (_currentProxyIndex + 1) % _proxies.length;
      _logger.i("Rotating proxy to index: $_currentProxyIndex");
    }
  }
}
