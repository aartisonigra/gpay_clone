import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ElectricityBillDetail extends StatefulWidget {
  final String providerName;
  final String consumerNumber;

  const ElectricityBillDetail({
    super.key, 
    required this.providerName, 
    required this.consumerNumber
  });

  @override
  State<ElectricityBillDetail> createState() => _ElectricityBillDetailState();
}

class _ElectricityBillDetailState extends State<ElectricityBillDetail> {
  
  // 🧠 Smart Logic: Payment thaya pachi Transaction Record banavva mate
  Future<void> _payBill(String docId, double amount) async {
    try {
      final userDoc = FirebaseFirestore.instance.collection('users').doc(docId);

      // Batch use karvathi badhu ek sathe update thashe (Atomic Transaction)
      WriteBatch batch = FirebaseFirestore.instance.batch();

      // 1. Status badli ne 'Paid' karo
      batch.update(userDoc, {'status': 'Paid'});

      // 2. Transaction collection ma navi entry add karo (AI Prediction mate)
      DocumentReference transRef = userDoc.collection('transactions').doc();
      batch.set(transRef, {
        'amount': amount,
        'category': 'Electricity',
        'date': Timestamp.now(),
        'note': 'Bill paid for ${widget.providerName}'
      });

      // 3. User na total_spent ma aa amount add karo
      batch.update(userDoc, {
        'total_spent': FieldValue.increment(amount),
      });

      await batch.commit();

      if (mounted) {
        _showSuccessAnimation(); // Custom animation function
      }
    } catch (e) {
      _showError(e.toString());
    }
  }

  void _showSuccessAnimation() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.green, 
        content: Text("🚀 Payment Successful! AI Coach updated your insights.")
      )
    );
    Navigator.pop(context);
  }

  void _showError(String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: Colors.red, content: Text("Error: $error"))
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Bill Details", style: TextStyle(color: Colors.white, fontSize: 16)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection('users').doc(widget.consumerNumber).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("No Bill Data Found!", style: TextStyle(color: Colors.white)));
          }

          var billData = snapshot.data!.data() as Map<String, dynamic>;
          double amount = double.tryParse(billData['bill_amount']?.toString() ?? "0") ?? 0.0;
          String dueDate = billData['due_date'] ?? "Not Available";
          String status = billData['status'] ?? "Unpaid";
          double budget = double.tryParse(billData['monthly_budget']?.toString() ?? "5000") ?? 5000.0;

          return Column(
            children: [
              const SizedBox(height: 20),
              // 💡 Premium Icon
              Center(
                child: CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.blueAccent.withOpacity(0.1),
                  child: const Icon(Icons.bolt, color: Colors.blueAccent, size: 40),
                ),
              ),
              const SizedBox(height: 15),
              Text(widget.providerName, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              Text("Consumer No: ${widget.consumerNumber}", style: const TextStyle(color: Colors.white38, fontSize: 14)),
              
              const SizedBox(height: 30),

              // 📊 Smart Insight Card (Interviewer Wow Factor)
              _buildInsightCard(amount, budget),

              const SizedBox(height: 20),

              // 💳 Bill Detail Card
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  children: [
                    const Text("Amount Due", style: TextStyle(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 10),
                    Text("₹$amount", style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    const Divider(color: Colors.white10),
                    const SizedBox(height: 15),
                    
                    _buildBillRow("Due Date", dueDate),
                    const SizedBox(height: 12),
                    _buildBillRow(
                      "Bill Status", 
                      status, 
                      color: status == "Paid" ? Colors.greenAccent : Colors.redAccent
                    ),
                  ],
                ),
              ),

              const Spacer(),

              Padding(
                padding: const EdgeInsets.all(20.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: status == "Paid" ? null : () => _payBill(widget.consumerNumber, amount),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      disabledBackgroundColor: Colors.white10,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    child: Text(
                      status == "Paid" ? "ALREADY PAID" : "PAY NOW", 
                      style: const TextStyle(color: Colors.white, letterSpacing: 1.2, fontWeight: FontWeight.bold)
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // AI Insight Card UI
  Widget _buildInsightCard(double amount, double budget) {
    bool isOverBudget = amount > (budget * 0.5); // Example logic
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isOverBudget ? Colors.redAccent.withOpacity(0.1) : Colors.greenAccent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(isOverBudget ? Icons.warning_amber_rounded : Icons.insights, 
               color: isOverBudget ? Colors.redAccent : Colors.greenAccent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isOverBudget 
                ? "This bill is higher than your usual food spending! 🧠" 
                : "Your spending is within your budget limit. Keep it up! ✨",
              style: TextStyle(color: isOverBudget ? Colors.redAccent : Colors.greenAccent, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBillRow(String label, String value, {Color color = Colors.white70}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 13)),
        Text(value, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }
}