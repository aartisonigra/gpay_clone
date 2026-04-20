import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth_service.dart'; 
import 'set_upi_pin_screen.dart';

class DebitCardScreen extends StatefulWidget {
  final String bankName;
  const DebitCardScreen({super.key, required this.bankName});

  @override
  State<DebitCardScreen> createState() => _DebitCardScreenState();
}

class _DebitCardScreenState extends State<DebitCardScreen> {
  final TextEditingController _cardController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  // 🚀 Logic to link bank and navigate
  void _verifyAndProceed() async {
    String cardLast6 = _cardController.text.trim();
    String expiry = _expiryController.text.trim();

    // Expiry length check (MM/YY format ma 5 characters hoy)
    if (cardLast6.length == 6 && expiry.length == 5) {
      setState(() => _isLoading = true);

      // AuthService mathi bank linking function call
      bool success = await _authService.linkBankToUser(
        bankName: widget.bankName,
        cardLast6: cardLast6,
        expiry: expiry,
      );

      setState(() => _isLoading = false);

      if (success && mounted) {
        // Step 7: UPI PIN Set karva mate navi screen par java
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SetUpiPinScreen()),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to link bank. Try again."), backgroundColor: Colors.red),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter valid 6 digits and MM/YY"), backgroundColor: Colors.orange),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.bankName, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator(color: Colors.blue)) 
          : SingleChildScrollView( // Scrollable rakhvu jethi keyboard keyboard issue na aave
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                height: MediaQuery.of(context).size.height - 120, // Bottom button fix rakhva mate
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Enter debit card information", 
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    const Text("This is required to link your bank account with UPI.", 
                        style: TextStyle(color: Colors.grey, fontSize: 14)),
                    
                    const SizedBox(height: 40),
                    
                    // --- Card Number Input ---
                    const Text("Last 6 digits of your debit card", 
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    TextField(
                      controller: _cardController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6)
                      ],
                      style: const TextStyle(fontSize: 20, letterSpacing: 4),
                      decoration: const InputDecoration(
                        hintText: "000000",
                        hintStyle: TextStyle(color: Colors.grey, letterSpacing: 4),
                        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.blue, width: 2)),
                      ),
                    ),
                    
                    const SizedBox(height: 30),
                    
                    // --- Expiry Date Input ---
                    const Text("Expiry Date", 
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    SizedBox(
                      width: 120,
                      child: TextField(
                        controller: _expiryController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                          _ExpiryDateFormatter(), 
                        ],
                        style: const TextStyle(fontSize: 20),
                        decoration: const InputDecoration(
                          hintText: "MM/YY",
                          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.blue, width: 2)),
                        ),
                      ),
                    ),
                    
                    const Spacer(),
                    
                    // --- Proceed Button ---
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _verifyAndProceed,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A73E8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: const Text("PROCEED", 
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }
}

// 🛠️ Custom Formatter for MM/YY
class _ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text;
    if (newValue.selection.baseOffset == 0) return newValue;
    
    var buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      var nonZeroIndex = i + 1;
      if (nonZeroIndex % 2 == 0 && nonZeroIndex != text.length) {
        buffer.write('/');
      }
    }
    
    var string = buffer.toString();
    return newValue.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}