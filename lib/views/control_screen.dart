import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_greenhouse/services/bluetooth_service.dart';

class ControlScreen extends StatelessWidget {
  ControlScreen({super.key});

  final BluetoothService _bluetoothService = Get.find<BluetoothService>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('manual_control'.tr)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildControlRow(
              'water_pump'.tr,
              "P1",
              "P0",
              Icons.water_drop,
            ),
            const SizedBox(height: 16),
            _buildControlRow(
              'ventilation_fan'.tr,
              "F1",
              "F0",
              Icons.wind_power,
            ),
            const SizedBox(height: 16),
            _buildControlRow(
              'door_servo'.tr,
              "D1",
              "D0",
              Icons.door_sliding,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlRow(
    String title,
    String onCmd,
    String offCmd,
    IconData icon,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => _bluetoothService.sendCommand(onCmd),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: Text('on'.tr),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => _bluetoothService.sendCommand(offCmd),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: Text('off'.tr),
            ),
          ],
        ),
      ),
    );
  }
}
