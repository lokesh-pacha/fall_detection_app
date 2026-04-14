import 'package:fall_detection_app/screens/ai_analysis_screen.dart';
import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'live_monitoring_screen.dart';
import 'weekly_report_screen.dart';
import 'devices_screen.dart';
import 'notifications_screen.dart';
import 'emergency_contacts_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // --- GLOBAL DATA STATE (Passed to children) ---
  List<double> globalEeg = [];
  List<double> globalEmg = [];
  List<double> globalAcc = [];
  String currentPrediction = "Waiting...";
  double currentScore = 0.0;
  double fallProbability = 0.0;

  // --- CALLBACK TO UPDATE DATA ---
  // This function will be called by DevicesScreen whenever new BLE data arrives
  void updateData({
    required List<double> eeg,
    required List<double> emg,
    required List<double> acc,
    required String prediction,
    required double score,
  }) {
    if (mounted) {
      setState(() {
        globalEeg = eeg;
        globalEmg = emg;
        globalAcc = acc;
        currentPrediction = prediction;
        currentScore = score;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // We define the screens inside the build method so they get fresh data on every setState
    final List<Widget> _screens = [
      DashboardScreen(),

      // Live Screen gets the 50-point buffers
      LiveMonitoringScreen(
        eegData: globalEeg,
        emgData: globalEmg,
        accData: globalAcc,
      ),

      // AI Screen gets the latest backend result
      AIAnalysisScreen(
        prediction: currentPrediction,
        score: currentScore,
        fallProbability: fallProbability,
      ),

      WeeklyReportScreen(),

      // Devices Screen gets the callback to send data back up to the parent
      DevicesScreen(onDataReceived: updateData),

      NotificationsScreen(),
      EmergencyContactsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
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
