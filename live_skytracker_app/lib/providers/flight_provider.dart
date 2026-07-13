import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:latlong2/latlong.dart';
import '../models/flight_model.dart';
import '../services/api_service.dart';

class FlightProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Flight> _flights = [];
  bool _isLoading = false;
  Timer? _timer;
  String? _errorMessage;
  String? _lastUpdateTime;

  String _searchQuery = '';
  String? _selectedFlightIcao;
  final Map<String, List<LatLng>> _flightPaths = {}; 
  bool _isWeatherLayerVisible = false;

  List<Flight> get flights {
    if (_searchQuery.isEmpty) return _flights;
    return _flights.where((f) => 
      f.callsign.toLowerCase().contains(_searchQuery.toLowerCase()) || 
      f.icao24.toLowerCase().contains(_searchQuery.toLowerCase()) ||
      f.originCountry.toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get lastUpdateTime => _lastUpdateTime;
  String? get selectedFlightIcao => _selectedFlightIcao;
  bool get isWeatherLayerVisible => _isWeatherLayerVisible;

  List<LatLng> get selectedFlightPath {
    if (_selectedFlightIcao == null) return [];
    return _flightPaths[_selectedFlightIcao] ?? [];
  }

  FlightProvider() {
    _loadInitialData();
    startTracking();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectFlight(String? icao) {
    _selectedFlightIcao = icao;
    notifyListeners();
  }

  void toggleWeatherLayer() {
    _isWeatherLayerVisible = !_isWeatherLayerVisible;
    notifyListeners();
  }

  void _loadInitialData() {
    final box = Hive.box('flight_cache');
    final List<dynamic>? cachedStates = box.get('last_flights');
    _lastUpdateTime = box.get('last_update');
    
    if (cachedStates != null) {
      _flights = cachedStates
          .where((f) => f[5] != null && f[6] != null)
          .map((flightData) => Flight.fromRawList(flightData))
          .toList();
      notifyListeners();
    }
  }

  void startTracking() {
    _fetchFlights();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 40), (timer) {
      _fetchFlights();
    });
  }

  Future<void> _fetchFlights() async {
    if (_flights.isEmpty) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      final flights = await _apiService.fetchLiveFlights();
      
      // Update data
      _flights = flights;

      // Update trajectory paths for visible flights
      for (var flight in flights) {
        if (flight.latitude != null && flight.longitude != null) {
          final pos = LatLng(flight.latitude!, flight.longitude!);
          
          if (!_flightPaths.containsKey(flight.icao24)) {
            _flightPaths[flight.icao24] = [];
          }
          
          // Only add if location changed to save memory
          final path = _flightPaths[flight.icao24]!;
          if (path.isEmpty || path.last != pos) {
            path.add(pos);
            if (path.length > 30) path.removeAt(0); // Store last 30 positions
          }
        }
      }

      final box = Hive.box('flight_cache');
      _lastUpdateTime = box.get('last_update');
      _errorMessage = null;
    } catch (e) {
      _errorMessage = "Network issues. Rotating proxies...";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
