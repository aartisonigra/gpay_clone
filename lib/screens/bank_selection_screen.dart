import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'debit_card_screen.dart'; 
import 'linking_animation_screen.dart'; // ✅ Navi file import kari

class BankSelectionScreen extends StatefulWidget {
  const BankSelectionScreen({super.key});

  @override
  State<BankSelectionScreen> createState() => _BankSelectionScreenState();
}

class _BankSelectionScreenState extends State<BankSelectionScreen> {
  String _searchQuery = "";

  final List<Map<String, String>> banks = [
    {
      "name": "State Bank of India",
      "logo": "https://upload.wikimedia.org/wikipedia/commons/thumb/c/cc/State_Bank_of_India_logo.svg/1200px-State_Bank_of_India_logo.svg.png"
    },
    {
      "name": "HDFC Bank",
      "logo": "https://upload.wikimedia.org/wikipedia/commons/thumb/2/28/HDFC_Bank_Logo.svg/1200px-HDFC_Bank_Logo.svg.png"
    },
    {
      "name": "ICICI Bank",
      "logo": "https://upload.wikimedia.org/wikipedia/commons/thumb/1/12/ICICI_Bank_Logo.svg/1200px-ICICI_Bank_Logo.svg.png"
    },
    {
      "name": "Axis Bank",
      "logo": "https://upload.wikimedia.org/wikipedia/commons/thumb/a/ae/Axis_Bank_logo.svg/1280px-Axis_Bank_logo.svg.png"
    },
    {
      "name": "Bank of Baroda",
      "logo": "https://upload.wikimedia.org/wikipedia/en/thumb/5/5b/Bank_of_Baroda_logo.svg/1200px-Bank_of_Baroda_logo.svg.png"
    },
    {
      "name": "Punjab National Bank",
      "logo": "https://upload.wikimedia.org/wikipedia/en/thumb/0/00/Punjab_National_Bank_logo.svg/1200px-Punjab_National_Bank_logo.svg.png"
    },
  ];

  List<Map<String, String>> get _filteredBanks {
    if (_searchQuery.isEmpty) return banks;
    return banks
        .where((bank) => bank['name']!.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  // 🔥 🚀 Logic: Animation Screen par navigate karo pachi Debit Card par jao
  Future<void> _onBankSelected(String bankName) async {
    final user = FirebaseAuth.instance.currentUser;
    
    try {
      // 1. Firestore update
      await FirebaseFirestore.instance.collection('users').doc(user?.uid).update({
        'bank_name': bankName,
      });

      if (!mounted) return;

      // 2. Pehla Animation Screen par jao
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => LinkingAnimationScreen(bankName: bankName),
        ),
      );

      // 3. 3 second na delay pachi Debit Card Screen par navigate karo
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => DebitCardScreen(bankName: bankName),
            ),
          );
        }
      });

    } catch (e) {
      debugPrint("Error updating bank: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to link bank. Please try again.")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Select your bank", 
          style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              style: const TextStyle(color: Colors.black),
              decoration: InputDecoration(
                hintText: "Search by bank name",
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.grey.shade100,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text("Popular banks", 
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13)),
            ),
          ),

          Expanded(
            child: ListView.separated(
              itemCount: _filteredBanks.length,
              separatorBuilder: (context, index) => const Divider(height: 1, indent: 75),
              itemBuilder: (context, index) {
                final bank = _filteredBanks[index];
                return ListTile(
                  onTap: () => _onBankSelected(bank['name']!),
                  leading: Container(
                    height: 45, width: 45,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade200),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Image.network(
                      bank['logo']!,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => 
                        const Icon(Icons.account_balance, color: Colors.blue),
                    ),
                  ),
                  title: Text(bank['name']!, 
                    style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15, color: Colors.black)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}