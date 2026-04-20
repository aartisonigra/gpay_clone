import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../data/app_data.dart'; // Taro existing data file

class SplitExpenseScreen extends StatefulWidget {
  const SplitExpenseScreen({super.key});

  @override
  State<SplitExpenseScreen> createState() => _SplitExpenseScreenState();
}

class _SplitExpenseScreenState extends State<SplitExpenseScreen> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  
  List<dynamic> selectedFriends = [];
  double splitAmount = 0.0;

  void _calculateSplit() {
    if (_amountController.text.isEmpty) return;
    double total = double.parse(_amountController.text);
    // Split includes "You" + selected friends
    setState(() {
      splitAmount = total / (selectedFriends.length + 1);
    });
  }

  Future<void> _confirmSplit() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || selectedFriends.isEmpty) return;

    // Show loading
    showDialog(context: context, builder: (context) => const Center(child: CircularProgressIndicator()));

    try {
      for (var friend in selectedFriends) {
        await FirebaseFirestore.instance.collection('splits').add({
          'creatorId': user.uid,
          'friendName': friend.name,
          'amountPerPerson': splitAmount,
          'description': _descriptionController.text,
          'status': 'Pending',
          'timestamp': FieldValue.serverTimestamp(),
        });
      }

      Navigator.pop(context); // Close loader
      Navigator.pop(context); // Go back
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Split created! Each owes ₹${splitAmount.toStringAsFixed(2)}")),
      );
    } catch (e) {
      Navigator.pop(context);
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: const Text("Split Bill", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- AMOUNT INPUT ---
            const Text("How much is the bill?", style: TextStyle(fontWeight: FontWeight.bold)),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.blueAccent),
              decoration: const InputDecoration(prefixText: "₹ ", hintText: "0.00", border: InputBorder.none),
              onChanged: (_) => _calculateSplit(),
            ),
            
            const SizedBox(height: 10),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(
                hintText: "What was this for? (e.g. Dinner, Movie)",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),

            const SizedBox(height: 30),

            // --- FRIEND SELECTION ---
            const Text("Select Friends to Split with:", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: AppData.people.length,
                itemBuilder: (context, index) {
                  final person = AppData.people[index];
                  bool isSelected = selectedFriends.contains(person);

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        isSelected ? selectedFriends.remove(person) : selectedFriends.add(person);
                        _calculateSplit();
                      });
                    },
                    child: Container(
                      width: 80,
                      margin: const EdgeInsets.only(right: 15),
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              CircleAvatar(radius: 30, backgroundImage: AssetImage(person.avatar)),
                              if (isSelected)
                                const Positioned(right: 0, bottom: 0, child: Icon(Icons.check_circle, color: Colors.green, size: 20)),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(person.name, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const Divider(height: 50),

            // --- SPLIT SUMMARY ---
            if (selectedFriends.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Total People:"),
                        Text("${selectedFriends.length + 1} (Including You)"),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Each Person Pays:", style: TextStyle(fontWeight: FontWeight.bold)),
                        Text("₹${splitAmount.toStringAsFixed(2)}", 
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1A73E8),
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          onPressed: selectedFriends.isEmpty ? null : _confirmSplit,
          child: const Text("Confirm Split", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}