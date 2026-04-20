import 'package:flutter/material.dart';
import 'edit_profile_screen.dart'; // EditProfileScreen import

class PersonalInfoScreen extends StatelessWidget {
  const PersonalInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Personal info"),
        backgroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 40,
              backgroundColor: Colors.green,
              child: Icon(Icons.person, size: 50, color: Colors.white),
            ),
            const SizedBox(height: 20),

            // 🔹 Name
            _infoItem(
              context,
              "Full Name",
              "Aarti Sonigra",
              Icons.edit,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                );
              },
            ),

            // 🔹 Mobile
            _infoItem(
              context,
              "Mobile Number",
              "9106899715",
              Icons.edit,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                );
              },
            ),

            // 🔹 Email
            _infoItem(
              context,
              "Email",
              "aarti@google.com",
              Icons.edit,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoItem(BuildContext context, String title, String value, IconData icon, VoidCallback onTap) {
    return ListTile(
      title: Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      subtitle: Text(value, style: const TextStyle(color: Colors.white, fontSize: 16)),
      trailing: Icon(icon, color: Colors.blue, size: 20),
      onTap: onTap,
    );
  }
}
