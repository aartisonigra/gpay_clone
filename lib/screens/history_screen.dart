import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw; 
import 'package:printing/printing.dart'; 

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  // --- 📄 1. PDF RECEIPT GENERATOR ---
  Future<void> _generateReceipt(Map<String, dynamic> tx) async {
    final pdf = pw.Document();
    final date = tx['timestamp'] != null 
        ? DateFormat('dd MMM yyyy, hh:mm a').format((tx['timestamp'] as Timestamp).toDate())
        : "N/A";

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Header(
              level: 0,
              child: pw.Text("GPay Clone - Transaction Receipt", 
                style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
            ),
            pw.SizedBox(height: 20),
            pw.Text("Transaction Details:", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.Divider(),
            pw.SizedBox(height: 10),
            _receiptRow("Paid to:", "${tx['recipientName'] ?? tx['title'] ?? 'User'}"),
            _receiptRow("Amount:", "Rs. ${tx['amount']}"),
            _receiptRow("Date:", date),
            _receiptRow("Status:", "${tx['status']}"),
            _receiptRow("Type:", tx['type']?.toString().toUpperCase() ?? 'PAYMENT'),
            pw.SizedBox(height: 40),
            pw.Center(child: pw.Text("Thank you for using Aarti GPay Clone!", 
              style: pw.TextStyle(fontSize: 12, fontStyle: pw.FontStyle.italic))),
          ],
        ),
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  pw.Widget _receiptRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        children: [
          pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(width: 10),
          pw.Text(value),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String currentUserUid = FirebaseAuth.instance.currentUser?.uid ?? "";

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D), // Deep Dark Black
      appBar: AppBar(
        title: const Text("Transaction History", 
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white)
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Firestore query to get user's transactions ordered by time
        stream: FirebaseFirestore.instance
            .collection('transactions')
            .where('userId', isEqualTo: currentUserUid)
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.blueAccent));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_toggle_off_rounded, size: 80, color: Colors.white.withOpacity(0.1)),
                  const SizedBox(height: 16),
                  const Text("No transactions yet", style: TextStyle(color: Colors.white54, fontSize: 16)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final tx = snapshot.data!.docs[index].data() as Map<String, dynamic>;
              
              String formattedDate = "N/A";
              if (tx['timestamp'] != null) {
                DateTime dt = (tx['timestamp'] as Timestamp).toDate();
                formattedDate = DateFormat('dd MMM • hh:mm a').format(dt);
              }

              String name = tx['recipientName'] ?? tx['title'] ?? "Unknown";
              bool isSuccess = tx['status'] == 'Success';

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1C1E), // iOS Style Dark Card
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  onTap: () => _generateReceipt(tx), // Click to get PDF Receipt
                  leading: Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                      color: isSuccess ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : "?",
                        style: TextStyle(
                          color: isSuccess ? Colors.greenAccent : Colors.redAccent, 
                          fontWeight: FontWeight.bold, 
                          fontSize: 20
                        ),
                      ),
                    ),
                  ),
                  title: Text(name, 
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(formattedDate, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text("- ₹${tx['amount']}", 
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isSuccess ? Colors.green.withOpacity(0.15) : Colors.red.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(isSuccess ? Icons.check_circle : Icons.error, 
                              size: 12, color: isSuccess ? Colors.greenAccent : Colors.redAccent),
                            const SizedBox(width: 4),
                            Text(
                              isSuccess ? "Completed" : "Failed", 
                              style: TextStyle(color: isSuccess ? Colors.greenAccent : Colors.redAccent, fontSize: 10, fontWeight: FontWeight.w600)
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}