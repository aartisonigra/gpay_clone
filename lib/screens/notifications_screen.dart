// lib/screens/notifications_screen.dart
import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../data/app_data.dart'; // AppData.people માટે

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // 🔔 Notification toggles
  bool tips = true;
  bool friendsActivity = true;
  bool smartAlerts = true;
  bool emails = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      // 🔹 APP BAR
      appBar: AppBar(
        title: const Text("Notifications & emails"),
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: isDark ? Colors.white : Colors.black,
      ),

      // 🔹 BODY
      body: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          // ================= NOTIFICATIONS SECTION =================
          _sectionHeader("NOTIFICATIONS"),

          _buildSwitch(
            title: "Google Pay tips",
            subtitle: "Get tips on getting the most out of GPay",
            value: tips,
            onChanged: (val) => setState(() => tips = val),
          ),

          _buildSwitch(
            title: "Friends' activity",
            subtitle: "Alerts about payments and activity from friends",
            value: friendsActivity,
            onChanged: (val) => setState(() => friendsActivity = val),
          ),

          _buildSwitch(
            title: "Smart alerts",
            subtitle: "Get notified about payment requests and reminders",
            value: smartAlerts,
            onChanged: (val) => setState(() => smartAlerts = val),
          ),

          Divider(
            height: 32,
            color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
          ),

          // ================= EMAILS SECTION =================
          _sectionHeader("EMAILS"),

          _buildSwitch(
            title: "Email updates",
            subtitle: "Receive offers and updates via email",
            value: emails,
            onChanged: (val) => setState(() => emails = val),
          ),

          const SizedBox(height: 20),

          // ================= PEOPLE GRID =================
          _sectionHeader("People"),
          _peopleGrid(),
        ],
      ),
    );
  }

  // ================= SECTION HEADER =================
  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          letterSpacing: 1,
        ),
      ),
    );
  }

  // ================= SWITCH TILE =================
  Widget _buildSwitch({
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(color: Colors.white)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      value: value,
      onChanged: onChanged,
      activeThumbColor: AppColors.primaryBlue,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }

  // ================= PEOPLE GRID =================
  Widget _peopleGrid() {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: AppData.people.length,
      itemBuilder: (context, index) {
        final person = AppData.people[index];
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundImage: AssetImage(person.avatar),
            ),
            const SizedBox(height: 8),
            Text(
              person.name,
              style: const TextStyle(fontSize: 14, color: Colors.white),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        );
      },
    );
  }
}
