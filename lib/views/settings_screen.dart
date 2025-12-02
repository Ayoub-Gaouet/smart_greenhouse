import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_greenhouse/services/bluetooth_service.dart';
import 'package:smart_greenhouse/services/database_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final BluetoothService _bluetooth = Get.find<BluetoothService>();
  final DatabaseService _db = Get.find<DatabaseService>();

  final TextEditingController _maxTempController = TextEditingController();
  final TextEditingController _minSoilController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _maxTempController.text = _db
        .getSetting('maxTemp', defaultValue: 30.0)
        .toString();
    _minSoilController.text = _db
        .getSetting('minSoil', defaultValue: 20.0)
        .toString();
  }

  void _saveThresholds() {
    final maxTemp = double.tryParse(_maxTempController.text) ?? 30.0;
    final minSoil = double.tryParse(_minSoilController.text) ?? 20.0;

    _db.saveSetting('maxTemp', maxTemp);
    _db.saveSetting('minSoil', minSoil);

    Get.snackbar(
      'success'.tr,
      'saved_success'.tr,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('settings'.tr)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'bluetooth_connection'.tr,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Obx(() {
            if (_bluetooth.isConnected.value) {
              return ListTile(
                leading: const Icon(
                  Icons.bluetooth_connected,
                  color: Colors.green,
                ),
                title: Text('connected'.tr),
                subtitle: Text(
                  _bluetooth.connection?.input.toString() ?? "Device",
                ), // Ideally show device name
                trailing: ElevatedButton(
                  onPressed: _bluetooth.disconnect,
                  child: Text('disconnect'.tr),
                ),
              );
            } else {
              return Column(
                children: [
                  ElevatedButton.icon(
                    onPressed: _bluetooth.isScanning.value
                        ? null
                        : _bluetooth.startScan,
                    icon: _bluetooth.isScanning.value
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.search),
                    label: Text(
                      _bluetooth.isScanning.value ? 'scanning'.tr : 'scan'.tr,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._bluetooth.devicesList.map((result) {
                    return ListTile(
                      title: Text(result.device.name ?? 'unknown_device'.tr),
                      subtitle: Text(result.device.address),
                      trailing: ElevatedButton(
                        onPressed: () =>
                            _bluetooth.connectToDevice(result.device),
                        child: Text('connect'.tr),
                      ),
                    );
                  }).toList(),
                ],
              );
            }
          }),

          const Divider(height: 32),

          Text(
            'thresholds'.tr,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _maxTempController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'max_temp_alert'.tr,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _minSoilController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'min_soil_alert'.tr,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _saveThresholds,
            child: Text('save_thresholds'.tr),
          ),

          const Divider(height: 32),

          Text(
            'language'.tr,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          ListTile(
            title: const Text("English"),
            leading: Radio(
              value: "en",
              groupValue: Get.locale?.languageCode,
              onChanged: (v) async {
                Get.updateLocale(const Locale('en', 'US'));
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString('language_code', 'en');
                await prefs.setString('language_country', 'US');
              },
            ),
          ),
          ListTile(
            title: const Text("Français"),
            leading: Radio(
              value: "fr",
              groupValue: Get.locale?.languageCode,
              onChanged: (v) async {
                Get.updateLocale(const Locale('fr', 'FR'));
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString('language_code', 'fr');
                await prefs.setString('language_country', 'FR');
              },
            ),
          ),
        ],
      ),
    );
  }
}
