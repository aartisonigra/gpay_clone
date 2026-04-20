import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class BankTransferScreen extends StatefulWidget {
  const BankTransferScreen({super.key});

  @override
  State<BankTransferScreen> createState() => _BankTransferScreenState();
}

class _BankTransferScreenState extends State<BankTransferScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final TextEditingController _accountController = TextEditingController();
  final TextEditingController _reAccountController = TextEditingController();
  final TextEditingController _ifscController = TextEditingController();
  final TextEditingController _recipientController = TextEditingController();
  final TextEditingController _amountController = TextEditingController(); // Navi amount controller

  @override
  void dispose() {
    _accountController.dispose();
    _reAccountController.dispose();
    _ifscController.dispose();
    _recipientController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  // 🔥 MAIN LOGIC: Paisa Transfer Karva Mate
  Future<void> _processTransfer() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final user = FirebaseAuth.instance.currentUser;
    final double transferAmount = double.parse(_amountController.text);
    final userDoc = FirebaseFirestore.instance.collection('users').doc(user?.uid);

    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(userDoc);
        if (!snapshot.exists) throw Exception("User profile not found!");

        double currentBalance = (snapshot.data() as Map<String, dynamic>)['balance'] ?? 0.0;

        if (currentBalance < transferAmount) {
          throw Exception("Insufficient balance! Tamari pase ₹$currentBalance che.");
        }

        // 1. User nu balance update karo
        transaction.update(userDoc, {'balance': currentBalance - transferAmount});

        // 2. Transaction collection ma entry nakho
        DocumentReference transRef = FirebaseFirestore.instance.collection('transactions').doc();
        transaction.set(transRef, {
          'userId': user?.uid,
          'amount': transferAmount,
          'type': 'Bank Transfer',
          'recipientName': _recipientController.text,
          'accountNumber': _accountController.text,
          'ifsc': _ifscController.text.toUpperCase(),
          'timestamp': FieldValue.serverTimestamp(),
          'status': 'Success',
        });
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Transfer Successful!"), backgroundColor: Colors.green),
        );
        Navigator.pop(context); // Home screen par pacha jav mate
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Enter Bank Details"),
        backgroundColor: Colors.blue[800],
        elevation: 0,
      ),
      body: SingleChildScrollView( // Keyboard open thay to overflow na thay etle
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(_accountController, "Bank Account Number", Icons.account_balance, isNumber: true),
              const SizedBox(height: 15),
              _buildTextField(_reAccountController, "Re-enter Account Number", Icons.account_balance, isNumber: true, isConfirm: true),
              const SizedBox(height: 15),
              _buildTextField(_ifscController, "IFSC Code", Icons.pin, isCaps: true),
              const SizedBox(height: 15),
              _buildTextField(_recipientController, "Recipient Name", Icons.person),
              const SizedBox(height: 15),
              
              // 💰 Amount Field: Ketla paisa mokalva che?
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Enter Amount (₹)",
                  prefixIcon: const Icon(Icons.currency_rupee, color: Colors.green),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return "Paisa lakho";
                  if (double.tryParse(value) == null || double.parse(value) <= 0) return "Valid amount lakho";
                  return null;
                },
              ),
              
              const SizedBox(height: 40),
              
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _processTransfer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[800],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Continue", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  // --- Helper Widget to Keep Code Clean ---
  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isNumber = false, bool isConfirm = false, bool isCaps = false}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      textCapitalization: isCaps ? TextCapitalization.characters : TextCapitalization.none,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return "$label enter karo";
        if (isConfirm && value != _accountController.text) return "Account numbers do not match";
        return null;
      },
    );
  }
}