import 'package:flutter/material.dart';

class CheckBalanceScreen extends StatefulWidget {
  const CheckBalanceScreen({super.key});

  @override
  State<CheckBalanceScreen> createState() => _CheckBalanceScreenState();
}

class _CheckBalanceScreenState extends State<CheckBalanceScreen> {
  final TextEditingController _pinController = TextEditingController();
  bool isPinEntered = false;
  bool isLoading = false;
  bool showBalance = false;
  String balance = "₹52,340.00"; // Example demo balance

  void _submitPin() {
    if (_pinController.text.length == 4) {
      setState(() {
        isPinEntered = true;
        isLoading = true;
      });

      // Simulate bank processing delay
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            isLoading = false;
            showBalance = true;
          });
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter a valid 4-digit PIN")),
      );
    }
  }

  void _resetScreen() {
    setState(() {
      isPinEntered = false;
      isLoading = false;
      showBalance = false;
      _pinController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Check Balance", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: !isPinEntered
              ? _buildPinEntry()
              : isLoading
                  ? _buildLoading()
                  : _buildBalance(),
        ),
      ),
    );
  }

  // ================= PIN ENTRY =================
  Widget _buildPinEntry() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Enter your 4-digit UPI PIN",
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: 150,
          child: TextField(
            controller: _pinController,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            style: const TextStyle(
              color: Colors.white,
              letterSpacing: 10,
              fontSize: 24,
            ),
            textAlign: TextAlign.center,
            decoration: const InputDecoration(
              counterText: "",
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.white54),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.blue),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _submitPin,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
          child: const Text("Submit PIN"),
        ),
      ],
    );
  }

  // ================= LOADING =================
  Widget _buildLoading() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        CircularProgressIndicator(color: Colors.blue),
        SizedBox(height: 20),
        Text(
          "Fetching your balance...",
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
      ],
    );
  }

  // ================= BALANCE DISPLAY =================
  Widget _buildBalance() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Savings Account - XXXX 1234",
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
        const SizedBox(height: 10),
        Text(
          balance,
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 30),
        const Icon(Icons.check_circle, color: Colors.green, size: 50),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _resetScreen,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
          child: const Text("Check Again"),
        ),
      ],
    );
  }
}
