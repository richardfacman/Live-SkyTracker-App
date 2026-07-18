import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../constants/app_constants.dart';
import '../../data/datasources/flight_local_data_source.dart';
import '../../data/datasources/flight_remote_data_source.dart';
import '../../data/repositories/flight_repository_impl.dart';
import '../../domain/repositories/flight_repository.dart';
import '../../domain/usecases/get_flights_usecase.dart';
import '../../ai/prediction_service.dart';
import '../../ai/eta_service.dart';
import '../../ai/risk_service.dart';
import '../../ai/fuel_service.dart';
import '../../ai/anomaly_service.dart';
import '../../ai/trajectory_service.dart';
import '../../ai/weather_service.dart';
import '../../data/repositories/airline_repository.dart';

final sl = GetIt.instance; // sl: Service Locator

Future<void> init() async {
  // External
  final flightBox = await Hive.openBox(AppConstants.flightCacheBox);
  sl.registerLazySingleton(() => Dio());
  sl.registerLazySingleton(() => flightBox);

  // Data Sources
  sl.registerLazySingleton<FlightRemoteDataSource>(
    () => OpenSkyRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<FlightLocalDataSource>(
    () => FlightLocalDataSourceImpl(sl()),
  );

  // Repositories
  sl.registerLazySingleton<FlightRepository>(
    () => FlightRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );
  sl.registerLazySingleton(() => AirlineRepository());

  // Use Cases
  sl.registerLazySingleton(() => GetFlightsUseCase(sl()));

  // AI Services
  sl.registerLazySingleton(() => EtaService());
  sl.registerLazySingleton(() => RiskService());
  sl.registerLazySingleton(() => FuelService());
  sl.registerLazySingleton(() => AnomalyService());
  sl.registerLazySingleton(() => TrajectoryService());
  sl.registerLazySingleton(() => WeatherService());
  sl.registerLazySingleton(() => PredictionService(
        etaService: sl(),
        riskService: sl(),
        fuelService: sl(),
        anomalyService: sl(),
        trajectoryService: sl(),
        weatherService: sl(),
      ));
}
