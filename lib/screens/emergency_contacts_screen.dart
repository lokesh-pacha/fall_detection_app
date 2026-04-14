import 'package:flutter/material.dart';

class EmergencyContactsScreen extends StatelessWidget {
 // Sample contacts
 final List<Map<String, String>> contacts = [
   {"name": "Mom", "phone": "+123456789"},
   {"name": "Dad", "phone": "+987654321"},
   {"name": "Doctor", "phone": "+1122334455"},
 ];

 @override
 Widget build(BuildContext context) {
   return Scaffold(
     appBar: AppBar(title: Text("Emergency Contacts")),
     backgroundColor: Colors.grey.shade100,
     body: ListView.builder(
       padding: EdgeInsets.all(12),
       itemCount: contacts.length,
       itemBuilder: (context, index) {
         var contact = contacts[index];
         return Card(
           shape:
           RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
           margin: EdgeInsets.symmetric(vertical: 6),
           child: ListTile(
             leading: CircleAvatar(
               backgroundColor: Colors.blueAccent,
               child: Text(contact["name"]![0],
                   style: TextStyle(color: Colors.white)),
             ),
             title: Text(contact["name"]!,
                 style: TextStyle(fontWeight: FontWeight.bold)),
             subtitle: Text(contact["phone"]!),
             trailing: Row(
               mainAxisSize: MainAxisSize.min,
               children: [
                 IconButton(
                   icon: Icon(Icons.call, color: Colors.green),
                   onPressed: () {
                     // Integrate call functionality later
                   },
                 ),
                 IconButton(
                   icon: Icon(Icons.edit, color: Colors.orange),
                   onPressed: () {
                     // Integrate edit contact functionality
                   },
                 ),
               ],
             ),
           ),
         );
       },
     ),
     floatingActionButton: FloatingActionButton(
       onPressed: () {
         // Integrate add new contact
       },
       child: Icon(Icons.add),
       backgroundColor: Colors.blueAccent,
     ),
   );
 }
}

