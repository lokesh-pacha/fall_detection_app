import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:fall_detection_app/screens/ai_analysis_screen.dart';
import 'package:fall_detection_app/screens/live_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import 'live_monitoring_screen.dart'; // Ensure this matches your filename

class DevicesScreen extends StatefulWidget {
  final Function({
    required List<double> eeg,
    required List<double> emg,
    required List<double> acc,
    required String prediction,
    required double score,
  })
  onDataReceived;

  const DevicesScreen({Key? key, required this.onDataReceived})
    : super(key: key);

  @override
  _DevicesScreenState createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  List<ScanResult> scanResults = [];
  bool isScanning = false;
  BluetoothDevice? connectedDevice;

  // --- Buffers for Live UI (Last 50 points) ---
  List<double> liveEeg = [];
  List<double> liveEmg = [];
  List<double> liveAcc = [];

  // --- Buffers for AI Backend (Accumulate 250 points) ---
  List<double> eegBuffer = [];
  List<double> emgBuffer = [];
  List<double> axBuffer = [];
  List<double> ayBuffer = [];
  List<double> azBuffer = [];

  String prediction = "Waiting...";
  double score = 0.0;
  double fallProbability = 0.0;

  late StreamSubscription<List<ScanResult>> scanSub;
  @override
  void initState() {
    super.initState();
    requestPermissions();
    Future.delayed(const Duration(milliseconds: 500), () {
      startScan();
    });
  }

  Future<void> requestPermissions() async {
    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();

    if (await Permission.locationWhenInUse.isDenied) {
      await Permission.locationWhenInUse.request();
    }
  }

