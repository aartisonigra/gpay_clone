import 'package:flutter/material.dart';
import 'bus_tracking_screen.dart';
import 'past_records_screen.dart';
import 'pay_amount_screen.dart'; 
import '../models/person_model.dart'; 

class SchoolEducationScreen extends StatelessWidget {
  final String institutionName;
  final String studentName;
  final String rollNo;
  final String className;
  final String? dueAmount;
  final String? courseInfo;

  const SchoolEducationScreen({
    super.key,
    required this.institutionName,
    required this.studentName,
    required this.rollNo,
    required this.className,
    this.dueAmount,
    this.courseInfo,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F7), // Clean light background
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        foregroundColor: Colors.black,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(institutionName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            if (courseInfo != null)
              Text(
                courseInfo!,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.directions_bus_rounded, color: Colors.orangeAccent),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BusTrackingScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ================= STUDENT INFO BAR =================
          Container(
            width: double.infinity,
            color: Colors.blue.shade50,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "STUDENT: ${studentName.toUpperCase()}",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.blue.shade800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "ROLL NO: $rollNo | CLASS: $className",
                      style: TextStyle(fontSize: 11, color: Colors.blue.shade900, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const Icon(Icons.verified_user_rounded, color: Colors.blue, size: 24),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // ================= SCHOOL LOGO =================
                Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                        ),
                        child: Icon(Icons.account_balance_rounded, size: 45, color: Colors.blue.shade800),
                      ),
                      const SizedBox(height: 15),
                    ],
                  ),
                ),

                // ================= CHAT STYLE MESSAGE =================
                _buildBotMessage(
                  "નમસ્તે $studentName 👋\nતમારી આ સેમેસ્ટરની ફી બાકી છે. કૃપા કરીને નીચે આપેલ બિલ ચેક કરો.",
                ),

                if (dueAmount != null) _buildFeeBillCard(context),

                const SizedBox(height: 10),

                // ================= PAST RECORDS LINK =================
                Center(
                  child: TextButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PastRecordsScreen()),
                    ),
                    icon: const Icon(Icons.history_edu_rounded, size: 20, color: Colors.blue),
                    label: const Text(
                      "View Past Year Records",
                      style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),

                const SizedBox(height: 25),
                const Text(
                  "Recent Activity",
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 15),
                ),
                const SizedBox(height: 5),

                _buildHistoryItem(context, "Term 1 Fees", "₹15,000", "Paid on 10 Aug"),
                _buildHistoryItem(context, "Library Fees", "₹500", "Paid on 15 Sep"),
                
                const SizedBox(height: 20),
                // Footer details for Aarti
                const Center(
                  child: Text(
                    "AARTI SONIGRA — 202303103510292",
                    style: TextStyle(color: Colors.grey, fontSize: 10),
                  ),
                ),
              ],
            ),
          ),

          // ================= BOTTOM INTERACTIVE INPUT =================
          _buildChatInput(context),
        ],
      ),
    );
  }

  // ================= FEE BILL CARD =================
  Widget _buildFeeBillCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.blue.shade800,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: const [
                Icon(Icons.payments_rounded, color: Colors.white, size: 20),
                SizedBox(width: 12),
                Text(
                  "ACADEMIC FEES - Q3",
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.5),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dueAmount ?? "₹0",
                  style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.black),
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text("Due date", style: TextStyle(color: Colors.grey, fontSize: 12)),
                        Text(
                          "15 Jan 2026",
                          style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade800,
                        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        // Navigating to PayAmountScreen with School Data
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PayAmountScreen(
                              user: Person(
                                name: institutionName,
                                uid: "school_id_01", // Use unique ID from your DB
                                avatar: "assets/images/school_logo.png",
                                phone: "Institution Payment",
                                balance: 0.0,
                              ),
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        "PAY NOW",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= UI HELPERS =================
  Widget _buildHistoryItem(BuildContext context, String title, String amount, String date) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(top: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade50,
          child: const Icon(Icons.check_circle, color: Colors.green, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(date, style: const TextStyle(fontSize: 12)),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(amount, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 14)),
            const Text("Receipt 📄", style: TextStyle(fontSize: 10, color: Colors.blue, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildBotMessage(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 15, top: 10),
        padding: const EdgeInsets.all(14),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
          border: Border.all(color: Colors.blue.shade100),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5)],
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 13, height: 1.4, color: Colors.black87),
        ),
      ),
    );
  }

  Widget _buildChatInput(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom + 10,
        top: 10,
        left: 15,
        right: 15,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2))],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: Colors.blue, size: 28),
            onPressed: () => _showAttachmentMenu(context),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: const TextField(
                decoration: InputDecoration(
                  hintText: "Ask about fees...",
                  hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: Colors.blue.shade800,
            child: IconButton(
              icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              onPressed: () {
                // Future: Add AI Chat Logic
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showAttachmentMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (_) => Container(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Attachments", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildAttachOption(Icons.camera_alt_rounded, "Camera", Colors.purple),
                _buildAttachOption(Icons.image_rounded, "Gallery", Colors.pink),
                _buildAttachOption(Icons.insert_drive_file_rounded, "Document", Colors.orange),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachOption(IconData icon, String label, Color color) {
    return Column(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }
}