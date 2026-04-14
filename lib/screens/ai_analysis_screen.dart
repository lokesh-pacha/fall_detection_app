import 'package:flutter/material.dart';
import '../widgets/fall_risk_gauge.dart';

class AIAnalysisScreen extends StatelessWidget {
  final String prediction; // SAFE, RISK, or ALERT
  final double score; // The risk_percent from backend
  final double fallProbability;

  // Constructor updated for compatibility
  AIAnalysisScreen({
    Key? key,
    required this.prediction,
    required this.score,
    required this.fallProbability,
  }) : super(key: key);

  Color _getThemeColor() {
    if (prediction.contains("ALERT")) return Colors.red;
    if (prediction.contains("RISK")) return Colors.orange;
    return Colors.green;
  }

  String _getHeadline() {
    if (prediction.contains("ALERT")) return "High Risk - Immediate Attention!";
    if (prediction.contains("RISK")) return "Moderate Risk Detected";
    return "System Status: Nominal";
  }

  @override
  Widget build(BuildContext context) {
    final Color themeColor = _getThemeColor();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("AI Neural Analysis"),
        backgroundColor: themeColor,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
              decoration: BoxDecoration(
                color: themeColor,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
              ),
              child: Column(
                children: [
                  FallRiskGauge(riskPercent: score),
                  const SizedBox(height: 15),
                  Text(
                    "Fall Probability: ${(fallProbability * 100).toStringAsFixed(1)}%",
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildFactorTile(
                    "Brain Activity",
                    prediction.contains("ALERT") ? "Abnormal" : "Normal",
                    prediction.contains("ALERT") ? Colors.red : Colors.green,
                    Icons.psychology,
                  ),
                  _buildFactorTile(
                    "Muscle Activity",
                    prediction.contains("RISK") || prediction.contains("ALERT")
                        ? "High Tension"
                        : "Normal",
                    prediction.contains("RISK") ? Colors.orange : Colors.green,
                    Icons.fitness_center,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Summary: ${_getHeadline()}",
                    style: TextStyle(
                      color: themeColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFactorTile(
    String title,
    String status,
    Color color,
    IconData icon,
  ) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title),
      trailing: Text(
        status,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}
