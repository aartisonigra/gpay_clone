import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart'; 
import '../models/person_model.dart';
import 'payment_success_screen.dart';
import '../services/notification_service.dart';

class PayAmountScreen extends StatefulWidget {
  final Person user;
  const PayAmountScreen({super.key, required this.user});

  @override
  State<PayAmountScreen> createState() => _PayAmountScreenState();
}

class _PayAmountScreenState extends State<PayAmountScreen> {
  final TextEditingController _amountController = TextEditingController();
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  
  final List<int> _pin = [];
  bool _isProcessing = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  // --- 🛡️ FRAUD DETECTION & LOCATION LOGIC ---
  Future<Position?> _getCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return null;
      }
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 5),
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> _checkAndProcessPayment() async {
    if (_amountController.text.isEmpty) {
      _showError("Please enter an amount");
      return;
    }

    double amount = double.tryParse(_amountController.text) ?? 0;
    if (amount <= 0) {
      _showError("Invalid amount");
      return;
    }

    setState(() => _isProcessing = true);

    // 1. Unusual Amount Check (Security Policy)
    if (amount > 50000) {
      setState(() => _isProcessing = false);
      _showFraudAlert("⚠️ Unusual high amount detected. Are you sure you want to proceed?");
      return;
    }

    // 2. Location Check (Fraud Detection)
    Position? position = await _getCurrentLocation();
    if (position != null) {
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
        String currentCity = placemarks[0].locality ?? "";
        
        // Home city restriction (Surat)
        if (currentCity != "Surat" && currentCity.isNotEmpty) {
          setState(() => _isProcessing = false);
          _showFraudAlert("🚨 Suspicious transaction! Detected from $currentCity instead of your home city.");
          return;
        }
      } catch (e) {
        debugPrint("Geocoding error: $e");
      }
    }

    setState(() => _isProcessing = false);
    _showPinSheet();
  }

  void _showFraudAlert(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Security Alert 🚨", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
        content: Text(message, style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL", style: TextStyle(color: Colors.white38))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            onPressed: () {
              Navigator.pop(context);
              _showPinSheet(); 
            },
            child: const Text("STILL PROCEED", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --- 💸 CORE TRANSACTION LOGIC ---
  Future<void> _processPayment() async {
    double amount = double.parse(_amountController.text);
    if (mounted) setState(() => _isProcessing = true);

    try {
      Position? position = await _getCurrentLocation();
      final senderRef = _db.collection('users').doc(_currentUser!.uid);
      final receiverRef = _db.collection('users').doc(widget.user.uid);

      await _db.runTransaction((transaction) async {
        DocumentSnapshot senderSnap = await transaction.get(senderRef);
        
        if (!senderSnap.exists) throw "Sender account not found!";

        double senderBalance = (senderSnap.get('balance') ?? 0.0).toDouble();
        if (senderBalance < amount) throw "Insufficient balance!";

        // 1. Deduct from Sender
        transaction.update(senderRef, {'balance': senderBalance - amount});

        // 2. Add to Receiver (Using Set with Merge to prevent "not-found" errors)
        transaction.set(receiverRef, {
          'balance': FieldValue.increment(amount),
          'last_received_from': _currentUser!.uid,
        }, SetOptions(merge: true));

        // 3. Log Transaction
        DocumentReference txRef = _db.collection('transactions').doc();
        transaction.set(txRef, {
          'senderId': _currentUser!.uid,
          'receiverId': widget.user.uid,
          'senderName': senderSnap.get('name') ?? "AARTI SONIGRA",
          'receiverName': widget.user.name,
          'amount': amount,
          'timestamp': FieldValue.serverTimestamp(),
          'status': 'Success',
          'location': {
            'lat': position?.latitude,
            'lng': position?.longitude,
          }
        });
      });

      // 🔔 Trigger Notification
      await NotificationService.showPaymentNotification(amount.toStringAsFixed(2), widget.user.name);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentSuccessScreen(
              amount: amount.toStringAsFixed(2), 
              receiverName: widget.user.name
            ),
          ),
        );
      }
    } catch (e) {
      _showError("Transaction Failed: $e");
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _showPinSheet() {
    _pin.clear();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF121212),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.fromLTRB(25, 30, 25, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("ENTER 6-DIGIT UPI PIN", style: TextStyle(color: Colors.white54, fontSize: 12, letterSpacing: 2, fontWeight: FontWeight.bold)),
              const SizedBox(height: 35),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(6, (i) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  height: 15, width: 15,
                  decoration: BoxDecoration(
                    color: i < _pin.length ? Colors.purpleAccent : Colors.white.withOpacity(0.1), 
                    shape: BoxShape.circle,
                    boxShadow: i < _pin.length ? [BoxShadow(color: Colors.purpleAccent.withOpacity(0.5), blurRadius: 10)] : []
                  ),
                )),
              ),
              const SizedBox(height: 45),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 12,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 1.6),
                itemBuilder: (_, index) {
                  String val = (index < 9) ? "${index + 1}" : (index == 10 ? "0" : (index == 11 ? "⌫" : ""));
                  if (index == 9) return const SizedBox();
                  return InkWell(
                    onTap: () {
                      setModalState(() {
                        if (val == "⌫") { if (_pin.isNotEmpty) _pin.removeLast(); }
                        else if (_pin.length < 6) { _pin.add(int.parse(val)); }
                        
                        if (_pin.length == 6) {
                          Navigator.pop(context);
                          if (_pin.join() == "123456") { _processPayment(); } 
                          else { _showError("Invalid UPI PIN. Please try again."); }
                        }
                      });
                    },
                    child: Center(child: Text(val, style: const TextStyle(fontSize: 30, color: Colors.white, fontWeight: FontWeight.w400))),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent, 
        elevation: 0, 
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        title: const Text("Secure Payment", style: TextStyle(color: Colors.white70, fontSize: 16)),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 30),
                  Hero(
                    tag: widget.user.uid,
                    child: CircleAvatar(
                      radius: 48,
                      backgroundImage: widget.user.avatar != null ? AssetImage(widget.user.avatar!) : null,
                      backgroundColor: Colors.blueGrey.shade900,
                      child: widget.user.avatar == null ? const Icon(Icons.person, size: 45, color: Colors.white24) : null,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text("Paying ${widget.user.name}", style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(widget.user.phone ?? "+91 XXXXX XXXXX", style: const TextStyle(color: Colors.white38, fontSize: 14)),
                  const SizedBox(height: 80),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text("₹", style: TextStyle(fontSize: 45, color: Colors.white, fontWeight: FontWeight.w300)),
                      const SizedBox(width: 10),
                      IntrinsicWidth(
                        child: TextField(
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          autofocus: true,
                          style: const TextStyle(fontSize: 65, color: Colors.white, fontWeight: FontWeight.bold),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: "0",
                            hintStyle: TextStyle(color: Colors.white10)
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // --- BOTTOM ACTION AREA ---
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black, Colors.purple.withOpacity(0.05)])
            ),
            child: Column(
              children: [
                ElevatedButton(
                  onPressed: _isProcessing ? null : _checkAndProcessPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purpleAccent,
                    disabledBackgroundColor: Colors.purpleAccent.withOpacity(0.3),
                    minimumSize: const Size(double.infinity, 65),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                    elevation: 10,
                    shadowColor: Colors.purpleAccent.withOpacity(0.4)
                  ),
                  child: _isProcessing 
                    ? const SizedBox(height: 25, width: 25, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                    : const Text("PROCEED TO PAY", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2)),
                ),
                const SizedBox(height: 20),
                const Text(
                  "AARTI SONIGRA — 202303103510292",
                  style: TextStyle(color: Colors.white12, fontSize: 11, letterSpacing: 0.5),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}