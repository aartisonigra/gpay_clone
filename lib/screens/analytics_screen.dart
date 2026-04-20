import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Tamari favorite Black theme
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Spending Insights", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text("This Month's Spending", 
              style: TextStyle(color: Colors.white70, fontSize: 16)),
            const SizedBox(height: 10),
            const Text("₹12,450.00", 
              style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
            
            const SizedBox(height: 40),
            
            // 🔥 PIE CHART SECTION
            SizedBox(
              height: 250,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 5,
                  centerSpaceRadius: 60,
                  sections: [
                    PieChartSectionData(color: Colors.purple, value: 40, title: 'Food', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    PieChartSectionData(color: Colors.deepPurpleAccent, value: 30, title: 'Bills', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    PieChartSectionData(color: Colors.blueAccent, value: 20, title: 'Shopping', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    PieChartSectionData(color: Colors.grey, value: 10, title: 'Other', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),

            // 📂 Breakdown List
            _buildCategoryRow("Food & Dining", "₹4,980", Colors.purple),
            _buildCategoryRow("Utility Bills", "₹3,735", Colors.deepPurpleAccent),
            _buildCategoryRow("Shopping", "₹2,490", Colors.blueAccent),
            _buildCategoryRow("Others", "₹1,245", Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryRow(String title, String amount, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              CircleAvatar(radius: 6, backgroundColor: color),
              const SizedBox(width: 15),
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
            ],
          ),
          Text(amount, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}