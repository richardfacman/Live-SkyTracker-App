import '../entities/flight.dart';

abstract class FlightRepository {
  Future<List<Flight>> getLiveFlights();
  List<Flight> getCachedFlights();
}
