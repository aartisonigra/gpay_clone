import 'package:flutter/material.dart';

class UpiCircleScreen extends StatelessWidget {
  const UpiCircleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("UPI Circle", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Add people you trust",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Help family or friends make payments from your linked bank account with your approval.",
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 30),

            // ➤ Add Member Button
            InkWell(
              onTap: () {
                // અહીં તમે contact list ખોલી શકો અથવા add member logic ઉમેરી શકો
              },
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: Colors.blue[50],
                    child: const Icon(Icons.add, color: Colors.blue),
                  ),
                  const SizedBox(width: 15),
                  const Text(
                    "Add a new member",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
            const Text(
              "Your Circle",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // ➤ Sample Members
            _buildMemberTile("Papa", "Monthly limit: ₹5,000"),
            _buildMemberTile("Brother", "Monthly limit: ₹2,000"),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberTile(String name, String limit) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(child: Text(name[0])),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(limit),
      trailing: TextButton(
        onPressed: () {
          // અહીં manage member logic ઉમેરો (limit change, remove, etc.)
        },
        child: const Text("Manage"),
      ),
    );
  }
}
