// education_search_screen.dart

import 'package:flutter/material.dart';
import 'link_student_screen.dart'; // 🔥 Aa import karvu zaroori che

class EducationSearchScreen extends StatelessWidget {
  const EducationSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const TextField(
          decoration: InputDecoration(hintText: "Search Schools, Friends..."),
        ),
      ),
      body: ListView(
        children: [
          // ================= BRIGHT VISION SCHOOL =================
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFFFE0B2), // Orange tint like screenshot
              child: Icon(Icons.school, color: Colors.orange),
            ),
            title: const Text("Bright Vision School"),
            subtitle: const Text("12th Commerce"),
            trailing: const Text(
              "₹15,000",
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
            onTap: () {
              // 🔥 Jyare user click kare tyare 'Link Student' screen par jai sakay
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LinkStudentScreen(
                    schoolName: "Bright Vision School",
                  ),
                ),
              );
            },
          ),
          
          // ================= GAJERA VIDHYABHAVAN =================
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFFFE0B2),
              child: Icon(Icons.school, color: Colors.orange),
            ),
            title: const Text("Gajera Vidhyabhavan"),
            subtitle: const Text("10th SSC"),
            trailing: const Text(
              "₹8,000",
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LinkStudentScreen(
                    schoolName: "Gajera Vidhyabhavan",
                  ),
                ),
              );
            },
          ),
          
          // Friends section...
        ],
      ),
    );
  }
}