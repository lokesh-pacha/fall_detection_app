import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:fall_detection_app/screens/ai_analysis_screen.dart';
import 'package:fall_detection_app/screens/live_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'live_monitoring_screen.dart';
import 'package:fftea/fftea.dart';

class DevicesScreen extends StatefulWidget {
  final Function({
    required List<double> eeg,
    required List<double> emg,
    required List<double> acc,
    required String prediction,
    required double score,
    required double currentTilt, // Add this line
    required bool neuroAnomaly,
  })
  onDataReceived;

  final VoidCallback onRunAnalysis;

  const DevicesScreen({
    Key? key,
    required this.onDataReceived,
    required this.onRunAnalysis,
  }) : super(key: key);

  @override
  _DevicesScreenState createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  String? lastDeviceId;
  List<ScanResult> scanResults = [];
  bool isScanning = false;
  BluetoothDevice? connectedDevice;

  // --- Buffers for UI ---
  List<double> liveEeg = [];
  List<double> liveEmg = [];
  List<double> liveAcc = [];

  String prediction = "Stable";
  double score = 0.0;
  double tiltAngle = 0.0;
  bool isAlertShown = false;

  @override
  void initState() {
    super.initState();
    requestPermissions();
    FlutterBluePlus.scanResults.listen((results) {
      if (mounted) setState(() => scanResults = results);
    });
    startScan();
  }

  Future<void> requestPermissions() async {
    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();
  }

