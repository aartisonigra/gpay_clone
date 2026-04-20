import 'package:flutter/material.dart';

// 🔥 SavingsGoal class ne ahi j define kari daie jethi easy rahe
class SavingsGoal {
  final String title;
  final double targetAmount;
  final double currentSaved;
  final String categoryToReduce;

  SavingsGoal({
    required this.title,
    required this.targetAmount,
    this.currentSaved = 0.0,
    required this.categoryToReduce,
  });
}

class GoalCard extends StatelessWidget {
  final SavingsGoal goal;

  const GoalCard({super.key, required this.goal});

  @override
  Widget build(BuildContext context) {
    // 📊 Progress calculation (0.0 to 1.0)
    double progress = goal.currentSaved / goal.targetAmount;
    if (progress > 1.0) progress = 1.0; // 100% thi vadhare na dekhay

    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E), // Dark Theme Look
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.purpleAccent.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🏆 Title and Percentage
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                goal.title,
                style: const TextStyle(
                  color: Colors.white, 
                  fontSize: 18, 
                  fontWeight: FontWeight.bold
                ),
              ),
              Text(
                "${(progress * 100).toStringAsFixed(0)}%",
                style: const TextStyle(
                  color: Colors.purpleAccent, 
                  fontWeight: FontWeight.bold
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          // 💰 Amount Detail
          Text(
            "Saved ₹${goal.currentSaved.toInt()} of ₹${goal.targetAmount.toInt()}",
            style: const TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 15),

          // 🔥 Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white10,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.purpleAccent),
            ),
          ),
          const SizedBox(height: 15),

          // 💡 Smart AI Suggestion (Gemini Insight)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, color: Colors.amber, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Reduce '${goal.categoryToReduce}' spending to reach goal faster!",
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}