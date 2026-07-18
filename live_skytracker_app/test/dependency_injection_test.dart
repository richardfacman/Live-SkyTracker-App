import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:live_skytracker_app/core/di/dependency_injection.dart' as di;
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:live_skytracker_app/ai/prediction_service.dart';
import 'dart:io';

void main() {
  setUpAll(() async {
    dotenv.testLoad(fileInput: 'OPENWEATHER_API_KEY=test_key');
    
    // Initialize Hive with a temporary directory for VM tests
    final tempDir = Directory.systemTemp.createTempSync();
    Hive.init(tempDir.path);
  });

  test('DI initialization test', () async {
    // di.init() opens a box, so we need to ensure Hive is ready
    await di.init();
    
    expect(GetIt.instance.isRegistered<PredictionService>(), true);
  });
}
