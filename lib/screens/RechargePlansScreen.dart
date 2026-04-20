import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
// Potana path mujab update karjo
import 'animated_success_screen.dart'; 

class RechargePlansScreen extends StatefulWidget {
  final String operatorName;
  final String phoneNumber;

  const RechargePlansScreen({
    super.key, 
    required this.operatorName, 
    required this.phoneNumber
  });

  @override
  State<RechargePlansScreen> createState() => _RechargePlansScreenState();
}

class _RechargePlansScreenState extends State<RechargePlansScreen> {
  final List<Map<String, String>> plans = [
    {"price": "299", "data": "1.5 GB/day", "validity": "28 Days", "desc": "Unlimited Calls + 100 SMS/day"},
    {"price": "666", "data": "1.5 GB/day", "validity": "84 Days", "desc": "Best Seller - Unlimited Calls"},
    {"price": "749", "data": "2.0 GB/day", "validity": "90 Days", "desc": "Cricket Pack + Disney+ Hotstar"},
    {"price": "2999", "data": "2.5 GB/day", "validity": "365 Days", "desc": "Annual Plan - 1 Year Unlimited"},
  ];

  // --- 🔥 1. BOTTOM SHEET FOR CONFIRMATION ---
  void _onPlanSelected(double amount, String operator) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 20),
            const Text("Confirm Payment", style: TextStyle(color: Colors.white70, fontSize: 16)),
            const SizedBox(height: 10),
            Text("₹$amount", style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
            Text("Recharging for ${widget.phoneNumber}", style: const TextStyle(color: Colors.white54)),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent, 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))
                ),
                child: const Text("PROCEED TO PAY", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1)),
                onPressed: () {
                  Navigator.pop(context);
                  _showPinDialog(amount, operator);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- 🔒 2. PIN DIALOG WITH VALIDATION ---
  void _showPinDialog(double amount, String operator) {
    TextEditingController pinController = TextEditingController();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Center(child: Text("Enter 4-Digit UPI PIN", style: TextStyle(color: Colors.white, fontSize: 16))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: pinController,
              obscureText: true,
              style: const TextStyle(color: Colors.white, fontSize: 28, letterSpacing: 20),
              keyboardType: TextInputType.number,
              maxLength: 4,
              textAlign: TextAlign.center,
              autofocus: true,
              decoration: const InputDecoration(
                counterText: "",
                hintText: "••••",
                hintStyle: TextStyle(color: Colors.white10),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.blueAccent, width: 2)),
              ),
            ),
            const SizedBox(height: 10),
            const Text("Secure Payment by GPay", style: TextStyle(color: Colors.white24, fontSize: 10)),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("CANCEL", style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            onPressed: () {
              // PIN Validation Logic
              if (pinController.text == "1234") { 
                Navigator.pop(context);
                _processPayment(amount, operator);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Khoto UPI PIN!"), backgroundColor: Colors.redAccent)
                );
              }
            },
            child: const Text("SUBMIT", style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  // --- ⚙️ 3. FIREBASE RECHARGE PROCESS ---
  Future<void> _processPayment(double amount, String operator) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Loading Indicator
    showDialog(
      context: context, 
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
    );

    try {
      // Firebase Transaction Record
      await FirebaseFirestore.instance.collection('recharges').add({
        'userId': user.uid,
        'amount': amount,
        'phoneNumber': widget.phoneNumber,
        'operator': operator,
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'Success',
      });

      if (!mounted) return;
      Navigator.pop(context); // Close Loader

      // Navigate to Success Screen
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(
          builder: (context) => AnimatedSuccessScreen(
            amount: amount, 
            paidTo: "${widget.operatorName} (${widget.phoneNumber})"
          )
        )
      );

    } catch (e) {
      if (mounted) Navigator.pop(context); 
      _showError("Payment Failed: $e");
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF1A1A1A),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.phoneNumber, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            Text(widget.operatorName, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
      ),
      body: Column(
        children: [
          // Tabs UI
          Container(
            height: 55,
            color: const Color(0xFF1A1A1A),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: const [
                _TabItem(label: "Popular", isActive: true),
                _TabItem(label: "Data Add-on"),
                _TabItem(label: "Unlimited"),
                _TabItem(label: "Annual Plans"),
              ],
            ),
          ),
          // Plans List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: plans.length,
              itemBuilder: (context, index) {
                var plan = plans[index];
                return _PlanCard(
                  plan: plan, 
                  onTap: () => _onPlanSelected(double.parse(plan['price']!), widget.operatorName)
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Plan Card Widget for better readability
class _PlanCard extends StatelessWidget {
  final Map<String, String> plan;
  final VoidCallback onTap;
  const _PlanCard({required this.plan, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("₹${plan['price']}", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _InfoChip(label: plan['data']!),
                        const SizedBox(width: 8),
                        _InfoChip(label: plan['validity']!),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(plan['desc']!, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.blueAccent, size: 14),
            ],
          ),
        ),
      ),
    );
  }
}

// --- HELPER WIDGETS ---
class _TabItem extends StatelessWidget {
  final String label;
  final bool isActive;
  const _TabItem({required this.label, this.isActive = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: isActive ? Colors.blueAccent : Colors.transparent, width: 3))
      ),
      child: Text(label, style: TextStyle(color: isActive ? Colors.blueAccent : Colors.white38, fontWeight: FontWeight.bold, fontSize: 14)),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  const _InfoChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: Colors.blueAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: const TextStyle(color: Colors.blueAccent, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}