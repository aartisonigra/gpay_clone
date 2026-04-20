import 'package:flutter/material.dart';

class GroceryMarketScreen extends StatelessWidget {
  const GroceryMarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Row(
          children: [
            CircleAvatar(backgroundColor: Color(0xFFE8F0FE), child: Text("G", style: TextStyle(color: Colors.blue))),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Grocery Market", style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 14),
                    SizedBox(width: 4),
                    Text("Verified Merchant", style: TextStyle(color: Colors.green, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: [
          // --- 🕒 HISTORY BUTTON (Pachho lavi didho) ---
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // --- 🎁 CASHBACK BANNER ---
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A73E8),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.local_offer, color: Colors.white),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Get ₹50 Cashback", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      Text("On your first payment at this store", style: TextStyle(color: Colors.white, fontSize: 12)),
                    ],
                  ),
                ),
                // --- VIEW BUTTON INTERACTIVE ---
                TextButton(
                  style: TextButton.styleFrom(backgroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                  onPressed: () => _showRewardPopup(context),
                  child: const Text("View", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),

          const Spacer(),
          // No transactions icon
          const Opacity(
            opacity: 0.5,
            child: Column(
              children: [
                Icon(Icons.history, size: 80, color: Colors.blueAccent),
                SizedBox(height: 10),
                Text("No transactions with Grocery Market yet", style: TextStyle(fontWeight: FontWeight.bold)),
                Text("Your payments to Grocery Market will appear here", style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
          const Spacer(),

          // --- 底部 NAVIGATION BUTTONS ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _showStatus(context, "Request Sent to Grocery Market"),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.blue),
                      minimumSize: const Size(0, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    child: const Text("Request", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _showStatus(context, "Redirecting to Payment..."),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A73E8),
                      minimumSize: const Size(0, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    child: const Text("Pay", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper functions mate
  void _showRewardPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Offer Details"),
        content: const Text("Pay minimum ₹500 to unlock this cashback scratch card."),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))],
      ),
    );
  }

  void _showStatus(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.blueAccent,
    ));
  }
}