import 'package:flutter/material.dart';
import '../utils/colors.dart';
import 'edit_profile_screen.dart';
import 'notifications_screen.dart';
import 'help_screen.dart';
import 'privacy_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {

  String _selectedTheme = "system";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,

      // 🔹 APP BAR
      appBar: AppBar(
        backgroundColor: AppColors.backgroundWhite,
        elevation: 0,
        leading: const BackButton(color: AppColors.textBlack),
        title: const Text(
          "Settings",
          style: TextStyle(color: AppColors.textBlack),
        ),
        centerTitle: true,
      ),

    
      body: ListView(
        padding: const EdgeInsets.only(top: 8),
        children: [

         
          _sectionHeader("Account"),
          _settingTile(Icons.person_outline, "Personal info", () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EditProfileScreen()),
            );
          }),
          _settingTile(Icons.account_balance, "Bank accounts", () {}),
          _settingTile(Icons.security, "Privacy & security", () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PrivacySecurityScreen()),
            );
          }),

          
          _sectionHeader("Preferences"),
          _settingTile(Icons.notifications_none, "Notifications and emails", () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationsScreen()),
            );
          }),
          _settingTile(Icons.language, "Language", () {}),

          ListTile(
            leading: const Icon(Icons.dark_mode_outlined, color: AppColors.primaryBlue),
            title: const Text("Theme"),
            subtitle: Text(_getThemeLabel()),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            onTap: () => _showThemeDialog(context),
          ),

          _sectionHeader("Support"),
          _settingTile(Icons.help_outline, "Help & feedback", () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HelpFeedbackScreen()),
            );
          }),
          _settingTile(Icons.info_outline, "About Google Pay", () {}),

          const SizedBox(height: 10),
          const Divider(),

          
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Log out", style: TextStyle(color: Colors.red)),
            onTap: () => _showSignOutDialog(context),
          ),

          
          ListTile(
            leading: const Icon(Icons.close, color: Colors.red),
            title: const Text("Close account", style: TextStyle(color: Colors.red)),
            onTap: () => _showConfirmDialog(
              context,
              title: "Close account?",
              message: "This action cannot be undone.",
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  
  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: AppColors.textGrey,
        ),
      ),
    );
  }

 
  Widget _settingTile(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primaryBlue),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
      onTap: onTap,
    );
  }

  
  void _showThemeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Choose theme"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            RadioListTile<String>(
              title: const Text("System default"),
              value: "system",
              groupValue: _selectedTheme,
              onChanged: (value) {
                setState(() {
                  _selectedTheme = value!;
                });
                Navigator.pop(context);
              },
            ),

            RadioListTile<String>(
              title: const Text("Light"),
              value: "light",
              groupValue: _selectedTheme,
              onChanged: (value) {
                setState(() {
                  _selectedTheme = value!;
                });
                Navigator.pop(context);
              },
            ),

            RadioListTile<String>(
              title: const Text("Dark"),
              value: "dark",
              groupValue: _selectedTheme,
              onChanged: (value) {
                setState(() {
                  _selectedTheme = value!;
                });
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

 
  String _getThemeLabel() {
    switch (_selectedTheme) {
      case "light":
        return "Light";
      case "dark":
        return "Dark";
      default:
        return "System default";
    }
  }

  
  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text(
          "Do you want to sign out of your account?",
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        content: const Text(
          "You'll have to re-activate your UPI accounts when you relaunch the app.",
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
             
            },
            child: const Text("Sign out", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  
  void _showConfirmDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text("Confirm"),
          ),
        ],
      ),
    );
  }
}
