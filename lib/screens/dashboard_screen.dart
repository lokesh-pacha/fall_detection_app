import 'package:flutter/material.dart';
import 'live_data.dart';
import 'dart:async';
import 'dart:math';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    // Refresh the dashboard UI every 500ms to show real-time changes
    _refreshTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  // --- Logic to extract Dynamic Values ---

  double _getBrainIntensity() {
    if (LiveData.eeg.isEmpty) return 0.0;
    // Mean Absolute Value (MAV) is a standard way to measure signal strength
    double sum = LiveData.eeg.map((e) => e.abs()).reduce((a, b) => a + b);
    return sum / LiveData.eeg.length;
  }

  double _getMusclePeak() {
    if (LiveData.emg.isEmpty) return 0.0;
    // Returns the highest spike in the current window
    return LiveData.emg.reduce(max);
  }

  String _getSystemStatus(double tilt) {
    if (LiveData.acc.isEmpty) return "DISCONNECTED";
    if (tilt > 60) return "CRITICAL";
    if (tilt > 30) return "WARNING";
    return "HEALTHY";
  }

  @override
  Widget build(BuildContext context) {
    // 1. Calculate the values
    double brainVal = _getBrainIntensity();
    double muscleVal = _getMusclePeak();
    double currentTilt = LiveData.acc.isNotEmpty ? LiveData.acc.last : 0.0;
    String statusStr = _getSystemStatus(currentTilt);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Modern Dark Slate
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(statusStr),
              const SizedBox(height: 30),

              // 2x2 Grid for the Metrics
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    _buildMetricCard(
                      "BRAIN ACTIVITY",
                      "${brainVal.toStringAsFixed(1)} μV",
                      Icons.psychology,
                      Colors.cyanAccent,
                    ),
                    _buildMetricCard(
                      "MUSCLE LOAD",
                      "${muscleVal.toStringAsFixed(1)} mV",
                      Icons.fitness_center,
                      Colors.orangeAccent,
                    ),
                    _buildMetricCard(
                      "BODY TILT",
                      "${currentTilt.toStringAsFixed(1)}°",
                      Icons.navigation_outlined,
                      Colors.greenAccent,
                    ),
                    _buildMetricCard(
                      "SYSTEM STATUS",
                      statusStr,
                      Icons.shield_outlined,
                      statusStr == "HEALTHY"
                          ? Colors.blueAccent
                          : Colors.redAccent,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              _buildConnectionStatus(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String status) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "VITAL SIGNALS",
          style: TextStyle(
            color: Colors.white54,
            fontSize: 12,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Live Dashboard",
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            _buildStatusBadge(status),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color = status == "HEALTHY" ? Colors.greenAccent : Colors.redAccent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildMetricCard(
    String title,
    String value,
    IconData icon,
    Color accentColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: accentColor, size: 32),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionStatus() {
    bool isConnected = LiveData.acc.isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            Icons.bluetooth,
            color: isConnected ? Colors.blueAccent : Colors.grey,
            size: 18,
          ),
          const SizedBox(width: 10),
          Text(
            isConnected ? "Hardware Connected" : "No Device Detected",
            style: TextStyle(
              color: isConnected ? Colors.white70 : Colors.white38,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
