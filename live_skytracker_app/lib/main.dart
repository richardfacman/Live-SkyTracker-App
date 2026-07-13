import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'screens/map_screen.dart';
import 'providers/flight_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive for offline caching
  await Hive.initFlutter();
  await Hive.openBox('flight_cache');

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FlightProvider()),
      ],
      child: const LiveSkyTrackerApp(),
    ),
  );
}

class LiveSkyTrackerApp extends StatelessWidget {
  const LiveSkyTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Live Sky Tracker',
      theme: ThemeData.dark(useMaterial3: true),
      home: const MapScreen(),
    );
  }
}
