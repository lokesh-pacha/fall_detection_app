import 'package:flutter/material.dart';
import 'main_screen.dart';

class LoginScreen extends StatelessWidget {
 @override
 Widget build(BuildContext context) {
   return Scaffold(
     backgroundColor: Colors.blue.shade50, // light medical background
     body: Center(
       child: SingleChildScrollView(
         child: Padding(
           padding: EdgeInsets.all(20),
           child: Column(
             children: [
               // 🔷 App Title
               Text(
                 "Fall Detection",
                 style: TextStyle(
                   fontSize: 28,
                   fontWeight: FontWeight.bold,
                   color: Colors.blueAccent,
                 ),
               ),
               SizedBox(height: 30 ),

               // 🔷 Card Box
               Container(
                 padding: EdgeInsets.all(16),
                 decoration: BoxDecoration(
                   color: Colors.white,
                   borderRadius: BorderRadius.circular(20),
                   boxShadow: [
                     BoxShadow(
                       color: Colors.grey.shade300,
                       blurRadius: 10,
                       offset: Offset(0, 5),
                     )
                   ],
                 ),
                 child: Column(
                   children: [
                     // Username
                     TextField(
                       decoration: InputDecoration(
                         labelText: "Username",
                         prefixIcon: Icon(Icons.person),
                         border: OutlineInputBorder(
                           borderRadius: BorderRadius.circular(12),
                         ),
                       ),
                     ),
                     SizedBox(height: 15),

                     // Email
                     TextField(
                       decoration: InputDecoration(
                         labelText: "Email",
                         prefixIcon: Icon(Icons.email),
                         border: OutlineInputBorder(
                           borderRadius: BorderRadius.circular(12),
                         ),
                       ),
                     ),
                     SizedBox(height: 15),

                     // Password
                     TextField(
                       obscureText: true,
                       decoration: InputDecoration(
                         labelText: "Password",
                         prefixIcon: Icon(Icons.lock),
                         border: OutlineInputBorder(
                           borderRadius: BorderRadius.circular(12),
                         ),
                       ),
                     ),
                     SizedBox(height: 20),

                     // Login Button
                     SizedBox(
                       width: double.infinity,
                       child: ElevatedButton(
                         style: ElevatedButton.styleFrom(
                           padding: EdgeInsets.symmetric(vertical: 15),
                           backgroundColor: Colors.green,
                           shape: RoundedRectangleBorder(
                             borderRadius: BorderRadius.circular(12),
                           ),
                         ),
                         onPressed: () {
                           Navigator.push(
                             context,
                             MaterialPageRoute(
                                 builder: (context) => MainScreen()),
                           );
                         },
                         child: Text(
                           "Login",
                           style: TextStyle(fontSize: 16,color: Colors.black),
                         ),
                       ),
                     ),
                   ],
                 ),
               ),

               SizedBox(height: 20),

               // 🔷 Footer Text
               Text(
                 "Stay Safe • Stay Healthy",
                 style: TextStyle(color: Colors.black),
               )
             ],
           ),
         ),
       ),
     ),
   );
 }
}

