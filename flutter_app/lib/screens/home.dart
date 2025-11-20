import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'chat.dart'; 
import 'support_screen.dart';
import 'upload.dart';
import 'prediction.dart';
import 'report.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xff0d0d12),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("AIMaintain Dashboard"),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              FirebaseAuth.instance.signOut();
              Navigator.pop(context);
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          children: [
            dashboardCard(context, "Upload Logs", Icons.upload_file, UploadScreen()),
            dashboardCard(context, "Prediction", Icons.analytics, PredictionScreen()),
            dashboardCard(context, "Chat Assistant", Icons.chat, ChatScreen()),
            dashboardCard(context, "Reports", Icons.receipt_long, ReportScreen()),
            dashboardCard(context, "Support", Icons.support_agent, SupportScreen()),
          ],
        ),
      ),
    );
  }

  Widget dashboardCard(BuildContext context, String title, IconData icon, Widget page) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(20),
        ),
        padding: EdgeInsets.all(18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.blueAccent),
            SizedBox(height: 10),
            Text(title,
                style:
                    TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
