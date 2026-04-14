import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
 Widget _buildCard(String title, String value, IconData icon, Color color) {
   return Container(
     decoration: BoxDecoration(
       color: Colors.white,
       borderRadius: BorderRadius.circular(16),
       boxShadow: [
         BoxShadow(color: Colors.grey.shade300, blurRadius: 6),
       ],
     ),
     child: Padding(
       padding: EdgeInsets.all(12),
       child: Column(
         mainAxisAlignment: MainAxisAlignment.center,
         children: [
           Icon(icon, size: 30, color: color),
           SizedBox(height: 8),
           Text(title, style: TextStyle(fontSize: 13)),
           SizedBox(height: 5),
           Text(value,
               style: TextStyle(
                   fontSize: 18, fontWeight: FontWeight.bold)),
         ],
       ),
     ),
   );
 }

 @override
 Widget build(BuildContext context) {
   return Scaffold(
     backgroundColor: Colors.grey[100],
     body: SafeArea(
       child: SingleChildScrollView(  // <-- Makes the page scrollable
         padding: EdgeInsets.all(12),
         child: Column(
           children: [
             // Profile
             Row(
               children: [
                 CircleAvatar(radius: 25, backgroundColor: Colors.blue,
                 child: Icon(
                   Icons.person,
                   color: Colors.white,
                   size: 28,
                 ),
                 ),
                 SizedBox(width: 10),
                 Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Text("Chandra Sekhar",
                         style: TextStyle(
                             fontSize: 20, fontWeight: FontWeight.bold)),
                     Text("Healthy",
                         style: TextStyle(color: Colors.green)),
                   ],
                 ),
               ],
             ),

             SizedBox(height: 15),

             // Cards Grid
             GridView.count(
               physics: NeverScrollableScrollPhysics(), // grid itself does not scroll
               shrinkWrap: true,  // <-- important when inside SingleChildScrollView
               crossAxisCount: 2,
               crossAxisSpacing: 10,
               mainAxisSpacing: 10,
               childAspectRatio: 1.4,
               children: [
                 _buildCard("Brain", "75%", Icons.psychology, Colors.purple),
                 _buildCard("Muscle", "50%", Icons.fitness_center, Colors.orange),
                 _buildCard("Motion", "Stable", Icons.directions_walk, Colors.green),
                 _buildCard("Status", "Good", Icons.health_and_safety, Colors.teal),
               ],
             ),
           ],
         ),
       ),
     ),
   );
 }
}

