import 'package:flutter/material.dart';
import 'scratch_card_screen.dart'; // ScratchCardScreen import

class AmountEntryScreen extends StatefulWidget {
  final String userName;
  const AmountEntryScreen({super.key, required this.userName});

  @override
  State<AmountEntryScreen> createState() => _AmountEntryScreenState();
}

class _AmountEntryScreenState extends State<AmountEntryScreen> {
  final TextEditingController _amountController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          const SizedBox(height: 30),
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.blue[100],
            child: const Icon(Icons.person, size: 40),
          ),
          const SizedBox(height: 10),
          Text(
            "Paying ${widget.userName}",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 40),

          // ---------------- AMOUNT INPUT ----------------
          TextField(
            controller: _amountController,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            autofocus: true,
            style: const TextStyle(fontSize: 50, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(
              hintText: "₹0",
              border: InputBorder.none,
            ),
          ),
          const Spacer(),

          // ---------------- PAY BUTTON ----------------
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[800],
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
                onPressed: () {
                  if (_amountController.text.isNotEmpty) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ScratchCardScreen()),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Enter amount to pay")),
                    );
                  }
                },
                child: const Text(
                  "Pay Now",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
