import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:confetti/confetti.dart'; // ⚠️ pubspec.yaml ma 'confetti: ^0.7.0' add karje

class PaymentSuccessScreen extends StatefulWidget {
  final String amount;
  final String receiverName;

  const PaymentSuccessScreen({
    super.key,
    required this.amount,
    required this.receiverName,
  });

  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late ConfettiController _confettiController;
  late String _transactionId;

  @override
  void initState() {
    super.initState();

    _transactionId = _generateTxnId();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _confettiController.play();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );

    _controller.forward();
    HapticFeedback.vibrate();

    // 🕒 4 second pachi automatic Home Screen par pacha java mate
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  String _generateTxnId() {
    var random = Random();
    String id = "";
    for (var i = 0; i < 12; i++) {
      id += random.nextInt(10).toString();
    }
    return id;
  }

  String _currentDateTime() {
    final now = DateTime.now();
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    int hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    String minute = now.minute.toString().padLeft(2, '0');
    String period = now.hour >= 12 ? 'PM' : 'AM';

    return "${now.day} ${months[now.month - 1]} ${now.year}, $hour:$minute $period";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A73E8), Color(0xFF0D47A1)], // Premium Google Blue
          ),
        ),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            // 🎉 Confetti Effect
            ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [Colors.white, Colors.yellow, Colors.lightBlueAccent, Colors.pinkAccent],
              gravity: 0.1,
            ),
            
            // ✅ Fix: Overflow thi bachva mate SingleChildScrollView vapro
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 80), // Top padding
                    
                    // ✅ Animated Check Icon
                    ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
                        height: 100, 
                        width: 100,
                        decoration: const BoxDecoration(
                          color: Colors.white, 
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0, 10))
                          ],
                        ),
                        child: const Icon(Icons.check_rounded, size: 70, color: Color(0xFF1A73E8)),
                      ),
                    ),

                    const SizedBox(height: 30),
                    
                    // 💰 Amount
                    Text(
                      "₹${widget.amount}", 
                      style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold)
                    ),
                    
                    const SizedBox(height: 10),
                    
                    // 👤 Receiver
                    Text(
                      "Paid to ${widget.receiverName}", 
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w400)
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // 📅 Live Date/Time
                    Text(
                      _currentDateTime(), 
                      style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13)
                    ),

                    const SizedBox(height: 40),
                    
                    // 🆔 UPI Transaction ID
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1), 
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.white24)
                      ),
                      child: Column(
                        children: [
                          const Text("UPI TRANSACTION ID", 
                            style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1)),
                          const SizedBox(height: 4),
                          SelectableText(
                            _transactionId, 
                            style: const TextStyle(color: Colors.white, fontSize: 15, fontFamily: 'monospace', fontWeight: FontWeight.bold)
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 60),
                    
                    // 🇮🇳 UPI Footer
                    const Opacity(
                      opacity: 0.6,
                      child: Column(
                        children: [
                          Text("POWERED BY", style: TextStyle(color: Colors.white, fontSize: 8, letterSpacing: 2)),
                          SizedBox(height: 5),
                          Text("UPI SECURE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 3)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40), // Bottom padding
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}