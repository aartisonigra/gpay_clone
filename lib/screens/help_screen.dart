import 'package:flutter/material.dart';

class HelpFeedbackScreen extends StatelessWidget {
  const HelpFeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text("Help & feedback"), backgroundColor: Colors.black),
      body: ListView(
        children: const [
          ListTile(leading: Icon(Icons.help_outline, color: Colors.white), title: Text("Get help", style: TextStyle(color: Colors.white))),
          ListTile(leading: Icon(Icons.feedback_outlined, color: Colors.white), title: Text("Send feedback", style: TextStyle(color: Colors.white))),
          ListTile(leading: Icon(Icons.list_alt, color: Colors.white), title: Text("Raise BBPS dispute", style: TextStyle(color: Colors.white))),
        ],
      ),
    );
  }
}
