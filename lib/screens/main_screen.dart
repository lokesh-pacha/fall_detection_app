import 'package:fall_detection_app/screens/ai_analysis_screen.dart';
import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'live_monitoring_screen.dart';
import 'weekly_report_screen.dart';
import 'devices_screen.dart';
import 'notifications_screen.dart';
import 'emergency_contacts_screen.dart';
import 'dart:async';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  Timer? _autoAnalysisTimer;

  // --- GLOBAL DATA STATE ---
  List<double> globalEeg = [];
  List<double> globalEmg = [];
  List<double> globalAcc = [];
  String currentPrediction = "Waiting...";
  double currentScore = 0.0;

  // --- NOTIFICATION STORAGE ---
  List<Map<String, dynamic>> globalNotifications = [];

  @override
  void dispose() {
    _autoAnalysisTimer?.cancel(); // <--- Cleanup to prevent memory leaks
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // --- 10-SECOND AUTO-HIT LOGIC ---
    _autoAnalysisTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (mounted) {
        setState(() {
          // This forces a rebuild of the AI screen every 10 seconds
          // effectively "refreshing" the analysis scan visuals.
          currentScore = currentScore;
        });
      }
    });
  }

  // --- LOGIC: ADD NEW ALERT ---
  void addAlert(String title, String type) {
    if (mounted) {
      setState(() {
        globalNotifications.insert(0, {
          "title": title,
          "time":
              "${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}",
          "type": type, // "FALL", "LEAN", or "SYSTEM"
        });
      });
    }
  }

  // --- CALLBACK: UPDATES DATA & CHECKS FOR ALERTS ---
  void updateData({
    required List<double> eeg,
    required List<double> emg,
    required List<double> acc,
    required String prediction,
    required double score,
    required double currentTilt, // Add this line
    required bool neuroAnomaly,
  }) {
    if (mounted) {
      setState(() {
        globalEeg = eeg;
        globalEmg = emg;
        globalAcc = acc;
        currentPrediction = prediction;
        currentScore = score;

        // --- AUTOMATIC NOTIFICATION LOGIC ---
        // We check the prediction string coming from DevicesScreen
        if (prediction == "FALL DETECTED!") {
          // Check to prevent spamming the same notification multiple times per second
          if (globalNotifications.isEmpty ||
              globalNotifications.first['title'] !=
                  "Emergency: Fall Detected!") {
            addAlert("Emergency: Fall Detected!", "FALL");
          }
        } else if (prediction == "Critical Lean Alert") {
          if (globalNotifications.isEmpty ||
              globalNotifications.first['title'] != "Warning: Unsafe Posture") {
            addAlert("Warning: Unsafe Posture", "LEAN");
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Screens are defined here so they refresh whenever updateData calls setState
    final List<Widget> _screens = [
      const DashboardScreen(),
      const LiveMonitoringScreen(),

      AIAnalysisScreen(
        // Adding ValueKey makes the screen "restart" its animation
        // every time the score or prediction changes significantly.
        key: ValueKey(currentPrediction + currentScore.toString()),
        prediction: currentPrediction,
        score: currentScore,
        fallProbability: currentPrediction == "FALL DETECTED!" ? 0.98 : 0.20,
      ),

      WeeklyReportScreen(),

      // --- UPDATE THIS LINE ---
      DevicesScreen(
        onDataReceived: updateData,
        onRunAnalysis: () {
          setState(() => _currentIndex = 2); // Switches to the AI Tab (Index 2)
        },
      ),

      NotificationsScreen(notifications: globalNotifications),
      const EmergencyContactsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(Icons.monitor_heart),
            label: "Live",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.analytics), label: "AI"),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: "Report"),
          BottomNavigationBarItem(icon: Icon(Icons.devices), label: "Devices"),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: "Alerts",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.call), label: "SOS"),
        ],
      ),
    );
  }
}
