import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 🔥 1. USER PROFILE SETUP
  Future<void> createUserProfile(User user) async {
    try {
      final userDoc = _db.collection('users').doc(user.uid);
      final doc = await userDoc.get();

      if (!doc.exists) {
        await userDoc.set({
          'uid': user.uid,
          'name': user.displayName ?? "Aarti Sonigra", 
          'email': user.email,
          'phone': user.phoneNumber ?? "",
          'balance': 5000.0, // Default starting balance
          'createdAt': FieldValue.serverTimestamp(),
          'upi_id': "${user.phoneNumber?.replaceAll('+', '') ?? 'user'}@okaxis", 
          'photoUrl': user.photoURL ?? "",
        });
        print("✅ New User Created with ₹5000");
      } else {
        print("👋 Welcome Back! User already exists.");
      }
    } catch (e) {
      print("❌ Error creating profile: $e");
    }
  }

  // 💰 2. UPDATE WALLET BALANCE
  Future<void> updateBalance(String uid, double newBalance) async {
    try {
      await _db.collection('users').doc(uid).set({
        'balance': newBalance,
        'last_updated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true)); // Use merge to prevent overwriting other fields
      
      print("✅ Balance Updated to: ₹$newBalance");
    } catch (e) {
      print("❌ Firestore Update Error: $e");
    }
  }

  // 📱 3. PROCESS MOBILE RECHARGE (Navu Function)
  // Aa function balance check karse, minus karse ane record rakhse.
  Future<bool> processRecharge({
    required String uid,
    required double currentBalance,
    required double rechargeAmount,
    required String phoneNumber,
    required String operator,
  }) async {
    try {
      if (currentBalance < rechargeAmount) {
        print("❌ Insufficient Balance");
        return false;
      }

      double updatedBalance = currentBalance - rechargeAmount;

      // 1. User nu balance update karo
      await updateBalance(uid, updatedBalance);

      // 2. Transaction record karo
      await recordTransaction(
        senderId: uid,
        receiverName: "Recharge: $phoneNumber ($operator)",
        amount: rechargeAmount,
        status: "SUCCESS",
        type: "DEBIT",
      );

      print("✅ Recharge Processed Successfully");
      return true;
    } catch (e) {
      print("❌ Recharge Error: $e");
      return false;
    }
  }

  // 💳 4. SAVE DEBIT/CREDIT CARD
  Future<void> saveUserCard({
    required String uid,
    required String cardNumber,
    required String expiryDate,
    required String cvv,
    required String cardHolderName,
  }) async {
    try {
      await _db.collection('users').doc(uid).collection('cards').add({
        'cardNumber': cardNumber, 
        'expiryDate': expiryDate,
        'cardHolderName': cardHolderName,
        'cvv': cvv,
        'cardType': _getCardType(cardNumber),
        'createdAt': FieldValue.serverTimestamp(),
      });
      print("✅ Card details saved successfully!");
    } catch (e) {
      print("❌ Error saving card: $e");
      rethrow;
    }
  }

  // 🔄 5. GET USER DATA (Real-time stream)
  Stream<DocumentSnapshot> getUserStream(String uid) {
    return _db.collection('users').doc(uid).snapshots();
  }

  // 📝 6. RECORD TRANSACTION (Updated with Type)
  Future<void> recordTransaction({
    required String senderId,
    required String receiverName,
    required double amount,
    required String status,
    String type = "DEBIT", // DEBIT or CREDIT
  }) async {
    try {
      await _db.collection('transactions').add({
        'senderId': senderId,
        'receiverName': receiverName,
        'amount': amount,
        'status': status,
        'type': type,
        'timestamp': FieldValue.serverTimestamp(),
      });
      print("✅ Transaction recorded successfully");
    } catch (e) {
      print("❌ Error recording transaction: $e");
    }
  }

  // Helper function to check Card Type
  String _getCardType(String number) {
    if (number.startsWith('4')) return 'Visa';
    if (number.startsWith('5')) return 'MasterCard';
    return 'Debit Card';
  }
}