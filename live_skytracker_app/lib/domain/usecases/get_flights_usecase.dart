import '../entities/flight.dart';
import '../repositories/flight_repository.dart';

class GetFlightsUseCase {
  final FlightRepository repository;

  GetFlightsUseCase(this.repository);

  Future<List<Flight>> execute() {
    return repository.getLiveFlights();
  }
}
