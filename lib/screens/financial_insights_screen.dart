import 'package:flutter/material.dart';

class FinancialInsightsScreen extends StatelessWidget {
  const FinancialInsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Spending Insights"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ================= TOP INSIGHT CARD =================
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(24),
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text("Total Spends this Month", style: TextStyle(color: Colors.white70, fontSize: 14)),
                  SizedBox(height: 10),
                  Text(
                    "₹12,450.00",
                    style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            // ================= TOP CATEGORIES =================
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Top Categories",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            _buildExpenseRow(Icons.school, "School Fees", "₹8,500", Colors.orange),
            _buildExpenseRow(Icons.shopping_bag, "Shopping", "₹2,100", Colors.green),
            _buildExpenseRow(Icons.restaurant, "Food", "₹1,850", Colors.red),
            _buildExpenseRow(Icons.phone_android, "Recharge", "₹799", Colors.blue),
            _buildExpenseRow(Icons.directions_car, "Transport", "₹200", Colors.purple),
            _buildExpenseRow(Icons.medical_services, "Health", "₹500", Colors.teal),
          ],
        ),
      ),
    );
  }

  // ================= EXPENSE ROW WIDGET =================
  Widget _buildExpenseRow(IconData icon, String title, String amount, Color color) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.1),
        child: Icon(icon, color: color),
      ),
      title: Text(title),
      trailing: Text(amount, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}
