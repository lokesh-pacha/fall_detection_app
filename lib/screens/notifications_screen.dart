import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
 // Sample notifications data
 final List<Map<String, String>> notifications = [
   {"title": "High heart rate detected", "time": "Today, 10:30 AM", "type": "alert"},
   {"title": "Motion unstable", "time": "Today, 11:00 AM", "type": "warning"},
   {"title": "Muscle activity high", "time": "Yesterday, 08:45 PM", "type": "info"},
 ];

 Icon _getIcon(String type) {
   switch (type) {
     case "alert":
       return Icon(Icons.warning, color: Colors.red);
     case "warning":
       return Icon(Icons.info, color: Colors.orange);
     default:
       return Icon(Icons.notifications, color: Colors.blue);
   }
 }

 @override
 Widget build(BuildContext context) {
   return Scaffold(
     appBar: AppBar(title: Text("Notifications")),
     backgroundColor: Colors.grey.shade100,
     body: ListView.builder(
       padding: EdgeInsets.all(12),
       itemCount: notifications.length,
       itemBuilder: (context, index) {
         var notif = notifications[index];
         return Card(
           shape:
           RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
           margin: EdgeInsets.symmetric(vertical: 6),
           child: ListTile(
             leading: _getIcon(notif["type"]!),
             title: Text(notif["title"]!,
                 style: TextStyle(fontWeight: FontWeight.bold)),
             subtitle: Text(notif["time"]!),
             trailing: Icon(Icons.arrow_forward_ios, size: 18),
             onTap: () {
               // Optional: Navigate to notification details
             },
           ),
         );
       },
     ),
   );
 }
}

