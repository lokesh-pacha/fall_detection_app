import 'package:fall_detection_app/screens/main_screen.dart';
import 'package:fall_detection_app/screens/dashboard_screen.dart';
import 'package:fall_detection_app/screens/home_screen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fall Detection App',
      home: MainScreen(),
    );
  }
}
