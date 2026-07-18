import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import '../models/flight_model.dart';

abstract class FlightLocalDataSource {
  Future<void> cacheFlights(List<FlightModel> flights);
  List<FlightModel> getCachedFlights();
  String? getLastUpdateTime();
}

class FlightLocalDataSourceImpl implements FlightLocalDataSource {
  final Box _box;

  FlightLocalDataSourceImpl(this._box);

  @override
  Future<void> cacheFlights(List<FlightModel> flights) async {
    // Only cache top 200 to keep it lightweight for now as per original logic
    final rawStates = flights.take(200).map((f) => f.toJson()).toList();
    await _box.put(AppConstants.lastFlightsKey, rawStates);
    await _box.put(AppConstants.lastUpdateKey, DateTime.now().toIso8601String());
  }

  @override
  List<FlightModel> getCachedFlights() {
    final String? lastUpdate = _box.get(AppConstants.lastUpdateKey);
    if (lastUpdate == null) return [];

    final DateTime lastUpdateTime = DateTime.parse(lastUpdate);
    final Duration age = DateTime.now().difference(lastUpdateTime);
    
    // TTL of 2 hours for flight cache
    if (age.inHours > 2) {
      _box.delete(AppConstants.lastFlightsKey);
      _box.delete(AppConstants.lastUpdateKey);
      return [];
    }

    final List<dynamic>? cachedData = _box.get(AppConstants.lastFlightsKey);
    if (cachedData == null) return [];
    
    return cachedData.map((data) {
      if (data is List) return FlightModel.fromRawList(data);
      return FlightModel(
        icao24: data['icao24'],
        callsign: data['callsign'],
        originCountry: data['originCountry'],
        latitude: data['latitude'],
        longitude: data['longitude'],
        velocity: data['velocity'],
        altitude: data['altitude'],
        geoAltitude: data['geoAltitude'],
        heading: data['heading'],
        verticalRate: data['verticalRate'],
        squawk: data['squawk'],
        source: data['source'],
      );
    }).toList();
  }

  @override
  String? getLastUpdateTime() => _box.get(AppConstants.lastUpdateKey);
}
