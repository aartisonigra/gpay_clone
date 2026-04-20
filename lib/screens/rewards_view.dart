import 'package:flutter/material.dart';

class RewardsView extends StatelessWidget {
  final String currentLanguage;
  const RewardsView({super.key, this.currentLanguage = "Gujarati"});

  String _t(String en, String gu) => currentLanguage == "Gujarati" ? gu : en;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: Text(_t("Rewards", "રિવોર્ડ્સ")),
        backgroundColor: const Color(0xFF1F1F1F),
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text("Total: ₹450", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold))),
          )
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.85,
        ),
        itemCount: 4,
        itemBuilder: (context, index) {
          return _buildRewardCard(index == 0 ? true : false); // પેલું કાર્ડ નવું છે એમ બતાવીએ
        },
      ),
    );
  }

  Widget _buildRewardCard(bool isNew) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF303030), Color(0xFF1A1A1A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isNew ? Colors.blueAccent : Colors.white10, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.card_giftcard, color: isNew ? Colors.blueAccent : Colors.orangeAccent, size: 50),
          const SizedBox(height: 12),
          Text(isNew ? _t("New Reward", "નવો રિવોર્ડ") : _t("Claimed", "મેળવેલ"), 
               style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          if (isNew) 
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: Colors.blueAccent, borderRadius: BorderRadius.circular(10)),
              child: const Text("SCRATCH", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
            )
        ],
      ),
    );
  }
}