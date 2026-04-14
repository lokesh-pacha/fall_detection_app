import 'package:flutter/material.dart';

class WeeklyReportScreen extends StatelessWidget {
 // Sample data for each day
 final Map<String, List<Map<String, String>>> weeklyData = {
   "Monday": [
     {"Time": "08:00 AM", "Risk": "Low"},
     {"Time": "12:30 PM", "Risk": "Moderate"},
     {"Time": "05:45 PM", "Risk": "High"},
   ],
   "Tuesday": [
     {"Time": "09:15 AM", "Risk": "Normal"},
     {"Time": "01:00 PM", "Risk": "Low"},
     {"Time": "06:30 PM", "Risk": "Moderate"},
   ],
   "Wednesday": [
     {"Time": "07:45 AM", "Risk": "Moderate"},
     {"Time": "02:15 PM", "Risk": "High"},
     {"Time": "08:00 PM", "Risk": "Low"},
   ],
   "Thursday": [
     {"Time": "08:30 AM", "Risk": "Normal"},
     {"Time": "12:00 PM", "Risk": "Moderate"},
     {"Time": "05:00 PM", "Risk": "Low"},
   ],
   "Friday": [
     {"Time": "09:00 AM", "Risk": "Moderate"},
     {"Time": "01:30 PM", "Risk": "High"},
     {"Time": "06:00 PM", "Risk": "Normal"},
   ],
   "Saturday": [
     {"Time": "10:00 AM", "Risk": "Low"},
     {"Time": "03:00 PM", "Risk": "Moderate"},
     {"Time": "07:30 PM", "Risk": "Normal"},
   ],
   "Sunday": [
     {"Time": "08:15 AM", "Risk": "Low"},
     {"Time": "01:45 PM", "Risk": "Low"},
     {"Time": "06:45 PM", "Risk": "Moderate"},
   ],
 };

 Color _getRiskColor(String risk) {
   switch (risk) {
     case "High":
       return Colors.red;
     case "Moderate":
       return Colors.orange;
     case "Low":
       return Colors.green;
     case "Normal":
       return Colors.blue;
     default:
       return Colors.grey;
   }
 }

 @override
 Widget build(BuildContext context) {
   return Scaffold(
     appBar: AppBar(
       title: Text("Weekly Report"),
       backgroundColor: Colors.blueAccent,
     ),
     backgroundColor: Colors.grey.shade100,
     body: ListView(
       padding: EdgeInsets.all(12),
       children: weeklyData.entries.map((entry) {
         String day = entry.key;
         List<Map<String, String>> dailyRecords = entry.value;

         return Card(
           shape:
           RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
           margin: EdgeInsets.symmetric(vertical: 6),
           child: ExpansionTile(
             title: Text(
               day,
               style: TextStyle(
                   fontSize: 16,
                   fontWeight: FontWeight.bold,
                   color: Colors.blueGrey),
             ),
             children: dailyRecords.map((record) {
               return ListTile(
                 leading: Icon(Icons.access_time,
                     color: _getRiskColor(record["Risk"]!)),
                 title: Text(record["Time"]!),
                 trailing: Text(
                   record["Risk"]!,
                   style: TextStyle(
                       fontWeight: FontWeight.bold,
                       color: _getRiskColor(record["Risk"]!)),
                 ),
               );
             }).toList(),
           ),
         );
       }).toList(),
     ),
   );
 }
}

