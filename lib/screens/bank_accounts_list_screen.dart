// lib/screens/bank_accounts_list_screen.dart
import 'package:flutter/material.dart';
import 'package:gpay_clone/screens/bank_account_data.dart';
import 'bank_transfer_screen.dart'; // Link new account માટે

class BankAccountsListScreen extends StatelessWidget {
  const BankAccountsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Your Bank Accounts")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: myBankAccounts.length,
              itemBuilder: (context, index) {
                final account = myBankAccounts[index];
                return ListTile(
                  leading: const Icon(Icons.account_balance, color: Colors.blue),
                  title: Text(account.bankName),
                  subtitle: Text("Account: ${account.accountNumber}\nIFSC: ${account.ifsc}"),
                  trailing: const Icon(Icons.check_circle, color: Colors.green),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const BankTransferScreen()),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text("Link New Bank Account"),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
