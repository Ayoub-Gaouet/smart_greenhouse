import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_greenhouse/viewmodels/home_viewmodel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeViewModel vm = Get.find<HomeViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text('app_title'.tr),
        actions: [
          Obx(
            () => Tooltip(
              message: vm.isAutoMode.value ? 'auto_mode'.tr : 'manual_mode'.tr,
              child: Switch(
                value: vm.isAutoMode.value,
                onChanged: vm.toggleAutoMode,
                activeThumbColor: Colors.green,
                thumbIcon: WidgetStateProperty.resolveWith<Icon?>((states) {
                  if (states.contains(WidgetState.selected)) {
                    return const Icon(Icons.auto_mode);
                  }
                  return const Icon(Icons.back_hand);
                }),
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'dashboard'.tr,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildSensorCard(
                  title: 'temperature'.tr,
                  value: vm.temperature,
                  unit: "°C",
                  icon: Icons.thermostat,
                  color: Colors.orange,
                  isAlert: vm.highTempAlert,
                ),
                _buildSensorCard(
                  title: 'air_humidity'.tr,
                  value: vm.humidityAir,
                  unit: "%",
                  icon: Icons.water_drop,
                  color: Colors.blue,
                ),
                _buildSensorCard(
                  title: 'soil_humidity'.tr,
                  value: vm.humiditySoil,
                  unit: "%",
                  icon: Icons.grass,
                  color: Colors.brown,
                  isAlert: vm.lowSoilHumAlert,
                ),
                _buildSensorCard(
                  title: 'water_level'.tr,
                  value: vm.waterLevel,
                  unit: "%",
                  icon: Icons.water_damage,
                  color: Colors.blueGrey,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Obx(
              () => Card(
                color: vm.flameDetected.value ? Colors.red : Colors.green,
                child: ListTile(
                  leading: Icon(
                    vm.flameDetected.value
                        ? Icons.local_fire_department
                        : Icons.check_circle,
                    color: Colors.white,
                    size: 32,
                  ),
                  title: Text(
                    vm.flameDetected.value
                        ? 'fire_detected'.tr
                        : 'system_normal'.tr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    vm.flameDetected.value
                        ? 'immediate_action'.tr
                        : 'no_fire'.tr,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSensorCard({
    required String title,
    required RxDouble value,
    required String unit,
    required IconData icon,
    required Color color,
    RxBool? isAlert,
  }) {
    return Obx(() {
      final alert = isAlert?.value ?? false;
      return Card(
        elevation: 4,
        color: alert ? Colors.red.shade100 : null,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: alert ? Colors.red : color),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "${value.value.toStringAsFixed(1)} $unit",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: alert ? Colors.red : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
