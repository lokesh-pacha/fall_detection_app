import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {

  static const String baseUrl = "http://10.70.204.89:5000"; // 🔥 your IP

  static Future<Map<String, dynamic>?> sendSensorData({
    required List<double> eeg,
    required List<double> emg,
    required List<double> ax,
    required List<double> ay,
    required List<double> az,
  }) async {

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/predict"),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "eeg": eeg,
          "emg": emg,
          "ax": ax,
          "ay": ay,
          "az": az,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("Error: ${response.body}");
        return null;
      }

    } catch (e) {
      print("API Error: $e");
      return null;
    }
  }
}