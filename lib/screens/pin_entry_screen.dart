import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontWeight, HapticFeedback, Offset;
import 'pay_amount_screen.dart';
import 'check_balance_screen.dart';

class PinEntryScreen extends StatefulWidget {
  final String userName;
  const PinEntryScreen({super.key, required this.userName});

  @override
  State<PinEntryScreen> createState() => _PinEntryScreenState();
}

class _PinEntryScreenState extends State<PinEntryScreen> {
  String pin = "";

  void _handleKeyPress(String value) {
    HapticFeedback.mediumImpact();

    if (value == "<") {
      if (pin.isNotEmpty) {
        setState(() {
          pin = pin.substring(0, pin.length - 1);
        });
      }
      return;
    }

    if (pin.length < 6 && value != "<") {
      setState(() {
        pin += value;
      });
    }

    // ---------------- 6-Digit PIN Completed ----------------
    if (pin.length == 6) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (widget.userName == "Bank Balance Check") {
          // Balance check
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const CheckBalanceScreen()),
          );
        } else {
          // Payment
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => PinEntryScreen(userName: widget.userName),
            ),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Enter UPI PIN"),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          const SizedBox(height: 40),
          Text(
            widget.userName == "Bank Balance Check"
                ? "Check your bank balance"
                : "Sending money to ${widget.userName}",
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),

          // ---------------- PIN DOTS ----------------
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              6,
              (index) => Container(
                margin: const EdgeInsets.all(8),
                width: 15,
                height: 15,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: index < pin.length ? Colors.black : Colors.grey[300],
                ),
              ),
            ),
          ),
          const Spacer(),
          _buildNumPad(),
        ],
      ),
    );
  }

  Widget _buildNumPad() {
    return Container(
      color: Colors.grey[100],
      child: GridView.builder(
        shrinkWrap: true,
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 1.5,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: 12,
        itemBuilder: (context, index) {
          String val = "";
          if (index < 9) val = "${index + 1}";
          if (index == 9) val = ""; // Empty space
          if (index == 10) val = "0";
          if (index == 11) val = "<"; // Backspace

          return InkWell(
            onTap: val.isEmpty ? null : () => _handleKeyPress(val),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade300,
                    blurRadius: 4,
                    offset: const Offset(2, 2),
                  )
                ],
              ),
              child: Center(
                child: val == "<"
                    ? const Icon(Icons.backspace)
                    : Text(
                        val,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}
