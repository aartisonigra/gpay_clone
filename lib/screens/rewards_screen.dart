import 'package:flutter/material.dart';
import 'package:scratcher/scratcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:confetti/confetti.dart'; // Add this to your pubspec
import 'dart:math';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  late ConfettiController _confettiController;
  // Reward amount: Random ₹1 to ₹10
  final double _rewardAmount = (Random().nextInt(10) + 1).toDouble(); 
  bool _isFinished = false;
  bool _rewardClaimed = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  // 🔥 Database Update Logic
  Future<void> _updateBalance(double amount) async {
    if (_rewardClaimed) return; // Prevent multiple increments
    
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
          'balance': FieldValue.increment(amount),
        });
        setState(() => _rewardClaimed = true);
      } catch (e) {
        debugPrint("Error updating balance: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        title: const Text("Rewards", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: const BackButton(color: Colors.white),
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "You've won a reward!",
                  style: TextStyle(color: Colors.white70, fontSize: 18, letterSpacing: 0.5),
                ),
                const SizedBox(height: 5),
                const Text(
                  "Scratch the card to reveal",
                  style: TextStyle(color: Colors.white38, fontSize: 14),
                ),
                const SizedBox(height: 40),
                
                // --- SCRATCHER WIDGET ---
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Scratcher(
                    brushSize: 50,
                    threshold: 45, // 45% scratch thay etle reveal thase
                    color: const Color(0xFF1A73E8), // GPay Blue Color
                    image: Image.asset(
                      "assets/images/payment_logo.png", // Or any pattern image
                      fit: BoxFit.contain,
                      color: Colors.white.withOpacity(0.1),
                      colorBlendMode: BlendMode.dstIn,
                    ),
                    onThreshold: () {
                      setState(() => _isFinished = true);
                      _confettiController.play();
                      _updateBalance(_rewardAmount);
                    },
                    child: Container(
                      height: 250,
                      width: 250,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blueAccent.withOpacity(0.2),
                            blurRadius: 20,
                            spreadRadius: 5,
                          )
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.stars_rounded, size: 70, color: Colors.amber),
                          const SizedBox(height: 10),
                          const Text("Cashback Won", 
                            style: TextStyle(fontSize: 16, color: Colors.black54, fontWeight: FontWeight.w500)),
                          Text(
                            "₹${_rewardAmount.toInt()}",
                            style: const TextStyle(
                              fontSize: 50, 
                              fontWeight: FontWeight.bold, 
                              color: Color(0xFF1A73E8)
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 50),
                
                // Show Button only when scratched
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 500),
                  opacity: _isFinished ? 1.0 : 0.0,
                  child: ElevatedButton(
                    onPressed: _isFinished ? () => Navigator.pop(context) : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A73E8),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      elevation: 0,
                    ),
                    child: const Text("COLLECT TO BANK", 
                      style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                  ),
                ),
              ],
            ),
          ),

          // Celebration Animation
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
            gravity: 0.1,
          ),
        ],
      ),
    );
  }
}