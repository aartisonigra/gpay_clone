import 'package:flutter/material.dart';

class ElectricityBillScreen extends StatefulWidget {
  final String provider;
  const ElectricityBillScreen({super.key, required this.provider});

  @override
  State<ElectricityBillScreen> createState() => _ElectricityBillScreenState();
}

class _ElectricityBillScreenState extends State<ElectricityBillScreen> {
  final TextEditingController _consumerController = TextEditingController();
  double? billAmount;
  bool isLoading = false;

  void _fetchMockBill() {
    if (_consumerController.text.length < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid Consumer Number")),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    // Mock API call delay
    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        billAmount = 450.50; // Ahiya tamare original logic lakhvanu
        isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("${widget.provider} Bill Payment", 
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Enter Account Details", 
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            TextField(
              controller: _consumerController,
              decoration: InputDecoration(
                labelText: "Consumer Number",
                hintText: "Enter 11 digit consumer ID",
                prefixIcon: const Icon(Icons.person_outline),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 30),
            
            if (billAmount != null) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.blue.withOpacity(0.2)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Bill Amount Due:", style: TextStyle(fontSize: 16)),
                    Text("₹$billAmount", 
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: isLoading ? null : (billAmount == null ? _fetchMockBill : () {
                  // Final Payment logic ahiya avshe
                }),
                child: isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(billAmount == null ? "Fetch Bill" : "Pay Now", 
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}