  void startScan() async {
    setState(() {
      isScanning = true;
      scanResults.clear();
    });
    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));
    setState(() => isScanning = false);
  }

  Future<void> connectToDevice(BluetoothDevice device) async {
    try {
      await device.connect();
      setState(() => connectedDevice = device);
      List<BluetoothService> services = await device.discoverServices();

      for (var s in services) {
        for (var c in s.characteristics) {
          if (c.properties.notify) {
            await c.setNotifyValue(true);

            // ✅ FIX 1: Use lastValueStream (or onValueReceived depending on your FBP version)
            // This ensures Flutter reliably catches every change from the ESP32
            c.lastValueStream.listen((data) {
              _processDataLocally(data);
            });
          }
        }
      }
    } catch (e) {
      print("Connection Error: $e");
    }
  }

  // Ensure you have this at the top of your file:
  // import 'package:fftea/fftea.dart';

  void _processDataLocally(List<int> data) {
    if (data.isEmpty) return;

    // 1. Decode the raw BLE packet
    String packet = utf8.decode(data, allowMalformed: true).trim();
    List<String> values = packet.split(',');

    // Expecting: [EEG, EMG, Ax, Ay, Az]
    if (values.length >= 5) {
      try {
        double eeg = double.parse(values[0]);
        double emg = double.parse(values[1]);
        double ax = double.parse(values[2]);
        double ay = double.parse(values[3]);
        double az = double.parse(values[4]);

        // --- PHASE 1: ADVANCED MOTION PROCESSING ---

        // Calculate Magnitude (Total G-force)
        double mag = sqrt(ax * ax + ay * ay + az * az);

        // Calculate Tilt Angle (Posture)
        // Standard formula to find angle relative to the vertical (Z) axis
        double calculatedTilt = acos(az / mag) * (180 / pi);

        // Calculate Sway (Isolate movement from gravity)
        double sway = (mag - 9.8).abs();

        // --- PHASE 2: EEG BAND EXTRACTION (NON-ML) ---

        String status = "Stable";
        Color statusColor = Colors.green;

        // Add new sample to buffer for FFT
        liveEeg.add(eeg);
        if (liveEeg.length > 32) liveEeg.removeAt(0);

        // Perform FFT if we have a full buffer (power of 2)
        if (liveEeg.length == 32) {
          final fft = FFT(32);
          final freqData = fft.realFft(liveEeg);
          final magnitudes = freqData.magnitudes();

          // Band Power Calculation (Indices approximate for ~100Hz sampling)
          double alphaPower =
              magnitudes[3] + magnitudes[4]; // ~8-12Hz (Relaxed)
          double betaPower =
              magnitudes[5] + magnitudes[6]; // ~12-25Hz (Active/Anxious)

          // Logic: High Beta + High Tilt = Neurological Instability
          if (betaPower > alphaPower * 1.5 && calculatedTilt > 30.0) {
            status = "High Instability Risk";
            statusColor = Colors.orange;
          }
        }

        // --- FALL DETECTION LOGIC ---

        if (mag > 25.0) {
          // Impact threshold
          status = "FALL DETECTED!";
          statusColor = Colors.red;
        } else if (calculatedTilt > 60.0) {
          // Critical Posture threshold from your doc
          status = "Critical Lean Alert";
          statusColor = Colors.red;
        }

        // --- UI & GLOBAL STATE UPDATE ---

        setState(() {
          tiltAngle = calculatedTilt;
          prediction = status;

          // Update lists for the Live Graphs
          liveEmg.add(emg);
          liveAcc.add(sway); // We plot SWAY so the line isn't a flat 9.8

          if (liveEmg.length > 50) liveEmg.removeAt(0);
          if (liveAcc.length > 50) liveAcc.removeAt(0);

          // Sync to Global LiveData
          LiveData.eeg = List.from(liveEeg);
          LiveData.emg = List.from(liveEmg);
          LiveData.acc = List.from(liveAcc);
        });
        // Inside your BLE data processing logic in DevicesScreen.dart
        // Inside your BLE listening logic in DevicesScreen
        widget.onDataReceived(
          eeg: LiveData.eeg, // Use the global lists directly
          emg: LiveData.emg, // This fixes the 'emgBuffer undefined' error
          acc: LiveData.acc,
          prediction: prediction,
          score: score,
          currentTilt:
              tiltAngle, // Make sure 'double tiltAngle' is defined above this call
          neuroAnomaly: prediction.contains("Risk"),
        );

        // --- SAFETY TRIGGER FEEDBACK ---

        if (status != "Stable") {
          // Send 'A' for Alert or 'F' for Fall to the ESP32 via BLE
          // This triggers the DF Mini Player voice alert
          _sendAlertToHardware(status == "FALL DETECTED!" ? "F" : "A");

          if (status == "FALL DETECTED!" && !isAlertShown) {
            isAlertShown = true;
            _navigateToAlert();
          }
        } else {
          isAlertShown = false;
        }
      } catch (e) {
        print("Processing Error: $e");
      }
    }
  }

  // Helper function to write back to the ESP32
  void _sendAlertToHardware(String command) async {
    if (connectedDevice == null) return;
    try {
      List<BluetoothService> services = await connectedDevice!
          .discoverServices();
      for (var s in services) {
        for (var c in s.characteristics) {
          if (c.properties.write) {
            await c.write(utf8.encode(command));
            return; // Message sent
          }
        }
      }
    } catch (e) {
      print("BLE Write Error: $e");
    }
  }

  void _navigateToAlert() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AIAnalysisScreen(
          prediction: prediction,
          score: prediction == "Stable" ? 10.0 : 85.0,
          fallProbability: prediction == "FALL DETECTED!" ? 0.98 : 0.20,
          // REMOVED: currentTilt (The screen now gets this from LiveData)
          // REMOVED: neuroAnomaly (The screen now calculates this from score)
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Neuro-Fall Hub")),
      body: Column(
        children: [
          _buildStatusHeader(),

          // Buttons Row
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: startScan,
                  icon: Icon(isScanning ? Icons.sync : Icons.search),
                  label: Text(isScanning ? "Scanning..." : "Scan"),
                ),
                ElevatedButton.icon(
                  onPressed: widget.onRunAnalysis,
                  icon: const Icon(Icons.analytics),
                  label: const Text("Run Analysis"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[50],
                  ),
                ),
              ],
            ),
          ),

          if (connectedDevice != null)
            ListTile(
              tileColor: Colors.blue[50],
              leading: const Icon(Icons.show_chart, color: Colors.blue),
              title: const Text("View Live Graphs"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LiveMonitoringScreen(),
                ),
              ),
            ),

          Expanded(child: _buildDeviceList()),
        ],
      ),
    );
  }

  Widget _buildStatusHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      // Use a width of double.infinity to make it span the screen
      width: double.infinity,
      color: prediction.contains("FALL") ? Colors.red[100] : Colors.green[100],
      child: Column(
        children: [
          Text(
            "Status: $prediction",
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          // Tilt Text removed from here as requested
        ],
      ),
    );
  }

  Widget _buildDeviceList() {
    return ListView.builder(
      itemCount: scanResults.length,
      itemBuilder: (c, i) => ListTile(
        title: Text(scanResults[i].device.platformName),
        trailing: ElevatedButton(
          onPressed: () => connectToDevice(scanResults[i].device),
          child: const Text("Connect"),
        ),
      ),
    );
  }
}
