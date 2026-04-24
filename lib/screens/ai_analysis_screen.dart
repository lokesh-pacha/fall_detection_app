import 'package:flutter/material.dart';
import '../widgets/fall_risk_gauge.dart';
import 'live_data.dart';
import 'dart:async';
import 'dart:math';

class AIAnalysisScreen extends StatefulWidget {
  final String prediction;
  final double score;
  final double fallProbability;

  const AIAnalysisScreen({
    super.key,
    required this.prediction,
    required this.score,
    required this.fallProbability,
  });

  @override
  State<AIAnalysisScreen> createState() => _AIAnalysisScreenState();
}

class _AIAnalysisScreenState extends State<AIAnalysisScreen> {
  Timer? _analysisTimer;
  bool _isAnalyzing = false;

  @override
  void initState() {
    super.initState();
    _startDeepScan();
    // AUTOMATIC ANALYSIS: Every 10 seconds, trigger a visual "refresh"
    _analysisTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (mounted) {
        setState(() => _isAnalyzing = true);
        // Simulate a 1-second "Deep Scan" processing time
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) setState(() => _isAnalyzing = false);
        });
      }
    });
  }

  void _startDeepScan() {
    if (mounted) {
      setState(() => _isAnalyzing = true);
      // Let the "Deep Scan" run for 2 seconds so the user sees the loading
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _isAnalyzing = false);
      });
    }
  }

  @override
  void dispose() {
    _analysisTimer?.cancel();
    super.dispose();
  }

  // --- Better Color Palette ---
  Color _getStatusColor() {
    if (widget.prediction.contains("FALL")) return Colors.redAccent;
    if (widget.prediction.contains("Risk") ||
        widget.prediction.contains("Alert"))
      return Colors.orangeAccent;
    return Colors
        .cyanAccent; // Changed from Green to Cyan for a modern tech feel
  }

  @override
  Widget build(BuildContext context) {
    final Color statusColor = _getStatusColor();
    final double liveTilt = LiveData.acc.isNotEmpty ? LiveData.acc.last : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Dark Slate
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- HEADER WITH BACKGROUND IMAGE ---
            Stack(
              children: [
                Container(
                  height: 350,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(40),
                    ),
                    image: const DecorationImage(
                      image: AssetImage(
                        "assets/images/neural_bg.jpg",
                      ), // Ensure you have this in pubspec
                      fit: BoxFit.cover,
                      opacity: 0.3,
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        statusColor.withOpacity(0.6),
                        const Color(0xFF0F172A),
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      Text(
                        _isAnalyzing
                            ? "PERFORMING DEEP SCAN..."
                            : "NEURAL ANALYSIS ACTIVE",
                        style: TextStyle(
                          color: statusColor,
                          letterSpacing: 2,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 30),
                      // Gauge now uses the dynamic score
                      Center(child: FallRiskGauge(riskPercent: widget.score)),
                      const SizedBox(height: 25),
                      Text(
                        widget.prediction.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      if (_isAnalyzing) const SizedBox(height: 10),
                      if (_isAnalyzing)
                        const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                    ],
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "DATA FUSION METRICS",
                    style: TextStyle(
                      color: Colors.white38,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Motion Orientation
                  _buildDataCard(
                    "Body Tilt",
                    "${liveTilt.toStringAsFixed(1)}°",
                    liveTilt > 45 ? Colors.redAccent : Colors.cyanAccent,
                    Icons.biotech,
                  ),

                  // Neural Logic
                  _buildDataCard(
                    "Neural Variance",
                    widget.score < 30 ? "Stable Alpha" : "Irregular Pattern",
                    widget.score < 30 ? Colors.cyanAccent : Colors.orangeAccent,
                    Icons.psychology,
                  ),

                  // Probability Logic
                  _buildDataCard(
                    "Risk Score",
                    "${widget.score.toInt()}/100",
                    statusColor,
                    Icons.shutter_speed,
                  ),

                  const SizedBox(height: 30),
                  _buildAdvisoryBox(statusColor),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataCard(String title, String val, Color col, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: col.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Icon(icon, color: col),
          const SizedBox(width: 20),
          Text(
            title,
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const Spacer(),
          Text(
            val,
            style: TextStyle(
              color: col,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdvisoryBox(Color col) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: col.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: col.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.gpp_maybe, color: col, size: 20),
              const SizedBox(width: 10),
              Text(
                "AI RECOMMENDATION",
                style: TextStyle(color: col, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            widget.prediction.contains("FALL")
                ? "CRITICAL: Immediate attention required. SOS protocol standby."
                : "System indicates normal postural stability. No action required.",
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
