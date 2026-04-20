import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class JioPlansScreen extends StatefulWidget {
  const JioPlansScreen({super.key});

  @override
  State<JioPlansScreen> createState() => _JioPlansScreenState();
}

class _JioPlansScreenState extends State<JioPlansScreen> {
  final User? user = FirebaseAuth.instance.currentUser;
  bool isProcessing = false; // Loading mate

  // --- 1. RECHARGE & TRANSACTION LOGIC ---
  Future<void> _processRecharge(BuildContext context, double planAmount, String planDetails) async {
    if (user == null || isProcessing) return;

    setState(() => isProcessing = true);

    final userDoc = FirebaseFirestore.instance.collection('users').doc(user?.uid);
    // Note: 'transactions' collection global rakho to history screen ma fetch karvu saru rahese
    final transactionColl = FirebaseFirestore.instance.collection('transactions');

    try {
      // Firebase Transaction vaprvu jethi data lost na thay
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(userDoc);

        if (!snapshot.exists) throw "User not found!";

        double currentBalance = (snapshot.data() as Map<String, dynamic>)['balance']?.toDouble() ?? 0.0;

        if (currentBalance >= planAmount) {
          // 1. Balance update karo
          transaction.update(userDoc, {'balance': currentBalance - planAmount});

          // 2. Transaction History ma entry nakho
          transaction.set(transactionColl.doc(), {
            'userId': user?.uid,
            'recipientName': 'Jio Prepaid',
            'amount': planAmount,
            'details': planDetails,
            'timestamp': FieldValue.serverTimestamp(),
            'type': 'debit',
            'category': 'Mobile Recharge',
            'status': 'Success',
          });
        } else {
          throw "Insufficient balance!";
        }
      });

      // Success thaya pachi dialog batavo
      if (mounted) {
        _showSuccessDialog(context, planAmount, planDetails);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  // --- 2. SUCCESS POPUP ---
  void _showSuccessDialog(BuildContext context, double amount, String details) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            const Icon(Icons.check_circle, color: Colors.green, size: 80),
            const SizedBox(height: 20),
            const Text("Recharge Successful", 
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
            const SizedBox(height: 10),
            Text("₹$amount paid to Jio Prepaid", 
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54)),
            const Divider(height: 30),
            Text(details, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                child: const Text("Done", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        title: const Text("Jio Prepaid Plans", 
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            physics: const BouncingScrollPhysics(),
            children: [
              _buildPlanCard(context, 299.0, "28 Days", "2GB/day", "DAILY DATA"),
              _buildPlanCard(context, 749.0, "90 Days", "2GB/day", "POPULAR"),
              _buildPlanCard(context, 2999.0, "365 Days", "2.5GB/day", "BEST VALUE"),
              _buildPlanCard(context, 155.0, "24 Days", "1GB Total", "BUDGET"),
            ],
          ),
          if (isProcessing)
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator(color: Colors.blueAccent)),
            ),
        ],
      ),
    );
  }

  // --- 3. PREMIUM PLAN UI CARD ---
  Widget _buildPlanCard(BuildContext context, double price, String validity, String data, String tag) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _processRecharge(context, price, "$data for $validity"),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("₹$price", 
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1), 
                        borderRadius: BorderRadius.circular(6)
                      ),
                      child: Text(tag, 
                        style: const TextStyle(fontSize: 10, color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                const Divider(color: Color(0xFFF1F1F1), thickness: 1),
                const SizedBox(height: 15),
                Row(
                  children: [
                    _infoItem(Icons.calendar_month, "VALIDITY", validity),
                    const SizedBox(width: 40),
                    _infoItem(Icons.data_usage, "DATA", data),
                    const Spacer(),
                    const Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
                const SizedBox(height: 15),
                const Text("Unlimited Calls + 100 SMS/day", 
                  style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoItem(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: Colors.grey),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
      ],
    );
  }
}