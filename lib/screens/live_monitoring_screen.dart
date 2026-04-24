import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fall_detection_app/screens/live_data.dart'; // Ensure this path is correct
import '../widgets/ecg_graph.dart';

class LiveMonitoringScreen extends StatefulWidget {
  const LiveMonitoringScreen({super.key});

  @override
  State<LiveMonitoringScreen> createState() => _LiveMonitoringScreenState();
}

class _LiveMonitoringScreenState extends State<LiveMonitoringScreen> {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    // Rebuild UI every 100ms for a smooth live effect
    _refreshTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Pulling fresh data from your global LiveData class
    final eeg = LiveData.eeg;
    final emg = LiveData.emg;
    final acc = LiveData.acc;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Live Sensor Feed"),
        elevation: 0,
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
              700.0, // maxY for EEG
            ),
            _buildGraphCard(
              "Muscle Activity (EMG)",
              emg,
              Colors.green,
              Icons.fitness_center,
              300.0, // maxY for EMG
            ),
            _buildGraphCard(
              "Motion Stability (ACC)",
              acc,
              Colors.orange,
              Icons.edgesensor_high,
              30.0, // maxY for Accelerometer (adjusted slightly up to give the line breathing room)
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
    double maxY,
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
              child: ECGGraph(
                eegBuffer: buffer,
                maxY:
                    maxY, // ✅ CRITICAL FIX: Actually passing the maxY to the graph!
              ),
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
