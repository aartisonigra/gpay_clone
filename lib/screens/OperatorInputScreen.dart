import 'package:flutter/material.dart';

class OperatorInputScreen extends StatefulWidget {
  final String operatorName;
  final String category; // 'Mobile', 'DTH', 'Electricity'

  const OperatorInputScreen({
    super.key, 
    required this.operatorName, 
    required this.category
  });

  @override
  State<OperatorInputScreen> createState() => _OperatorInputScreenState();
}

class _OperatorInputScreenState extends State<OperatorInputScreen> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _nicknameController = TextEditingController();

  String get _label {
    if (widget.category == 'Mobile') return "Mobile Number";
    if (widget.category == 'DTH') return "Subscriber ID / Customer ID";
    return "Consumer Number";
  }

  String get _hint {
    if (widget.category == 'Mobile') return "Enter 10 digit number";
    if (widget.category == 'DTH') return "Enter ID (e.g. 12345678)";
    return "Enter 11 or 13 digit number";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(widget.operatorName, style: const TextStyle(color: Colors.white, fontSize: 16)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏢 Operator Icon & Name
            Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.blueAccent.withOpacity(0.1),
                  child: Icon(_getIcon(), color: Colors.blueAccent, size: 28),
                ),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.operatorName, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(widget.category, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 30),

            // ⌨️ Input Field (ID/Number)
            Text(_label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 10),
            TextField(
              controller: _idController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white, fontSize: 18),
              decoration: InputDecoration(
                hintText: _hint,
                hintStyle: const TextStyle(color: Colors.white12),
                filled: true,
                fillColor: Colors.white.withOpacity(0.05),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.blueAccent)),
              ),
            ),
            const SizedBox(height: 20),

            // 🏷️ Nickname (Optional)
            const Text("Nickname (Optional)", style: TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 10),
            TextField(
              controller: _nicknameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "e.g. Home, Office, Mom",
                hintStyle: const TextStyle(color: Colors.white12),
                filled: true,
                fillColor: Colors.white.withOpacity(0.05),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),

            const Spacer(),

            // 🚀 Continue Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  if (_idController.text.isNotEmpty) {
                    _navigateToNextStep();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: const Text("Continue", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  IconData _getIcon() {
    if (widget.category == 'Mobile') return Icons.phone_android;
    if (widget.category == 'DTH') return Icons.tv;
    return Icons.lightbulb;
  }

  void _navigateToNextStep() {
    // Ahi tame logic lakhsho:
    // 1. Mobile hoy to PlansScreen par javu.
    // 2. Electricity/DTH hoy to direct PayAmountScreen par javu.
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Connecting to ${widget.operatorName}...")));
  }
}