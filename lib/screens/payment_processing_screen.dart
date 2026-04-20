import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import '../services/notification_service.dart'; // ✅ Notification Service Import
import 'payment_success_screen.dart'; 

class PaymentProcessingScreen extends StatefulWidget {
  final double amount;
  final String receiverVpa;
  final String upiPin;

  const PaymentProcessingScreen({
    super.key, 
    required this.amount, 
    required this.receiverVpa, 
    required this.upiPin
  });

  @override
  State<PaymentProcessingScreen> createState() => _PaymentProcessingScreenState();
}

class _PaymentProcessingScreenState extends State<PaymentProcessingScreen> {
  String _statusMessage = "Verifying UPI PIN...";

  @override
  void initState() {
    super.initState();
    _startTransaction();
  }

  Future<void> _startTransaction() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      
      // 1. Layer 2: UPI PIN Verification
      await Future.delayed(const Duration(seconds: 1)); 
      
      // Safety Check: Jo doc nathi to transaction fail
      if (!userDoc.exists) {
        _handleFailure("User profile not found. Please re-login.");
        return;
      }

      if (userDoc['upi_pin'].toString() != widget.upiPin) {
        _handleFailure("Incorrect UPI PIN");
        return;
      }

      // 2. Layer 3: Balance Check
      setState(() => _statusMessage = "Checking Bank Balance...");
      await Future.delayed(const Duration(seconds: 1));
      
      double currentBalance = (userDoc['balance'] ?? 0.0).toDouble();
      
      if (currentBalance < widget.amount) {
        _handleFailure("Insufficient Balance");
        return;
      }

      // 3. Layer 5: Settlement (Debit & Credit)
      setState(() => _statusMessage = "Securing Transaction...");
      
      // Transaction Batch vaparvu vadhare safe che
      WriteBatch batch = FirebaseFirestore.instance.batch();

      // Step A: Sender nu balance minus karo
      DocumentReference senderRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
      batch.update(senderRef, {'balance': currentBalance - widget.amount});

      // Step B: Transaction History entry add karo
      DocumentReference txnRef = FirebaseFirestore.instance.collection('transactions').doc();
      batch.set(txnRef, {
        'sender_id': user.uid,
        'receiver_vpa': widget.receiverVpa,
        'amount': widget.amount,
        'status': 'SUCCESS',
        'timestamp': FieldValue.serverTimestamp(),
        'txn_id': "TXN${DateTime.now().millisecondsSinceEpoch}",
      });

      // 🔥 Batch Commit (Banne operation sathe thase)
      await batch.commit();

      // 4. Layer 6: Final Success & Notification ✅
      // Success thaya pachi notification dikhado
      await NotificationService.showPaymentNotification(
        widget.amount.toStringAsFixed(0), 
        widget.receiverVpa
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentSuccessScreen(
              amount: widget.amount.toStringAsFixed(2),
              receiverName: widget.receiverVpa, 
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint("❌ Transaction Error: $e");
      _handleFailure("Network Error. Try again.");
    }
  }

  void _handleFailure(String error) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error), 
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        )
      );
      Navigator.pop(context); // Pacha Payment screen par mokli de
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: Colors.blue, strokeWidth: 5),
            const SizedBox(height: 30),
            Text(_statusMessage, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            const Text("Do not press back or close the app", style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}