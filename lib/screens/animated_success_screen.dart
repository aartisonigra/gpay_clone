import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart'; 
import 'package:intl/intl.dart';    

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
    // Unique ID generation using current timestamp
    transactionId = "TXN${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}";
    // Formatting date using intl package
    formattedDate = DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D6D3A), // GPay Green
      body: Stack(
        children: [
          // 🚀 Background Confetti Animation
          Positioned.fill(
            child: Lottie.network(
              'https://lottie.host/807897c1-0701-4977-94d1-807186985011/3h73p6Yj2Z.json',
              repeat: false,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const SizedBox(), // Jo network error hoy to blank rakhse
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 80),
                
                // ✅ Success Animated Checkmark
                Center(
                  child: Lottie.network(
                    'https://lottie.host/57f12338-7880-4822-b94d-45731362e661/R69uWwY4hA.json',
                    width: 180,
                    height: 180,
                    repeat: false,
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.check_circle, size: 100, color: Colors.white),
                  ),
                ),
                
                const SizedBox(height: 24),
                const Text(
                  "Payment Successful", 
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w500)
                ),
                
                const SizedBox(height: 8),
                // 💰 Amount
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("₹", style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w400)),
                    const SizedBox(width: 4),
                    Text(
                      widget.amount.toStringAsFixed(2), 
                      style: const TextStyle(color: Colors.white, fontSize: 50, fontWeight: FontWeight.bold)
                    ),
                  ],
                ),
                
                Text(
                  "Paid to ${widget.paidTo}", 
                  style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 16)
                ),
                
                const Spacer(),
                
                // 🧾 Transaction Details Card
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1), 
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      _rowDetail("Date", formattedDate!),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Divider(color: Colors.white10, height: 1),
                      ),
                      _rowDetail("Transaction ID", transactionId!),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Divider(color: Colors.white10, height: 1),
                      ),
                      _rowDetail("Status", "COMPLETED"),
                    ],
                  ),
                ),
                
                const Spacer(flex: 2),
                
                // 🔘 Done Button
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        elevation: 0,
                      ),
                      onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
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

  Widget _rowDetail(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14)),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 14)),
      ],
    );
  }
}