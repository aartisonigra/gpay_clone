// lib/screens/bank_list_screen.dart
import 'package:flutter/material.dart';

class BankListScreen extends StatelessWidget {
  const BankListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final banks = [
      {
        "name": "State Bank of India",
        "desc": "India's largest public sector bank",
      },
      {
        "name": "Bank of Baroda",
        "desc": "Leading public sector bank",
      },
      {
        "name": "HDFC Bank",
        "desc": "Major private sector bank",
      },
      {
        "name": "ICICI Bank",
        "desc": "Popular private sector bank",
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Your Bank"),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          // 🔍 Search bar (UI only)
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search your bank",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ),

          // 🏦 Bank list
          Expanded(
            child: ListView.builder(
              itemCount: banks.length,
              itemBuilder: (context, index) {
                final bank = banks[index];
                return ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(Icons.account_balance),
                  ),
                  title: Text(bank["name"]!),
                  subtitle: Text(bank["desc"]!),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    // Bank select action
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("${bank["name"]} selected"),
                        duration: const Duration(seconds: 1),
                      ),
                    );

                    // અહીં તું Bank Transfer Screen ખોલી શકી છે
                    // Navigator.push(context, MaterialPageRoute(builder: (_) => BankTransferScreen(bank: bank["name"])));
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
