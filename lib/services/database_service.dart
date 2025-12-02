import 'package:hive_flutter/hive_flutter.dart';
import 'package:smart_greenhouse/models/sensor_data.dart';

class DatabaseService {
  static const String boxName = 'sensor_data_box';
  static const String settingsBoxName = 'settings_box';

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(SensorDataAdapter());
    await Hive.openBox<SensorData>(boxName);
    await Hive.openBox(settingsBoxName);
  }

  Box<SensorData> get sensorBox => Hive.box<SensorData>(boxName);
  Box get settingsBox => Hive.box(settingsBoxName);

  Future<void> addSensorData(SensorData data) async {
    await sensorBox.add(data);
  }

  List<SensorData> getAllSensorData() {
    return sensorBox.values.toList();
  }

  List<SensorData> getHistory(Duration duration) {
    final now = DateTime.now();
    return sensorBox.values.where((data) {
      return now.difference(data.timestamp) <= duration;
    }).toList();
  }

  // Settings
  Future<void> saveSetting(String key, dynamic value) async {
    await settingsBox.put(key, value);
  }

  dynamic getSetting(String key, {dynamic defaultValue}) {
    return settingsBox.get(key, defaultValue: defaultValue);
  }
}
