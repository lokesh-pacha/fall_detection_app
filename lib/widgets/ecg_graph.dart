import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class ECGGraph extends StatelessWidget {
  final List<double> eegBuffer;
  final double height;
  final double maxY;

  const ECGGraph({
    Key? key,
    required this.eegBuffer,
    this.height = 180,
    this.maxY = 100.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6)],
      ),
      padding: const EdgeInsets.all(10),
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: maxY, // adjust based on your EEG range
          // ---------------- GRID ----------------
          gridData: FlGridData(
            show: true,
            drawVerticalLine: true,
            horizontalInterval: 50,
            verticalInterval: 10,
            getDrawingHorizontalLine: (value) =>
                FlLine(color: Colors.green.withOpacity(0.1), strokeWidth: 1),
            getDrawingVerticalLine: (value) =>
                FlLine(color: Colors.green.withOpacity(0.1), strokeWidth: 1),
          ),

          // ---------------- AXIS ----------------
          titlesData: FlTitlesData(
            show: true,
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: TextStyle(color: Colors.green, fontSize: 10),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),

          borderData: FlBorderData(
            show: true,
            border: Border.all(color: Colors.green.withOpacity(0.3)),
          ),

          // ---------------- LINE ----------------
          lineBarsData: [
            LineChartBarData(
              spots: eegBuffer
                  .asMap()
                  .entries
                  .map((e) => FlSpot(e.key.toDouble(), e.value))
                  .toList(),

              isCurved: true,
              curveSmoothness: 0.2,

              color: Colors.greenAccent,
              barWidth: 2,

              dotData: FlDotData(show: false),

              belowBarData: BarAreaData(
                show: true,
                color: Colors.greenAccent.withOpacity(0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
