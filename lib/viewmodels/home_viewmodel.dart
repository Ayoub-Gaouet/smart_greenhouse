import 'dart:async';
import 'package:get/get.dart';
import 'package:smart_greenhouse/models/sensor_data.dart';
import 'package:smart_greenhouse/services/bluetooth_service.dart';
import 'package:smart_greenhouse/services/database_service.dart';

class HomeViewModel extends GetxController {
  final BluetoothService _bluetoothService = Get.find<BluetoothService>();
  final DatabaseService _databaseService = Get.find<DatabaseService>();

  final temperature = 0.0.obs;
  final humidityAir = 0.0.obs;
  final humiditySoil = 0.0.obs;
  final waterLevel = 0.0.obs;
  final flameDetected = false.obs;
  final isAutoMode = true.obs;

  // Alerts
  final highTempAlert = false.obs;
  final lowSoilHumAlert = false.obs;
  final fireAlert = false.obs;

  StreamSubscription? _dataSubscription;
  String _buffer = "";

  @override
  void onInit() {
    super.onInit();
    _dataSubscription = _bluetoothService.dataStream.listen(_parseData);
    // Load initial settings if any
    isAutoMode.value = _databaseService.getSetting(
      'isAutoMode',
      defaultValue: true,
    );
  }

  @override
  void onClose() {
    _dataSubscription?.cancel();
    super.onClose();
  }

  void toggleAutoMode(bool value) {
    isAutoMode.value = value;
    _databaseService.saveSetting('isAutoMode', value);
    // Send command to Arduino if needed, e.g., "A1" or "A0"
  }

  void _parseData(String data) {
    _buffer += data;
    if (_buffer.contains('\n')) {
      final parts = _buffer.split('\n');
      for (var i = 0; i < parts.length - 1; i++) {
        _processMessage(parts[i].trim());
      }
      _buffer = parts.last;
    }
  }

  void _processMessage(String message) {
    // Format: T;H;HS;WL;FL
    // Example: 25.4;45;32;75;0
    try {
      final values = message.split(';');
      if (values.length == 5) {
        final temp = double.parse(values[0]);
        final humAir = double.parse(values[1]);
        final humSoil = double.parse(values[2]);
        final water = double.parse(values[3]);
        final flame = values[4] == '1';

        temperature.value = temp;
        humidityAir.value = humAir;
        humiditySoil.value = humSoil;
        waterLevel.value = water;
        flameDetected.value = flame;

        _checkAlerts();
        _saveData();
      }
    } catch (e) {
      print("Error parsing data: $e");
    }
  }

  void _checkAlerts() {
    final maxTemp = _databaseService.getSetting('maxTemp', defaultValue: 30.0);
    final minSoil = _databaseService.getSetting('minSoil', defaultValue: 20.0);

    highTempAlert.value = temperature.value > maxTemp;
    lowSoilHumAlert.value = humiditySoil.value < minSoil;
    fireAlert.value = flameDetected.value;
  }

  void _saveData() {
    final data = SensorData(
      temperature: temperature.value,
      humidityAir: humidityAir.value,
      humiditySoil: humiditySoil.value,
      waterLevel: waterLevel.value,
      flameDetected: flameDetected.value,
      timestamp: DateTime.now(),
    );
    _databaseService.addSensorData(data);
  }
}
