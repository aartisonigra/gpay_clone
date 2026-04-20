import 'dart:async';
import 'package:flutter/material.dart';

class LinkingAnimationScreen extends StatefulWidget {
  final String bankName;
  const LinkingAnimationScreen({super.key, required this.bankName});

  @override
  State<LinkingAnimationScreen> createState() => _LinkingAnimationScreenState();
}

class _LinkingAnimationScreenState extends State<LinkingAnimationScreen> {
  @override
  void initState() {
    super.initState();
    // ⏳ 3 second pachi automatic back thai jase (ke success screen par jase)
    Timer(const Duration(seconds: 3), () {
      Navigator.pop(context); 
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("${widget.bankName} Linked Successfully!")),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: Colors.blueAccent),
            const SizedBox(height: 30),
            Text(
              "Finding your ${widget.bankName} account",
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Verifying mobile number with bank...",
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}