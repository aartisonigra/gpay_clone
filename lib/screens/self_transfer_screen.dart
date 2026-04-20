import 'package:flutter/material.dart';
import 'amount_entry_screen.dart';

class SelfTransferScreen extends StatelessWidget {
  const SelfTransferScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Self Transfer"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Transfer from",
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 8),
            _bankTile(
              bankName: "HDFC Bank",
              accountNo: "XXXX 1234",
              isSelected: true,
            ),

            const SizedBox(height: 20),

            // 🔽 ARROW
            const Center(
              child: Icon(Icons.arrow_downward, color: Colors.blue, size: 30),
            ),

            const SizedBox(height: 20),

            // 🔹 TO BANK
            const Text(
              "Transfer to",
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 8),
            _bankTile(
              bankName: "SBI Bank",
              accountNo: "XXXX 5678",
              isSelected: false,
            ),

            const Spacer(),

            // 🔹 NEXT BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  // 👉 Amount Entry Screen પર જાવ
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const AmountEntryScreen(userName: "Self Transfer"),
                    ),
                  );
                },
                child: const Text(
                  "Next",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔹 BANK TILE WIDGET
  Widget _bankTile({
    required String bankName,
    required String accountNo,
    required bool isSelected,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ListTile(
        leading: const Icon(Icons.account_balance, color: Colors.blue),
        title: Text(bankName),
        subtitle: Text(accountNo),
        trailing: isSelected
            ? const Icon(Icons.check_circle, color: Colors.green)
            : null,
      ),
    );
  }
}
