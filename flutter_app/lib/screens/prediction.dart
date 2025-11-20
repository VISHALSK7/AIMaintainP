import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'live_chart.dart';

class PredictionScreen extends StatefulWidget {
  const PredictionScreen({Key? key}) : super(key: key);

  @override
  _PredictionScreenState createState() => _PredictionScreenState();
}

class _PredictionScreenState extends State<PredictionScreen> {
  String health = "--";
  bool loading = false;

  Future<void> getPrediction() async {
    setState(() { loading = true; });
    try {
      var res = await http.get(Uri.parse("http://10.0.2.2:5000/predict"));
      if (res.statusCode == 200) {
        var j = jsonDecode(res.body);
        setState(() { health = j['health'].toString(); });
      } else {
        setState(() { health = "Error"; });
      }
    } catch (e) {
      setState(() { health = "Error"; });
    } finally {
      setState(() { loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Prediction")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const SizedBox(height:12),
            ElevatedButton(onPressed: getPrediction, child: const Text("Get Health Score")),
            const SizedBox(height:18),
            if (loading) const CircularProgressIndicator(),
            if (!loading)
              Column(
                children: [
                  const Text("Health Score", style: TextStyle(fontSize:18)),
                  const SizedBox(height:6),
                  Text(health, style: const TextStyle(fontSize:36, fontWeight: FontWeight.bold)),
                  const SizedBox(height:12),
                  AnimatedTextKit(
                    animatedTexts: [
                      TypewriterAnimatedText('Tip: Upload fresh CSV after each shift', speed: Duration(milliseconds:60)),
                    ],
                  ),
                ],
              ),
            const SizedBox(height:24),
            const Text("Live Metrics (placeholder)"),
            Expanded(child: LiveChartWidget()),
          ],
        ),
      ),
    );
  }
}
