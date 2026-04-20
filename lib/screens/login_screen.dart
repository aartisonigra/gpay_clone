import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../routes.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart'; // ✅ DatabaseService import kari

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controllers
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  
  final AuthService _authService = AuthService(); 
  final DatabaseService _dbService = DatabaseService(); // ✅ Service initialize kari
  
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _otpSent = false; 

  // ================= 📱 PHONE OTP LOGIC =================
  Future<void> _handleSendOTP() async {
    if (_phoneController.text.length < 10) {
      _showError("Meherbani kari ne valid mobile number nakho.");
      return;
    }

    setState(() => _isLoading = true);
    String fullPhone = "+91${_phoneController.text.trim()}";

    await _authService.sendOTP(fullPhone, (verificationId) {
      if (mounted) {
        setState(() {
          _otpSent = true;
          _isLoading = false;
        });
      }
    });
  }

  Future<void> _handleVerifyOTP() async {
    if (_otpController.text.length < 6) {
      _showError("6-digit no verification code nakho.");
      return;
    }

    setState(() => _isLoading = true);
    User? user = await _authService.verifyOTP(_otpController.text.trim());

    if (user != null) {
      debugPrint("✅ Phone Login Success: ${user.phoneNumber}");
      
      // 🔥 STEP 1: Firestore Profile Create karo
      await _dbService.createUserProfile(user);

      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      }
    } else {
      if (mounted) setState(() => _isLoading = false);
      _showError("Khoto code, fari prayatna karo.");
    }
  }

  // ================= 📧 EMAIL LOGIN LOGIC =================
  Future<void> _handleEmailLogin() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showError("Meherbani kari ne Email ane Password nakho.");
      return;
    }
    setState(() => _isLoading = true);
    User? user = await _authService.login(_emailController.text.trim(), _passwordController.text.trim());
    
    if (user != null) {
      // 🔥 STEP 1: Firestore Profile Create karo
      await _dbService.createUserProfile(user);

      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      }
    } else {
      if (mounted) setState(() => _isLoading = false);
      _showError("Email ke Password khoto che.");
    }
  }

  // ================= 🌐 GOOGLE LOGIN LOGIC =================
  Future<void> _handleGoogleLogin() async {
    setState(() => _isLoading = true);
    User? user = await _authService.signInWithGoogle();
    
    if (user != null) {
      // 🔥 STEP 1: Firestore Profile Create karo
      await _dbService.createUserProfile(user);

      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      }
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F7),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // LOGO SECTION
                Container(
                  height: 80, width: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A73E8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 40),
                ),
                const SizedBox(height: 20),
                const Text("GPay Clone", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 30),

                // --- MAIN INPUT AREA ---
                if (!_otpSent) ...[
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    decoration: InputDecoration(
                      labelText: "Mobile Number",
                      prefixText: "+91 ",
                      counterText: "",
                      filled: true, fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _handleSendOTP,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A73E8),
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("GET OTP", style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(height: 25),
                  const Text("OR Use Email", style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      labelText: "Email",
                      prefixIcon: const Icon(Icons.email_outlined),
                      filled: true, fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: "Password",
                      prefixIcon: const Icon(Icons.lock_outline),
                      filled: true, fillColor: Colors.white,
                      suffixIcon: IconButton(
                        icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _handleEmailLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black87,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text("LOGIN WITH EMAIL", style: TextStyle(color: Colors.white)),
                  ),
                ] else ...[
                  const Text("Verification Code", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24, letterSpacing: 15, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      hintText: "------",
                      counterText: "",
                      filled: true, fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _handleVerifyOTP,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text("VERIFY & CONTINUE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _otpSent = false),
                    child: const Text("Back to Mobile Number"),
                  ),
                ],

                const SizedBox(height: 25),
                const Text("OR", style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 20),

                OutlinedButton.icon(
                  onPressed: _isLoading ? null : _handleGoogleLogin,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  icon: const Icon(Icons.g_mobiledata, size: 30, color: Colors.red),
                  label: const Text("Sign in with Google", style: TextStyle(color: Colors.black)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}