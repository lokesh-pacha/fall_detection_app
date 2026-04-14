// import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart';

// class ECGGraph extends StatelessWidget {
//  final List<double> eegBuffer;
//  final double height;

//  // Accept height so parent can control it
//  ECGGraph({required this.eegBuffer, this.height = 150});

//  @override
//  Widget build(BuildContext context) {
//    return SizedBox(
//      height: height, // fixed height
//      width: double.infinity,
//      child: Container(
//        decoration: BoxDecoration(
//          color: Colors.black, // black background
//          borderRadius: BorderRadius.circular(12),
//        ),
//        padding: EdgeInsets.all(8),
//        child: LineChart(
//          LineChartData(
//            backgroundColor: Colors.black,
//            gridData: FlGridData(
//              show: true,
//              drawVerticalLine: true,
//              horizontalInterval: 20,
//              verticalInterval: 5,
//              getDrawingHorizontalLine: (value) => FlLine(
//                color: Colors.grey.shade800,
//                strokeWidth: 1,
//              ),
//              getDrawingVerticalLine: (value) => FlLine(
//                color: Colors.grey.shade800,
//                strokeWidth: 1,
//              ),
//            ),
//            titlesData: FlTitlesData(show: false),
//            borderData: FlBorderData(show: false),
//            lineBarsData: [
//              LineChartBarData(
//                spots: eegBuffer
//                    .asMap()
//                    .entries
//                    .map((e) => FlSpot(e.key.toDouble(), e.value))
//                    .toList(),
//                isCurved: true,
//                color: Colors.green,
//                dotData: FlDotData(show: false),
//                belowBarData: BarAreaData(show: false),
//              ),
//            ],
//          ),
//        ),
//      ),
//    );
//  }
// }

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class ECGGraph extends StatelessWidget {
  final List<double> eegBuffer;
  final double height;

  ECGGraph({required this.eegBuffer, this.height = 150});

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
          maxY: 600, // adjust based on your EEG range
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
