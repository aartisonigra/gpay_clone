import 'package:flutter/material.dart';
import '../data/app_data.dart'; // Tamari data file

class BillSplitterScreen extends StatefulWidget {
  const BillSplitterScreen({super.key});

  @override
  State<BillSplitterScreen> createState() => _BillSplitterScreenState();
}

class _BillSplitterScreenState extends State<BillSplitterScreen> {
  final TextEditingController _amountController = TextEditingController();
  final List<int> _selectedFriendsIndexes = [];
  double _totalAmount = 0.0;

  // Logic: Per Person Amount Calculate karva mate
  double get _perPersonAmount {
    if (_totalAmount <= 0 || _selectedFriendsIndexes.isEmpty) return 0.0;
    return _totalAmount / (_selectedFriendsIndexes.length + 1); // +1 User pote
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212), // Black Theme
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Split Bill", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // 💰 Amount Input Section
          Container(
            padding: const EdgeInsets.all(30),
            child: Column(
              children: [
                const Text("Total Bill Amount", style: TextStyle(color: Colors.white70, fontSize: 16)),
                TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold),
                  onChanged: (value) {
                    setState(() {
                      _totalAmount = double.tryParse(value) ?? 0.0;
                    });
                  },
                  decoration: const InputDecoration(
                    hintText: "₹0",
                    hintStyle: TextStyle(color: Colors.white24),
                    border: InputBorder.none,
                  ),
                ),
              ],
            ),
          ),

          // 👥 Friends Selection Section
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text("Select Friends to Split With", 
                style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
            ),
          ),
          
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: AppData.people.length,
              itemBuilder: (context, index) {
                final friend = AppData.people[index];
                bool isSelected = _selectedFriendsIndexes.contains(index);

                return ListTile(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedFriendsIndexes.remove(index);
                      } else {
                        _selectedFriendsIndexes.add(index);
                      }
                    });
                  },
                  leading: CircleAvatar(
                    backgroundImage: AssetImage(friend.avatar),
                    radius: 25,
                  ),
                  title: Text(friend.name, style: const TextStyle(color: Colors.white)),
                  trailing: Icon(
                    isSelected ? Icons.check_circle : Icons.circle_outlined,
                    color: isSelected ? Colors.purpleAccent : Colors.white24,
                  ),
                );
              },
            ),
          ),

          // 💳 Bottom Summary Panel
          Container(
            padding: const EdgeInsets.all(25),
            decoration: const BoxDecoration(
              color: Color(0xFF1E1E1E),
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Each Person Pays", style: TextStyle(color: Colors.white70, fontSize: 16)),
                    Text("₹${_perPersonAmount.toStringAsFixed(2)}", 
                      style: const TextStyle(color: Colors.purpleAccent, fontSize: 24, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purpleAccent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onPressed: _selectedFriendsIndexes.isEmpty ? null : () {
                      // 🚀 Request Money Logic
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Request sent to ${_selectedFriendsIndexes.length} friends!"))
                      );
                    },
                    child: const Text("Send Requests", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}