  void startScan() async {
    setState(() {
      isScanning = true;
      scanResults.clear();
    });

    print("🔵 BLE Scan Started");

    await FlutterBluePlus.stopScan();

    // 🔥 LISTENER ONCE ONLY (SAFE)
    FlutterBluePlus.scanResults.listen((results) {
      for (var r in results) {
        print(
          "DEVICE => "
          "name=${r.device.platformName}, "
          "adv=${r.advertisementData.localName}, "
          "id=${r.device.remoteId}, "
          "rssi=${r.rssi}",
        );
      }

      if (mounted) {
        setState(() {
          scanResults = results;
        });
      }
    });

    await FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 8),
      androidUsesFineLocation: true,
      withServices: [], // IMPORTANT: no filter
    );

    await Future.delayed(const Duration(seconds: 8));

    await FlutterBluePlus.stopScan();

    setState(() {
      isScanning = false;
    });

    print("🛑 BLE Scan Finished");
  }

  Future<void> connectToDevice(BluetoothDevice device) async {
    try {
      await device.connect();
      setState(() {
        connectedDevice = device;
      });

      List<BluetoothService> services = await device.discoverServices();
      for (var service in services) {
        for (var characteristic in service.characteristics) {
          if (characteristic.properties.notify) {
            await characteristic.setNotifyValue(true);
            characteristic.value.listen((data) => _handleIncomingData(data));
          }
        }
      }
    } catch (e) {
      print("Connection error: $e");
    }
  }

  String buffer = "";
  void _handleIncomingData(List<int> data) {
    if (data.isEmpty) return;
    try {
      // String decoded = String.fromCharCodes(data);
      // String decoded = utf8.decode(data);
      // List<String> values = decoded.split(',');
      buffer += utf8.decode(data);

      if (!buffer.contains('\n')) return;

      // Full packet received
      String fullData = buffer.trim();
      buffer = "";

      List<String> values = fullData.split(',');

      if (values.length < 5) return;

      double eeg = double.parse(values[0]);
      double emg = double.parse(values[1]);
      double ax = double.parse(values[2]);
      double ay = double.parse(values[3]);
      double az = double.parse(values[4]);
      double magnitude = sqrt(ax * ax + ay * ay + az * az);

      setState(() {
        // 1. Update Live Data Lists
        LiveData.eeg.add(eeg);
        LiveData.emg.add(emg);
        LiveData.acc.add(magnitude);

        if (LiveData.eeg.length > 100) LiveData.eeg.removeAt(0);
        if (LiveData.emg.length > 100) LiveData.emg.removeAt(0);
        if (LiveData.acc.length > 100) LiveData.acc.removeAt(0);

        // 2. Accumulate for AI Processing
        eegBuffer.add(eeg);
        emgBuffer.add(emg);
        axBuffer.add(ax);
        ayBuffer.add(ay);
        azBuffer.add(az);
      });

      // 3. Every 250 samples, hit the backend
      if (eegBuffer.length >= 250) {
        _sendToBackend(
          List.from(eegBuffer),
          List.from(emgBuffer),
          List.from(axBuffer),
          List.from(ayBuffer),
          List.from(azBuffer),
        );
        eegBuffer.clear();
        emgBuffer.clear();
        axBuffer.clear();
        ayBuffer.clear();
        azBuffer.clear();
      }
    } catch (e) {
      print("Parsing Error: $e");
    }
  }

  // // Inside your _DevicesScreenState
  // Future<void> _sendToBackend(
  //   List<double> eeg,
  //   List<double> emg,
  //   List<double> ax,
  //   List<double> ay,
  //   List<double> az,
  // ) async {
  //   try {
  //     final url = Uri.parse("http://10.70.204.89:5000/predict");

  //     // 1. Send the POST request
  //     final response = await http.post(
  //       url,
  //       headers: {"Content-Type": "application/json"},
  //       // body: jsonEncode({
  //       //   "eeg": eeg,
  //       //   "emg": emg,
  //       //   "ax": ax,
  //       //   "ay": ay,
  //       //   "az": az,
  //       // }),
  //       body: jsonEncode({
  //         "eeg_signal": eeg,
  //         "emg_signal": emg,
  //         "ax": ax,
  //         "ay": ay,
  //         "az": az,
  //       }),
  //     );

  //     // 2. Decode the response body
  //     final result = jsonDecode(response.body);

  //     // 3. Extract and cast data safely
  //     String currentPrediction = result["status"] ?? "UNKNOWN";
  //     // We use (result["risk_percent"] as num).toDouble() to handle both int and double from JSON
  //     double currentScore = (result["probability"] as num).toDouble();

  //     double fallProbability;

  //     if (currentPrediction.contains("ALERT")) {
  //       fallProbability = 0.85 + (currentScore / 200);
  //     } else if (currentPrediction.contains("RISK")) {
  //       fallProbability = 0.40 + (currentScore / 300);
  //     } else {
  //       fallProbability = 0.05;
  //     }

  //     if (fallProbability > 1.0) fallProbability = 1.0;

  //     // setState(() {
  //     //   prediction = currentPrediction;
  //     //   score = currentScore;
  //     //   this.fallProbability = fallProbability;
  //     // });

  //     // 4. Update the local UI state
  //     if (mounted) {
  //       setState(() {
  //         prediction = currentPrediction;
  //         score = currentScore;
  //         this.fallProbability = fallProbability;
  //       });

  //       // 5. Update the parent (MainScreen) if you are using the callback
  //       // widget.onDataReceived(
  //       //   eeg: liveEeg,
  //       //   emg: liveEmg,
  //       //   acc: liveAcc,
  //       //   prediction: currentPrediction,
  //       //   score: currentScore,
  //       // );
  //       widget.onDataReceived(
  //         eeg: LiveData.eeg,
  //         emg: LiveData.emg,
  //         acc: LiveData.acc,
  //         prediction: currentPrediction,
  //         score: currentScore,
  //       );
  //     }

  //     // double fallProbability;

  //     // if (currentPrediction.contains("ALERT")) {
  //     //   fallProbability = 0.85 + (currentScore / 200);
  //     // } else if (currentPrediction.contains("RISK")) {
  //     //   fallProbability = 0.40 + (currentScore / 300);
  //     // } else {
  //     //   fallProbability = 0.05;
  //     // }

  //     // if (fallProbability > 1.0) fallProbability = 1.0;

  //     // 6. Navigate only if high risk is detected
  //     if (currentPrediction.contains("ALERT")) {
  //       Navigator.push(
  //         context,
  //         MaterialPageRoute(
  //           builder: (context) => AIAnalysisScreen(
  //             prediction: currentPrediction, // Named parameter
  //             score: currentScore, // Named parameter
  //             fallProbability: fallProbability,
  //           ),
  //         ),
  //       );
  //     }

  //     print("🌐 Backend response: ${response.body}");
  //   } catch (e) {
  //     print("❌ Backend Error: $e");
  //   }
  // }
  bool isAlertShown = false;
  Future<void> _sendToBackend(
    List<double> eeg,
    List<double> emg,
    List<double> ax,
    List<double> ay,
    List<double> az,
  ) async {
    try {
      final url = Uri.parse("http://10.70.204.89:5000/predict");

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "eeg_signal": eeg,
          "emg_signal": emg,
          "ax": ax,
          "ay": ay,
          "az": az,
        }),
      );

      final result = jsonDecode(response.body);

      String currentPrediction = result["status"] ?? "UNKNOWN";
      double currentScore = (result["probability"] as num).toDouble();

      double fallProbability;

      if (currentPrediction.contains("ALERT")) {
        fallProbability = 0.85 + (currentScore / 200);
      } else if (currentPrediction.contains("RISK")) {
        fallProbability = 0.40 + (currentScore / 300);
      } else {
        fallProbability = 0.05;
      }

      if (fallProbability > 1.0) fallProbability = 1.0;

      if (mounted) {
        setState(() {
          prediction = currentPrediction;
          score = currentScore;
          this.fallProbability = fallProbability;
        });

        widget.onDataReceived(
          eeg: LiveData.eeg,
          emg: LiveData.emg,
          acc: LiveData.acc,
          prediction: currentPrediction,
          score: currentScore,
        );
      }

      if (currentPrediction.contains("ALERT") && !isAlertShown) {
        isAlertShown = true;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AIAnalysisScreen(
              prediction: currentPrediction,
              score: currentScore,
              fallProbability: fallProbability,
            ),
          ),
        );
      }

      print("🌐 Backend response: ${response.body}");
    } catch (e) {
      print("❌ Backend Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Neuro-Fall Hub")),
      body: Column(
        children: [
          _buildConnectionHeader(),
          _buildStatusCard(),

          // Navigation to Live Graphs
          if (connectedDevice != null)
            ListTile(
              tileColor: Colors.blue.shade50,
              leading: Icon(Icons.show_chart),
              title: Text("View Live Sensor Graphs"),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => LiveMonitoringScreen(
                    eegData: liveEeg,
                    emgData: liveEmg,
                    accData: liveAcc,
                  ),
                ),
              ),
            ),

          Expanded(child: _buildDeviceList()),
        ],
      ),
    );
  }

  Widget _buildConnectionHeader() {
    if (connectedDevice == null) return SizedBox.shrink();
    return Container(
      padding: EdgeInsets.all(12),
      color: Colors.green.shade50,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("Active: ${connectedDevice!.platformName}"),
          TextButton(
            onPressed: () => connectedDevice!.disconnect(),
            child: Text("Disconnect"),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    if (prediction == "Waiting...") return SizedBox.shrink();
    return Card(
      margin: EdgeInsets.all(10),
      color: prediction.contains("SAFE")
          ? Colors.green.shade100
          : Colors.red.shade100,
      child: ListTile(
        title: Text(
          "AI Status: $prediction",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text("Risk Score: ${score.toStringAsFixed(1)}%"),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AIAnalysisScreen(
              prediction: prediction,
              score: score,
              fallProbability: fallProbability,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceList() {
    if (scanResults.isEmpty) {
      return const Center(child: Text("No devices found. Try scanning again."));
    }

    return ListView.builder(
      itemCount: scanResults.length,
      itemBuilder: (context, i) {
        final r = scanResults[i];

        return ListTile(
          title: Text(
            r.device.platformName.isNotEmpty
                ? r.device.platformName
                : "UNKNOWN DEVICE",
          ),
          subtitle: Text(
            "ID: ${r.device.remoteId}\n"
            "RSSI: ${r.rssi}\n"
            "ADV NAME: ${r.advertisementData.localName}",
          ),
          trailing: ElevatedButton(
            onPressed: () => connectToDevice(r.device),
            child: Text("Connect"),
          ),
        );
      },
    );
  }
}
