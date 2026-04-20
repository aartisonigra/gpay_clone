import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SetUpiPinScreen extends StatefulWidget {
  const SetUpiPinScreen({super.key});

  @override
  State<SetUpiPinScreen> createState() => _SetUpiPinScreenState();
}

class _SetUpiPinScreenState extends State<SetUpiPinScreen> {
  final List<int> _pin = [];
  bool _isLoading = false;

  void _onKeyTap(String val) {
    if (_pin.length < 6) {
      setState(() => _pin.add(int.parse(val)));
    }
    if (_pin.length == 6) {
      _savePinToFirebase();
    }
  }

  // 🔥 Firebase mā UPI PIN save karva mate
  void _savePinToFirebase() async {
    setState(() => _isLoading = true);
    
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Firestore ma user na document ma pin save thase
        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
          'upiPin': _pin.join(), // PIN ne string tarike save karva
          'isUpiSet': true,
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("UPI PIN Set Successfully!"), backgroundColor: Colors.green),
          );
          // Badhi screen clear kari ne direct Home par java mate
          Navigator.popUntil(context, (route) => route.isFirst);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A), 
      body: Column(
        children: [
          const SizedBox(height: 80),
          const Text("SET 6-DIGIT UPI PIN", 
            style: TextStyle(color: Colors.white, fontSize: 16, letterSpacing: 2, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text("This PIN will be used for all payments", 
            style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 60),
          
          // 6 Dots for PIN
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(6, (index) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              height: 16, width: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: index < _pin.length ? Colors.blueAccent : Colors.white10,
                border: Border.all(color: index < _pin.length ? Colors.blueAccent : Colors.white24)
              ),
            )),
          ),

          const SizedBox(height: 40),
          if (_isLoading) const CircularProgressIndicator(color: Colors.blueAccent),
          
          const Spacer(),
          
          // Custom Number Pad
          Container(
            padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
            decoration: const BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30))
            ),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, 
                childAspectRatio: 1.8
              ),
              itemCount: 12,
              itemBuilder: (context, index) {
                String label = "";
                if (index < 9) {
                  label = "${index + 1}";
                } else if (index == 10) label = "0";
                else if (index == 11) label = "⌫";

                if (index == 9) return const SizedBox();

                return InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    if (label == "⌫") {
                      if (_pin.isNotEmpty) setState(() => _pin.removeLast());
                    } else {
                      _onKeyTap(label);
                    }
                  },
                  child: Center(child: Text(label, 
                    style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w500))),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}