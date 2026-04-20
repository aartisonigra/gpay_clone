import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PaymentService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Static method jethi tame direct call kari shako
  Future<Map<String, dynamic>> transferMoney({
    required String receiverUid,
    required double amount,
  }) async {
    final String? currentUserUid = FirebaseAuth.instance.currentUser?.uid;

    if (currentUserUid == null) {
      return {'success': false, 'message': 'User not logged in'};
    }

    if (currentUserUid == receiverUid) {
      return {'success': false, 'message': 'Cannot send money to yourself'};
    }

    try {
      // REFERENCES
      DocumentReference senderRef = _db.collection('users').doc(currentUserUid);
      DocumentReference receiverRef = _db.collection('users').doc(receiverUid);
      DocumentReference transRef = _db.collection('transactions').doc();

      // RUN TRANSACTION (More secure than Batch for money)
      return await _db.runTransaction((transaction) async {
        // 1. Get Sender & Receiver Data
        DocumentSnapshot senderSnap = await transaction.get(senderRef);
        DocumentSnapshot receiverSnap = await transaction.get(receiverRef);

        if (!senderSnap.exists) throw "Sender account not found";
        if (!receiverSnap.exists) throw "Receiver account not found";

        double senderBalance = (senderSnap.data() as Map<String, dynamic>)['balance']?.toDouble() ?? 0.0;
        String senderName = (senderSnap.data() as Map<String, dynamic>)['name'] ?? "User";
        String receiverName = (receiverSnap.data() as Map<String, dynamic>)['name'] ?? "Recipient";

        // 2. Balance Check
        if (senderBalance < amount) {
          throw "Insufficient Balance! You have ₹$senderBalance";
        }

        // 3. Perform Updates
        // Minus from Sender
        transaction.update(senderRef, {'balance': senderBalance - amount});
        
        // Plus to Receiver (using increment for safety)
        transaction.update(receiverRef, {'balance': FieldValue.increment(amount)});

        // 4. Create Transaction Record
        transaction.set(transRef, {
          'transactionId': transRef.id,
          'senderId': currentUserUid,
          'senderName': senderName,
          'receiverId': receiverUid,
          'receiverName': receiverName,
          'amount': amount,
          'timestamp': FieldValue.serverTimestamp(),
          'status': 'Success',
          'type': 'Transfer',
        });

        return {
          'success': true, 
          'message': 'Payment of ₹$amount to $receiverName successful!',
          'transactionId': transRef.id
        };
      });

    } catch (e) {
      print("❌ Payment Failed: $e");
      return {'success': false, 'message': e.toString()};
    }
  }
}