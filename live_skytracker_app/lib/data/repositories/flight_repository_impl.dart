import '../../domain/entities/flight.dart';
import '../../domain/repositories/flight_repository.dart';
import '../datasources/flight_local_data_source.dart';
import '../datasources/flight_remote_data_source.dart';

class FlightRepositoryImpl implements FlightRepository {
  final FlightRemoteDataSource remoteDataSource;
  final FlightLocalDataSource localDataSource;

  FlightRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<Flight>> getLiveFlights() async {
    try {
      final flights = await remoteDataSource.fetchFlights();
      await localDataSource.cacheFlights(flights);
      return flights;
    } catch (e) {
      // Fallback to cache on error
      return localDataSource.getCachedFlights();
    }
  }

  @override
  List<Flight> getCachedFlights() {
    return localDataSource.getCachedFlights();
  }
}
