import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_greenhouse/viewmodels/home_viewmodel.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeViewModel vm = Get.find<HomeViewModel>();

    return Scaffold(
      appBar: AppBar(title: Text('alerts'.tr)),
      body: Obx(() {
        final alerts = <Widget>[];

        if (vm.fireAlert.value) {
          alerts.add(
            _buildAlertCard(
              'fire_detected'.tr,
              'immediate_action'.tr,
              Icons.local_fire_department,
              Colors.red,
            ),
          );
        }
        if (vm.highTempAlert.value) {
          alerts.add(
            _buildAlertCard(
              'high_temperature'.tr,
              'temperature_exceeds_threshold'.tr,
              Icons.thermostat,
              Colors.orange,
            ),
          );
        }
        if (vm.lowSoilHumAlert.value) {
          alerts.add(
            _buildAlertCard(
              'low_soil_humidity'.tr,
              'plants_need_water'.tr,
              Icons.grass,
              Colors.brown,
            ),
          );
        }

        if (alerts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle_outline,
                    size: 64, color: Colors.green),
                const SizedBox(height: 16),
                Text('no_alerts'.tr, style: const TextStyle(fontSize: 18)),
              ],
            ),
          );
        }

        return ListView(padding: const EdgeInsets.all(16), children: alerts);
      }),
    );
  }

  Widget _buildAlertCard(
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Card(
      color: color.withValues(alpha: 0.1),
      child: ListTile(
        leading: Icon(icon, color: color, size: 32),
        title: Text(
          title,
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
      ),
    );
  }
}
