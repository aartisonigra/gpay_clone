import 'package:flutter/material.dart';

class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({super.key});

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  // 🔹 App Lock Switch State
  bool appLockEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Privacy & security"),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 10),

          // 🔹 Data & Personalisation
          _buildItem(
            title: "Data and personalisation",
            subtitle: "Manage how your info is saved and used",
            onTap: () {},
          ),

          // 🔹 App Lock Switch
          SwitchListTile(
            title: const Text("Enable app lock", style: TextStyle(color: Colors.white)),
            subtitle: const Text(
              "Use your existing passcode to keep your app secure",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            value: appLockEnabled,
            onChanged: (v) => setState(() => appLockEnabled = v),
            activeThumbColor: Colors.blue,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          ),

          // 🔹 Get OTP Code
          _buildItem(
            title: "Get OTP code",
            subtitle: "Enter this code when you call Google Pay Support",
            onTap: () {},
          ),

          // 🔹 Blocked People
          _buildItem(
            title: "Blocked people",
            subtitle: "See and edit people you've blocked",
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildItem({required String title, required String subtitle, VoidCallback? onTap}) {
    return ListTile(
      title: Text(title, style: const TextStyle(color: Colors.white)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }
}
