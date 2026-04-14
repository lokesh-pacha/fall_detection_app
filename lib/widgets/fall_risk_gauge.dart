import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class FallRiskGauge extends StatelessWidget {
 final double riskPercent; // 0 to 100

 FallRiskGauge({required this.riskPercent});

 @override
 Widget build(BuildContext context) {
   Color getColor() {
     if (riskPercent < 30) return Colors.green;
     if (riskPercent < 60) return Colors.orange;
     return Colors.red;
   }

   return CircularPercentIndicator(
     radius: 100,
     lineWidth: 12,
     percent: riskPercent / 100,
     center: Text(
       "${riskPercent.toInt()}%",
       style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
     ),
     progressColor: getColor(),
     backgroundColor: Colors.grey.shade200,
     circularStrokeCap: CircularStrokeCap.round,
     animation: true,
     animationDuration: 1000,
   );
 }
}

