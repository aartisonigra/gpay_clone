import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  String? _verificationId;

  // Real-time auth state updates
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  // ================= 🛠️ FIRESTORE USER SYNC (AUTO-FIX LOGIC) =================
  Future<void> _syncUserToFirestore(User user, {String? phoneNumber, String? name}) async {
    try {
      DocumentReference userDoc = _db.collection('users').doc(user.uid);
      var docSnapshot = await userDoc.get();

      // 🔥 AUTO-FIX: Jo document exists na kartu hoy to j banavo
      if (!docSnapshot.exists) {
        await userDoc.set({
          'uid': user.uid,
          'name': name ?? user.displayName ?? "User",
          'email': user.email ?? "",
          'phone': phoneNumber ?? user.phoneNumber ?? "",
          'photoUrl': user.photoURL ?? "",
          'balance': 5000.0, // Default testing balance
          'upi_pin': "1234", // Default PIN
          'is_bank_linked': false,
          'is_upi_set': true, 
          'bank_name': "",
          'upi_id': "",
          'createdAt': FieldValue.serverTimestamp(),
        });
        debugPrint("✅ Firestore: New User Document Created Automatically for ${user.uid}");
      } else {
        debugPrint("ℹ️ Firestore: User document already exists.");
      }
    } catch (e) {
      debugPrint("❌ Firestore Sync Error: $e");
    }
  }

  // ================= 🏦 BANK LINKING LOGIC =================
  Future<bool> linkBankToUser({
    required String bankName, 
    required String cardLast6, 
    required String expiry
  }) async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        DocumentSnapshot userDoc = await _db.collection('users').doc(user.uid).get();
        
        // Safety check: Jo link karta pehla doc delete thai gayo hoy to pacho banavo
        if (!userDoc.exists) {
          await _syncUserToFirestore(user);
        }

        String nameField = userDoc.exists ? (userDoc.get('name') ?? "user") : "user";
        String namePart = nameField.toString().split(' ')[0].toLowerCase();
        String randomSuffix = user.uid.substring(user.uid.length - 4);
        String upiId = "$namePart$randomSuffix@okaxis";

        await _db.collection('users').doc(user.uid).update({
          'bank_name': bankName,
          'is_bank_linked': true,
          'upi_id': upiId,
          'card_verified': true, 
        });

        debugPrint("✅ Bank Linked: $bankName | UPI ID: $upiId");
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("❌ Bank Linking Error: $e");
      return false;
    }
  }

  // ================= 📧 EMAIL LOGIN & SIGNUP (UPDATED) =================
  Future<User?> signUp(String email, String password, String name) async {
    try {
      UserCredential cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      if (cred.user != null) {
        await cred.user!.updateDisplayName(name);
        // Signup par Firestore ma doc banavvu
        await _syncUserToFirestore(cred.user!, name: name);
      }
      return cred.user;
    } catch (e) { 
      debugPrint("❌ Sign Up Error: $e");
      return null; 
    }
  }

  Future<User?> login(String email, String password) async {
    try {
      UserCredential cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
      
      // ✨ MAGIC PART: Login karta j check thase, doc hase to thik, na hoy to banavi deshe
      if (cred.user != null) {
        await _syncUserToFirestore(cred.user!);
      }
      return cred.user;
    } catch (e) { 
      debugPrint("❌ Login Error: $e");
      return null; 
    }
  }

  // ================= 🌐 GOOGLE SIGN IN =================
  Future<User?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      UserCredential userCredential = await _auth.signInWithCredential(credential);
      if (userCredential.user != null) {
        await _syncUserToFirestore(userCredential.user!);
      }
      return userCredential.user;
    } catch (e) {
      debugPrint('❌ Google Sign-In Error: $e');
      return null;
    }
  }

  // ================= 📱 PHONE AUTH (OTP) =================
  Future<void> sendOTP(String phoneNumber, Function(String) onCodeSent) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          UserCredential userCredential = await _auth.signInWithCredential(credential);
          if (userCredential.user != null) await _syncUserToFirestore(userCredential.user!);
        },
        verificationFailed: (e) => debugPrint("❌ Phone Fail: ${e.message}"),
        codeSent: (String vid, int? resend) {
          _verificationId = vid;
          onCodeSent(vid);
        },
        codeAutoRetrievalTimeout: (vid) => _verificationId = vid,
      );
    } catch (e) { debugPrint("❌ OTP Error: $e"); }
  }

  Future<User?> verifyOTP(String smsCode) async {
    try {
      if (_verificationId == null) return null;
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: smsCode,
      );
      UserCredential userCredential = await _auth.signInWithCredential(credential);
      if (userCredential.user != null) await _syncUserToFirestore(userCredential.user!);
      return userCredential.user;
    } catch (e) { return null; }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
    debugPrint("✅ Logged Out");
  }
}