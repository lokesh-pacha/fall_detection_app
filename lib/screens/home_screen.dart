import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../widgets/ecg_graph.dart';
import '../widgets/processor.dart';
import '../services/api_service.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ---------------- BUFFERS ----------------
  List<double> eegBuffer = [];
  List<double> emgBuffer = [];
  List<double> axBuffer = [];
  List<double> ayBuffer = [];
  List<double> azBuffer = [];

  String result = "Waiting...";

  // ---------------- INIT ----------------
  @override
  void initState() {
    super.initState();
  }

  // ---------------- PROCESS DATA ----------------

  void processData() async {
    var response = await ApiService.sendSensorData(
      eeg: eegBuffer,
      emg: emgBuffer,
      ax: axBuffer,
      ay: ayBuffer,
      az: azBuffer,
    );

    if (response != null) {
      setState(() {
        result =
            "${response['status']}\n"
            "α:${response['alpha'].toStringAsFixed(1)} "
            "β:${response['beta'].toStringAsFixed(1)} "
            "γ:${response['gamma'].toStringAsFixed(1)}";
      });
    }
  }

  // ---------------- BLE ALERT ----------------
  void sendBLEAlert() {
    print("🚨 BLE ALERT SENT");
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Fall Detection")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 📊 EEG GRAPH
          ECGGraph(eegBuffer: eegBuffer),

          SizedBox(height: 20),

          // 📟 STATUS
          Text(
            result,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              color: result.contains("ALERT")
                  ? Colors.red
                  : result.contains("RISK")
                  ? Colors.orange
                  : Colors.green,
            ),
          ),
        ],
      ),
    );
  }
}
