import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'core/theme/app_theme.dart';
import 'core/di/dependency_injection.dart' as di;
import 'presentation/providers/flight_provider.dart';
import 'presentation/screens/map_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    debugPrint("Initializing DotEnv...");
    await dotenv.load(fileName: ".env");

    debugPrint("Initializing Hive...");
    await Hive.initFlutter();

    debugPrint("Initializing DI...");
    await di.init();

    debugPrint("Starting App...");
    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => FlightProvider(di.sl(), di.sl(), di.sl()),
          ),
        ],
        child: const LiveSkyTrackerApp(),
      ),
    );
  } catch (e, stack) {
    debugPrint("FATAL ERROR ON STARTUP: $e");
    debugPrint(stack.toString());
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: SelectableText("Critical Initialization Error: $e\n\n$stack"),
        ),
      ),
    ));
  }
}

class LiveSkyTrackerApp extends StatelessWidget {
  const LiveSkyTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Live Sky Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const MapScreen(),
    );
  }
}
