import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart'; // Ensure: flutter pub add lottie
import 'package:intl/intl.dart';    // Ensure: flutter pub add intl

class AnimatedSuccessScreen extends StatefulWidget {
  final double amount;
  final String paidTo;

  const AnimatedSuccessScreen({super.key, required this.amount, required this.paidTo});

  @override
  State<AnimatedSuccessScreen> createState() => _AnimatedSuccessScreenState();
}

class _AnimatedSuccessScreenState extends State<AnimatedSuccessScreen> {
  String? transactionId;
  String? formattedDate;

  @override
  void initState() {
    super.initState();
    // Unique Transaction ID generation
    transactionId = "TXN${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}";
    // Formatting date and time
    formattedDate = DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D6D3A), // GPay Green color
      body: Stack(
        children: [
          // 🚀 Background Celebration Animation (Confetti)
          Positioned.fill(
            child: Lottie.network(
              'https://lottie.host/807897c1-0701-4977-94d1-807186985011/3h73p6Yj2Z.json',
              repeat: false,
              fit: BoxFit.cover,
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 2),
                
                // ✅ Central Animation (Success Checkmark)
                Center(
                  child: Lottie.network(
                    'https://lottie.host/57f12338-7880-4822-b94d-45731362e661/R69uWwY4hA.json',
                    width: 200,
                    height: 200,
                    repeat: false,
                  ),
                ),
                
                const SizedBox(height: 20),
                const Text(
                  "Payment Successful", 
                  style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w600)
                ),
                
                const SizedBox(height: 10),
                
                // 💰 Amount Display
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text("₹", style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w400)),
                    ),
                    Text(
                      widget.amount.toStringAsFixed(2), 
                      style: const TextStyle(color: Colors.white, fontSize: 56, fontWeight: FontWeight.bold)
                    ),
                  ],
                ),
                
                Text(
                  "Paid to ${widget.paidTo}", 
                  style: const TextStyle(color: Colors.white70, fontSize: 18)
                ),
                
                const Spacer(flex: 1),
                
                // 🧾 Transaction Details Card
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.15), 
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.1))
                  ),
                  child: Column(
                    children: [
                      _detailRow("Date", formattedDate!),
                      const Divider(color: Colors.white10, height: 20),
                      _detailRow("Transaction ID", transactionId!),
                      const Divider(color: Colors.white10, height: 20),
                      _detailRow("Status", "COMPLETED"),
                    ],
                  ),
                ),
                
                const Spacer(flex: 3),
                
                // 🔘 Done Button
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                      onPressed: () {
                        // Go back to the dashboard
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                      child: const Text("Done", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 14)),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 14)),
      ],
    );
  }
}