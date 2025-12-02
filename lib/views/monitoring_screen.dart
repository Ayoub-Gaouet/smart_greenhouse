import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_greenhouse/services/database_service.dart';
import 'package:smart_greenhouse/models/sensor_data.dart';

class MonitoringScreen extends StatefulWidget {
  const MonitoringScreen({super.key});

  @override
  State<MonitoringScreen> createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends State<MonitoringScreen> {
  final DatabaseService _db = Get.find<DatabaseService>();
  String _filter = 'day'; // day, week, month
  List<SensorData> _data = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    Duration duration;
    final currentFilter = _filter.toLowerCase();

    switch (currentFilter) {
      case 'week':
        duration = const Duration(days: 7);
        break;
      case 'month':
        duration = const Duration(days: 30);
        break;
      case 'day':
      default:
        duration = const Duration(days: 1);
        break;
    }
    setState(() {
      _data = _db.getHistory(duration);
      // Sort by timestamp
      _data.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    });
  }

  @override
  Widget build(BuildContext context) {
    final filterOptions = ['day', 'week', 'month'];
    final filterLabels = {
      'day': 'day'.tr,
      'week': 'week'.tr,
      'month': 'month'.tr,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text('monitoring'.tr),
        actions: [
          DropdownButton<String>(
            value: _filter,
            items: filterOptions.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(filterLabels[value] ?? value),
              );
            }).toList(),
            onChanged: (newValue) {
              if (newValue != null) {
                setState(() {
                  _filter = newValue;
                });
                _loadData();
              }
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: _data.isEmpty
          ? Center(child: Text('no_data_available'.tr))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildChart(
                  'temperature_celsius'.tr,
                  (d) => d.temperature,
                  Colors.orange,
                ),
                const SizedBox(height: 24),
                _buildChart(
                  'air_humidity_percent'.tr,
                  (d) => d.humidityAir,
                  Colors.blue,
                ),
                const SizedBox(height: 24),
                _buildChart(
                  'soil_humidity_percent'.tr,
                  (d) => d.humiditySoil,
                  Colors.brown,
                ),
              ],
            ),
    );
  }

  Widget _buildChart(
    String title,
    double Function(SensorData) getValue,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: const FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: _data.asMap().entries.map((e) {
                        return FlSpot(e.key.toDouble(), getValue(e.value));
                      }).toList(),
                      isCurved: true,
                      color: color,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: color.withValues(alpha: 0.2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
