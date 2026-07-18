import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import '../../domain/entities/flight.dart';
import '../../domain/usecases/get_flights_usecase.dart';
import '../../data/datasources/flight_local_data_source.dart';

import '../../ai/prediction_service.dart';
import '../../core/utils/aviation_utils.dart';

class FlightProvider extends ChangeNotifier {
  final GetFlightsUseCase _getFlightsUseCase;
  final FlightLocalDataSource _localDataSource;
  final PredictionService _predictionService;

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
    List<Flight> baseFlights = _flights;
    if (_searchQuery.isNotEmpty) {
      baseFlights = _flights.where((f) => 
        f.callsign.toLowerCase().contains(_searchQuery.toLowerCase()) || 
        f.icao24.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        f.originCountry.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        (f.airline?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false)
      ).toList();
    }
    return baseFlights;
  }
  
  // Getter for emergency flights specifically for dashboard/alerts
  List<Flight> get emergencyFlights => _flights.where((f) => f.status == 'EMERGENCY').toList();

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get lastUpdateTime => _lastUpdateTime;
  String? get selectedFlightIcao => _selectedFlightIcao;
  bool get isWeatherLayerVisible => _isWeatherLayerVisible;

  List<LatLng> get selectedFlightPath {
    if (_selectedFlightIcao == null) return [];
    return _flightPaths[_selectedFlightIcao] ?? [];
  }

  FlightProvider(
    this._getFlightsUseCase,
    this._localDataSource,
    this._predictionService,
  ) {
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

  void _loadInitialData() async {
    final cached = _localDataSource.getCachedFlights();
    _flights = await _enrichFlights(cached);
    _lastUpdateTime = _localDataSource.getLastUpdateTime();
    if (_flights.isNotEmpty) {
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

  Future<List<Flight>> _enrichFlights(List<Flight> rawFlights) async {
    final List<Flight> enriched = [];
    for (var f in rawFlights) {
      final analysis = await _predictionService.analyzeFlight(f);
      enriched.add(f.copyWith(
        status: analysis['status'],
        riskScore: analysis['risk_score'],
        airline: AviationUtils.getAirlineName(f.callsign),
      ));
    }
    return enriched;
  }

  Future<void> _fetchFlights() async {
    if (_flights.isEmpty) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      final rawFlights = await _getFlightsUseCase.execute();
      
      // Enrich with AI analysis and metadata
      _flights = await _enrichFlights(rawFlights);

      for (var flight in _flights) {
        if (flight.latitude != null && flight.longitude != null) {
          final pos = LatLng(flight.latitude!, flight.longitude!);
          
          if (!_flightPaths.containsKey(flight.icao24)) {
            _flightPaths[flight.icao24] = [];
          }
          
          final path = _flightPaths[flight.icao24]!;
          if (path.isEmpty || path.last != pos) {
            path.add(pos);
            if (path.length > 30) path.removeAt(0);
          }
        }
      }

      _lastUpdateTime = _localDataSource.getLastUpdateTime();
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
