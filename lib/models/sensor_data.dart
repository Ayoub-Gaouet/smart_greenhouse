import 'package:hive/hive.dart';

part 'sensor_data.g.dart';

@HiveType(typeId: 0)
class SensorData extends HiveObject {
  @HiveField(0)
  final double temperature;

  @HiveField(1)
  final double humidityAir;

  @HiveField(2)
  final double humiditySoil;

  @HiveField(3)
  final double waterLevel;

  @HiveField(4)
  final bool flameDetected;

  @HiveField(5)
  final DateTime timestamp;

  SensorData({
    required this.temperature,
    required this.humidityAir,
    required this.humiditySoil,
    required this.waterLevel,
    required this.flameDetected,
    required this.timestamp,
  });

  @override
  String toString() {
    return 'SensorData(temp: $temperature, humAir: $humidityAir, humSoil: $humiditySoil, water: $waterLevel, flame: $flameDetected, time: $timestamp)';
  }
}
