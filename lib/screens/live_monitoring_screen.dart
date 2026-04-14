import 'dart:async';
import 'package:fall_detection_app/screens/live_data.dart';
import 'package:flutter/material.dart';
import '../widgets/ecg_graph.dart';

class LiveMonitoringScreen extends StatefulWidget {
  final List<double> eegData;
  final List<double> emgData;
  final List<double> accData;

  const LiveMonitoringScreen({
    super.key,
    required this.eegData,
    required this.emgData,
    required this.accData,
  });

  @override
  State<LiveMonitoringScreen> createState() => _LiveMonitoringScreenState();
}

class _LiveMonitoringScreenState extends State<LiveMonitoringScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    // 🔁 Auto refresh UI every 200ms
    _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final eeg = LiveData.eeg;
    final emg = LiveData.emg;
    final acc = LiveData.acc;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Live Sensor Feed"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListView(
          children: [
            _buildGraphCard(
              "Brain Activity (EEG)",
              eeg,
              Colors.blue,
              Icons.psychology,
            ),
            _buildGraphCard(
              "Muscle Activity (EMG)",
              emg,
              Colors.green,
              Icons.fitness_center,
            ),
            _buildGraphCard(
              "Motion Stability (ACC)",
              acc,
              Colors.orange,
              Icons.edgesensor_high,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGraphCard(
    String title,
    List<double> buffer,
    Color color,
    IconData icon,
  ) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            SizedBox(
              height: 180,
              width: double.infinity,
              child: ECGGraph(eegBuffer: buffer),
            ),
            const SizedBox(height: 5),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                buffer.isNotEmpty
                    ? "Live: ${buffer.last.toStringAsFixed(1)}"
                    : "No Data",
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
