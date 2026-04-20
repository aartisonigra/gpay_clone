import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'animated_success_screen.dart'; // Path check karjo

class BillPaymentScreen extends StatefulWidget {
  final String providerName; // e.g., "UGVCL" or "Tata Play"
  const BillPaymentScreen({super.key, required this.providerName});

  @override
  State<BillPaymentScreen> createState() => _BillPaymentScreenState();
}

class _BillPaymentScreenState extends State<BillPaymentScreen> {
  final TextEditingController _consumerController = TextEditingController();
  bool _isLoading = false;

  // --- 🔥 1. Function to Fetch Bill, Name & Process ---
  Future<void> _fetchAndProcess() async {
    String consumerID = _consumerController.text.trim();

    if (consumerID.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter Consumer Number"))
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Firebase mathi doc fetch karo (ID = Consumer Number)
      var billDoc = await FirebaseFirestore.instance
          .collection('bills')
          .doc(consumerID)
          .get();

      setState(() => _isLoading = false);

      if (billDoc.exists) {
        // Name ane Amount fetch karo
        String customerName = billDoc.data()?['name'] ?? "Customer";
        double amount = (billDoc.data()?['amount'] ?? 0.0).toDouble();

        // Details batavo
        _showConfirmBottomSheet(customerName, amount);
      } else {
        _showError("Consumer Number not found in database!");
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showError("Error: $e");
    }
  }

  // --- 💳 2. Confirmation Bottom Sheet (With Name & Amount) ---
  void _showConfirmBottomSheet(String name, double amount) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Bill Found", style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 10),
            Text(name, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text("₹$amount", style: const TextStyle(color: Colors.blueAccent, fontSize: 36, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
                onPressed: () {
                  Navigator.pop(context);
                  _showPinDialog(amount, name); // 🔒 PIN Dialog call
                },
                child: const Text("PROCEED TO PAY", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- 🔒 3. Simple PIN Dialog ---
  void _showPinDialog(double amount, String name) {
    final TextEditingController pinController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Enter 4-Digit UPI PIN"),
        content: TextField(
          controller: pinController,
          obscureText: true,
          maxLength: 4,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: "Enter PIN"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (pinController.text == "1234") { // Demo PIN
                Navigator.pop(context);
                _showSuccess(amount);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Khoto PIN!")));
              }
            },
            child: const Text("Submit"),
          )
        ],
      ),
    );
  }

  void _showSuccess(double amount) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => AnimatedSuccessScreen(
          amount: amount,
          paidTo: widget.providerName,
        ),
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("${widget.providerName} Bill"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _consumerController,
              decoration: InputDecoration(
                labelText: "Consumer Number",
                hintText: "Enter 11 or 12 digit ID",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
                onPressed: _isLoading ? null : _fetchAndProcess,
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("FETCH BILL", style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}