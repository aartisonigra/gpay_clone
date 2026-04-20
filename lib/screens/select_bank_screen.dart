import 'package:flutter/material.dart';

class SelectBankScreen extends StatelessWidget {
  const SelectBankScreen({super.key});

  // 🏦 Dummy Bank Data
  final List<Map<String, String>> banks = const [
    {"name": "State Bank of India", "logo": "S"},
    {"name": "HDFC Bank", "logo": "H"},
    {"name": "ICICI Bank", "logo": "I"},
    {"name": "Axis Bank", "logo": "A"},
    {"name": "Kotak Mahindra Bank", "logo": "K"},
    {"name": "Bank of Baroda", "logo": "B"},
    {"name": "Punjab National Bank", "logo": "P"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Select Your Bank", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // 🔍 Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Search bank...",
                hintStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFF1E1E1E),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              ),
            ),
          ),

          // 🏛️ Bank List
          Expanded(
            child: ListView.builder(
              itemCount: banks.length,
              itemBuilder: (context, index) {
                return ListTile(
                  onTap: () {
                    // Success snackbar for now
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Linking ${banks[index]['name']}...")),
                    );
                    Navigator.pop(context);
                  },
                  leading: CircleAvatar(
                    backgroundColor: Colors.blueAccent.withOpacity(0.2),
                    child: Text(banks[index]['logo']!, style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(banks[index]['name']!, style: const TextStyle(color: Colors.white)),
                  trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white10, size: 14),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}