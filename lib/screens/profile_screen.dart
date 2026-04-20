import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

// --- Screens ---
import 'my_qr_screen.dart'; 
import 'add_card_screen.dart'; 
import 'my_cards_screen.dart';
import 'bank_accounts_screen.dart';
import 'upi_lite_screen.dart'; 

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final currentUser = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  bool _isEditing = false;
  final TextEditingController _nameController = TextEditingController();
  XFile? _pickedImage;

  // Language State
  String currentLanguage = "English"; 

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // Translation Helper
  String _t(String en, String gu) {
    return currentLanguage == "Gujarati" ? gu : en;
  }

  // Language Selector Bottom Sheet
  void _showLanguageDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 20),
            Text(_t("Select Language", "ભાષા પસંદ કરો"), 
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            _buildLangOption("English", "English"),
            _buildLangOption("Gujarati (ગુજરાતી)", "Gujarati"),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLangOption(String label, String langCode) {
    bool isSelected = currentLanguage == langCode;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 30),
      title: Text(label, style: TextStyle(color: isSelected ? Colors.blueAccent : Colors.white70)),
      trailing: isSelected ? const Icon(Icons.check_circle, color: Colors.blueAccent) : null,
      onTap: () {
        setState(() { currentLanguage = langCode; });
        Navigator.pop(context);
      },
    );
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (image != null) {
      setState(() => _pickedImage = image);
      // અહિંયા તમે Firebase Storage માં અપલોડ કરવાનું લોજિક પણ ઉમેરી શકો છો
    }
  }

  void _updateName() async {
    if (_nameController.text.trim().isEmpty) return;
    try {
      await _db.collection('users').doc(currentUser!.uid).update({
        'name': _nameController.text.trim(),
      });
      setState(() => _isEditing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_t("Name updated successfully!", "નામ સફળતાપૂર્વક અપડેટ થયું!")), backgroundColor: Colors.green)
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  void _handleLogout(BuildContext context) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text(_t("Sign Out", "સાઇન આઉટ"), style: const TextStyle(color: Colors.white)),
        content: Text(_t("Are you sure you want to logout?", "શું તમે ખરેખર લોગ આઉટ કરવા માંગો છો?"), style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(_t("Cancel", "રદ કરો"))),
          TextButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (mounted) {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Back to Login/Home
              }
            }, 
            child: const Text("Logout", style: TextStyle(color: Colors.redAccent))
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String uid = currentUser?.uid ?? "";

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.qr_code_2_rounded, color: Colors.white), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyQrScreen()))),
          IconButton(icon: const Icon(Icons.more_vert, color: Colors.white), onPressed: () {}),
        ],
      ),
      body: uid.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<DocumentSnapshot>(
              stream: _db.collection('users').doc(uid).snapshots(),
              builder: (context, snapshot) {
                String name = "Aarti Sonigra";
                String upiId = "generating...";
                String? photoUrl = currentUser?.photoURL;

                if (snapshot.hasData && snapshot.data!.exists) {
                  var data = snapshot.data!.data() as Map<String, dynamic>;
                  name = data['name'] ?? name;
                  upiId = data['upi_id'] ?? "${name.toLowerCase().replaceAll(' ', '')}@okaxis";
                  if (!_isEditing) _nameController.text = name;
                }

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      // --- PROFILE HEADER ---
                      Center(
                        child: Column(
                          children: [
                            Stack(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.blueAccent.withOpacity(0.5), width: 2)),
                                  child: CircleAvatar(
                                    radius: 50,
                                    backgroundColor: Colors.grey[900],
                                    backgroundImage: _pickedImage != null 
                                      ? FileImage(File(_pickedImage!.path)) 
                                      : (photoUrl != null ? NetworkImage(photoUrl) : null) as ImageProvider?,
                                    child: (_pickedImage == null && photoUrl == null)
                                        ? const Icon(Icons.person, color: Colors.white38, size: 50)
                                        : null,
                                  ),
                                ),
                                Positioned(
                                  bottom: 0, right: 0,
                                  child: GestureDetector(
                                    onTap: _pickImage,
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: const BoxDecoration(color: Colors.blueAccent, shape: BoxShape.circle),
                                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _isEditing 
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(width: 200, child: TextField(controller: _nameController, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold), decoration: const InputDecoration(focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.blueAccent))))),
                                    IconButton(onPressed: _updateName, icon: const Icon(Icons.check_circle, color: Colors.greenAccent)),
                                  ],
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const SizedBox(width: 40),
                                    Text(name, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                                    IconButton(onPressed: () => setState(() => _isEditing = true), icon: const Icon(Icons.edit_note, color: Colors.white30, size: 24)),
                                  ],
                                ),
                            Text(upiId, style: const TextStyle(color: Colors.white38, fontSize: 14, letterSpacing: 0.5)),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),

                      // --- QUICK ACTIONS ROW ---
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 25),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildQuickAction(Icons.account_balance_wallet, _t("UPI Lite", "UPI લાઇટ"), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UpiLiteScreen()))),
                            _buildQuickAction(Icons.qr_code_scanner_rounded, _t("My QR", "મારો QR"), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyQrScreen()))),
                            _buildQuickAction(Icons.security, _t("Safety", "સુરક્ષા"), () {}),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      // --- SETTINGS LIST SECTIONS ---
                      _buildSectionTitle(_t("Payment Settings", "પેમેન્ટ સેટિંગ્સ")),
                      _buildActionCard([
                        _buildListTile(Icons.account_balance_rounded, _t("Bank accounts", "બેંક ખાતા"), _t("Manage your linked banks", "બેંક મેનેજ કરો"), Colors.blueAccent, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BankAccountsScreen()))),
                        _buildDivider(),
                        _buildListTile(Icons.credit_card_rounded, _t("Cards", "કાર્ડ્સ"), _t("Manage RuPay & Credit cards", "ક્રેડિટ કાર્ડ મેનેજ કરો"), Colors.orangeAccent, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyCardsScreen()))),
                        _buildDivider(),
                        _buildListTile(Icons.history_rounded, _t("Transaction history", "ઇતિહાસ"), _t("Check all past payments", "બધા પેમેન્ટ જુઓ"), Colors.greenAccent, () {}),
                      ]),

                      const SizedBox(height: 25),
                      _buildSectionTitle(_t("Preferences", "પસંદગીઓ")),
                      _buildActionCard([
                        _buildListTile(Icons.language_rounded, _t("App Language", "એપ્લિકેશન ભાષા"), currentLanguage, Colors.purpleAccent, _showLanguageDialog),
                        _buildDivider(),
                        _buildListTile(Icons.help_outline_rounded, _t("Help & Support", "મદદ અને સપોર્ટ"), _t("FAQs and contact us", "સપોર્ટ મેળવો"), Colors.redAccent, () {}),
                      ]),

                      const SizedBox(height: 30),
                      // SIGN OUT BUTTON
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: ListTile(
                          onTap: () => _handleLogout(context),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          tileColor: Colors.redAccent.withOpacity(0.05),
                          leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                          title: Text(_t("Sign Out", "સાઇન આઉટ"), style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 50),
                      const Text("AARTI SONIGRA — 202303103510292", style: TextStyle(color: Colors.white10, fontSize: 10, letterSpacing: 1.2)),
                      const SizedBox(height: 30),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 25, bottom: 10),
      child: Text(title, style: const TextStyle(color: Colors.blueAccent, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
    );
  }

  Widget _buildQuickAction(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.05))),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildActionCard(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.03))),
      child: Column(children: children),
    );
  }

  Widget _buildListTile(IconData icon, String title, String subtitle, Color color, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 12)),
      trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white10, size: 14),
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, thickness: 1, indent: 70, endIndent: 20, color: Colors.white.withOpacity(0.03));
  }
}