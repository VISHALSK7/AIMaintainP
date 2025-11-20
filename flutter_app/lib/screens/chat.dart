import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ChatScreen extends StatefulWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController ctrl = TextEditingController();
  final ScrollController scrollCtrl = ScrollController();

  List<Map<String, String>> messages = [];

  Future<void> askBot() async {
    final q = ctrl.text.trim();
    if (q.isEmpty) return;

    // Add user message to UI
    setState(() {
      messages.add({"role": "user", "msg": q});
    });

    ctrl.clear();

    try {
      final uri = Uri.parse("http://10.0.2.2:5000/api/chat");

      final res = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "message": q,
          "machine_id": "M-001",
          "user": "mobile-user"
        }),
      );

      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);

        // ✅ FIX: The backend only returns {"reply": "..."}
        final botReply = json["reply"] ?? "❌ No reply from server";

        setState(() {
          messages.add({"role": "bot", "msg": botReply});
        });

      } else {
        setState(() {
          messages.add({
            "role": "bot",
            "msg": "❌ Server error (${res.statusCode})"
          });
        });
      }
    } catch (e) {
      setState(() {
        messages.add({"role": "bot", "msg": "⚠ Could not reach server"});
      });
    }

    // Auto-scroll
    await Future.delayed(const Duration(milliseconds: 100));
    if (scrollCtrl.hasClients) {
      scrollCtrl.jumpTo(scrollCtrl.position.maxScrollExtent);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Chatbot Assistant")),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: scrollCtrl,
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final msg = messages[index];
                  final isUser = msg["role"] == "user";

                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    alignment: isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      constraints: const BoxConstraints(maxWidth: 250),
                      decoration: BoxDecoration(
                        color: isUser ? Colors.indigo : Colors.grey[800],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        msg["msg"]!,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  );
                },
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: ctrl,
                    decoration: const InputDecoration(
                      hintText: "Ask maintenance question",
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: askBot,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
