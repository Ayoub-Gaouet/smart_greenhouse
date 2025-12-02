import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

class BluetoothService extends GetxService {
  final FlutterBluetoothSerial _bluetooth = FlutterBluetoothSerial.instance;
  BluetoothConnection? connection;

  final isConnected = false.obs;
  final isScanning = false.obs;
  final devicesList = <BluetoothDiscoveryResult>[].obs;

  // Stream for incoming data
  final _dataStreamController = StreamController<String>.broadcast();
  Stream<String> get dataStream => _dataStreamController.stream;

  @override
  void onInit() {
    super.onInit();
    requestPermissions();
  }

  Future<void> requestPermissions() async {
    await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();
  }

  Future<void> startScan() async {
    isScanning.value = true;
    devicesList.clear();

    _bluetooth
        .startDiscovery()
        .listen((r) {
          final existingIndex = devicesList.indexWhere(
            (element) => element.device.address == r.device.address,
          );
          if (existingIndex >= 0) {
            devicesList[existingIndex] = r;
          } else {
            devicesList.add(r);
          }
        })
        .onDone(() {
          isScanning.value = false;
        });
  }

  Future<void> connectToDevice(BluetoothDevice device) async {
    try {
      connection = await BluetoothConnection.toAddress(device.address);
      isConnected.value = true;

      connection!.input!.listen(_onDataReceived).onDone(() {
        isConnected.value = false;
        connection = null;
      });
    } catch (e) {
      print('Error connecting: $e');
      isConnected.value = false;
    }
  }

  void _onDataReceived(Uint8List data) {
    // Convert bytes to string and handle fragmentation if necessary
    // For simplicity, assuming messages end with newline or are complete
    // In a real scenario, we might need a buffer
    String message = utf8.decode(data);
    _dataStreamController.add(message);
  }

  Future<void> sendCommand(String command) async {
    if (connection != null && connection!.isConnected) {
      connection!.output.add(utf8.encode(command + "\r\n"));
      await connection!.output.allSent;
    }
  }

  void disconnect() {
    connection?.close();
    connection = null;
    isConnected.value = false;
  }
}
