import 'package:flutter/material.dart';
import 'RechargePlanSscreen.dart'; // ✅ Ensure this is imported
// import 'pay_amount_screen.dart'; // Optional, if you still need it
import '../models/person_model.dart';

class RechargeScreen extends StatefulWidget {
  final Person user;
  const RechargeScreen({super.key, required this.user});

  @override
  State<RechargeScreen> createState() => _RechargeScreenState();
}

class _RechargeScreenState extends State<RechargeScreen> {
  final TextEditingController _mobileController = TextEditingController();
  bool showProfile = false;

  @override
  void initState() {
    super.initState();
    _mobileController.addListener(() {
      if (!mounted) return;
      setState(() {
        // 10 digit thaya pachi j profile and button batavvu
        showProfile = _mobileController.text.length == 10;
      });
    });

    // Prefill user's phone if it exists
    if (widget.user.phone.isNotEmpty) {
      _mobileController.text = widget.user.phone;
    }
  }

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          "Mobile Recharge",
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // 🔹 Mobile number input
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _mobileController,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              autofocus: true,
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                counterText: "",
                prefixIcon: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 14),
                  child: Text(
                    "🇮🇳 +91 ",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                ),
                hintText: "Enter mobile number",
                hintStyle: TextStyle(color: Colors.grey[600]),
                filled: true,
                fillColor: Colors.white,
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),

          const Spacer(),

          // 🔹 Bottom Profile & Navigation Section
          if (showProfile)
            Container(
              padding: const EdgeInsets.all(24),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10, spreadRadius: 5)
                ]
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.blueAccent,
                    child: CircleAvatar(
                      radius: 37,
                      backgroundImage: widget.user.avatar.contains('http') 
                        ? NetworkImage(widget.user.avatar) as ImageProvider
                        : AssetImage(widget.user.avatar),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Recharging +91 ${_mobileController.text}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Operator: Jio Prepaid", // You can make this dynamic later
                    style: TextStyle(color: Colors.white54, fontSize: 14),
                  ),
                  const SizedBox(height: 30),

                  // 🔹 View Plans Button
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () {
                        // Navigate to Plans Screen instead of Amount Screen
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RechargePlansScreen(
                              operatorName: "Jio Prepaid", 
                              phoneNumber: _mobileController.text,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 5,
                      ),
                      child: const Text(
                        "VIEW PLANS",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.only(bottom: 50),
              child: Text(
                "Please enter 10 digit number to proceed",
                style: TextStyle(color: Colors.white38),
              ),
            ),
        ],
      ),
    );
  }
}