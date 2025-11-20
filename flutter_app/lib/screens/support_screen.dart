import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';

class SupportScreen extends StatefulWidget {
  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final descCtrl = TextEditingController();
  File? selectedImage;
  bool sending = false;
  String? responseMsg;

  final picker = ImagePicker();

  Future pickImage() async {
    final image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  Future sendReport() async {
    if (descCtrl.text.trim().isEmpty && selectedImage == null) {
      setState(() => responseMsg = "Please add a description or image");
      return;
    }

    setState(() {
      sending = true;
      responseMsg = null;
    });

    var uri = Uri.parse("http://10.0.2.2:5000/report_issue");  
    var request = http.MultipartRequest("POST", uri);

    request.fields['description'] = descCtrl.text;

    // attach image if available
    if (selectedImage != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          selectedImage!.path,
          filename: basename(selectedImage!.path),
        ),
      );
    }

    try {
      final response = await request.send();

      if (response.statusCode == 200) {
        setState(() => responseMsg = "Report submitted successfully!");
      } else {
        setState(() => responseMsg = "Failed to submit. Try again.");
      }
    } catch (e) {
      setState(() => responseMsg = "Error: $e");
    }

    setState(() => sending = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xff0d0d12),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("Support & Issue Reporting"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Describe Your Issue",
                  style: TextStyle(color: Colors.white, fontSize: 18)),
              SizedBox(height: 10),

              TextField(
                controller: descCtrl,
                maxLines: 4,
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white10,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  hintText: "Type your issue here...",
                  hintStyle: TextStyle(color: Colors.white54),
                ),
              ),

              SizedBox(height: 20),

              Text("Add Image (Optional)",
                  style: TextStyle(color: Colors.white, fontSize: 18)),
              SizedBox(height: 10),

              GestureDetector(
                onTap: pickImage,
                child: Container(
                  height: 180,
                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: selectedImage == null
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo,
                                  color: Colors.white60, size: 40),
                              SizedBox(height: 10),
                              Text("Tap to upload",
                                  style: TextStyle(color: Colors.white54))
                            ],
                          ),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(selectedImage!,
                              fit: BoxFit.cover, width: double.infinity),
                        ),
                ),
              ),

              SizedBox(height: 30),

              Center(
                child: ElevatedButton(
                  onPressed: sending ? null : sendReport,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent),
                  child: sending
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text("Submit Report", style: TextStyle(fontSize: 16)),
                ),
              ),

              if (responseMsg != null) ...[
                SizedBox(height: 20),
                Center(
                    child: Text(
                  responseMsg!,
                  style: TextStyle(
                      color: Colors.greenAccent,
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                )),
              ]
            ],
          ),
        ),
      ),
    );
  }
}
