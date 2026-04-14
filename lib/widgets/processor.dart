import 'dart:math';

class SignalProcessor {
 static Map<String, dynamic> process(
     List<double> eeg,
     List<double> emg,
     List<double> ax,
     List<double> ay,
     List<double> az) {

   // ---------------- EEG ----------------
   double alpha = _mean(eeg);
   double beta = alpha * 1.2;
   double gamma = alpha * 0.8;

   // ---------------- EMG ----------------
   double emgFeature = _rms(emg);

   // ---------------- Tilt ----------------
   double tiltX = _mean(ax);
   double tiltY = _mean(ay);

   // simple tilt magnitude
   double tilt = sqrt(tiltX * tiltX + tiltY * tiltY);

   // ---------------- Decision ----------------
   String status;

   if (gamma > 600 || emgFeature > 70) {
     status = "ALERT 🚨";
   } else if (beta > 400) {
     status = "RISK ⚠️";
   } else {
     status = "SAFE ✅";
   }

   return {
     "status": status,
     "alpha": alpha,
     "beta": beta,
     "gamma": gamma,
     "emg": emgFeature,
     "tilt": tilt
   };
 }

 static double _mean(List<double> data) {
   return data.reduce((a, b) => a + b) / data.length;
 }

 static double _rms(List<double> data) {
   double sum = data.map((x) => x * x).reduce((a, b) => a + b);
   return sqrt(sum / data.length);
 }

}

