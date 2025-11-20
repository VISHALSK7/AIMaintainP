import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ReportScreen extends StatefulWidget {
  const ReportScreen({Key? key}) : super(key: key);

  @override
  _ReportScreenState createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  String status = "";

  Future<void> generateReport() async {
    setState(() { status = "Generating..."; });
    try {
      final res = await http.get(Uri.parse("http://10.0.2.2:5000/report"));
      if (res.statusCode == 200) {
        setState(() { status = "Report generated. Check backend /reports/ or download via endpoint."; });
      } else {
        setState(() { status = "Failed to generate report: ${res.statusCode}"; });
      }
    } catch (e) {
      setState(() { status = "Error: $e"; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Reports")),
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          ElevatedButton(onPressed: generateReport, child: const Text("Generate Shift Report")),
          const SizedBox(height:12),
          Text(status)
        ]),
      ),
    );
  }
}
