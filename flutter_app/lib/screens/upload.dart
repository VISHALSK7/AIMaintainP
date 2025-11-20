import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

class UploadScreen extends StatefulWidget {
  const UploadScreen({Key? key}) : super(key: key);

  @override
  _UploadScreenState createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  String status = "No file selected";

  final String baseUrl = "http://10.0.2.2:5000"; // backend

  // ----------------------------------------------------
  // 1. Pick CSV and upload
  // ----------------------------------------------------
  Future<void> pickAndUpload() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );

    if (result == null) {
      setState(() => status = "No file selected");
      return;
    }

    File csvFile = File(result.files.single.path!);

    setState(() => status = "Uploading...");

    await uploadCsv(csvFile);
  }

  // ----------------------------------------------------
  // 2. Upload CSV to backend
  // ----------------------------------------------------
  Future<void> uploadCsv(File csvFile) async {
    final uri = Uri.parse("$baseUrl/api/upload");

    final request = http.MultipartRequest("POST", uri);
    request.files.add(await http.MultipartFile.fromPath('file', csvFile.path));

    final response = await request.send();

    if (response.statusCode == 200) {
      final body = await response.stream.bytesToString();
      final result = jsonDecode(body);

      // EXTRACT unique filename sent by backend
      String fileName = result["report_filename"];

      // Build the downloadable URL
      String downloadUrl = "$baseUrl/api/download_report?file=$fileName";

      setState(() {
        status = """
Upload Successful!

Download Report:
$downloadUrl
""";
      });
    } else {
      setState(() =>
          status = "Upload failed: ${response.statusCode}\nTry again.");
    }
  }

  // ----------------------------------------------------
  // UI
  // ----------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Upload Logs")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(status, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: pickAndUpload,
                child: const Text("Pick CSV & Upload"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
