import 'package:flutter/material.dart';

class OffersScreen extends StatelessWidget {
  final String currentLanguage;
  const OffersScreen({super.key, this.currentLanguage = "Gujarati"});

  String _t(String en, String gu) => currentLanguage == "Gujarati" ? gu : en;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: Text(_t("Offers", "ઓફર્સ")),
        backgroundColor: const Color(0xFF1F1F1F),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildOfferCard(
            context,
            "50% OFF",
            _t("On your next mobile recharge", "આગામી મોબાઈલ રિચાર્જ પર"),
            Colors.orangeAccent,
            Icons.phonelink_ring,
          ),
          _buildOfferCard(
            context,
            "₹200 Cashback",
            _t("On booking movie tickets via GPay", "GPay દ્વારા મુવી ટિકિટ બુક કરવા પર"),
            Colors.blueAccent,
            Icons.confirmation_number_outlined,
          ),
          _buildOfferCard(
            context,
            "Flat ₹50 Back",
            _t("Scan and Pay at any grocery store", "કરિયાણાની દુકાને સ્કેન અને પે કરવા પર"),
            Colors.greenAccent,
            Icons.qr_code_scanner,
          ),
        ],
      ),
    );
  }

  Widget _buildOfferCard(BuildContext context, String title, String sub, Color color, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
                Text(sub, style: const TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 14),
        ],
      ),
    );
  }
}