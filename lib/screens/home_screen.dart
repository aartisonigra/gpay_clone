import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; 
import 'dart:io';

// --- Services & Data ---
import '../services/auth_service.dart';
import '../data/app_data.dart';

// --- All Required Screens ---
import 'scan_pay_screen.dart';
import 'pay_amount_screen.dart';
import 'bank_transfer_screen.dart';
import 'history_screen.dart';
import 'search_screen.dart';
import 'analytics_screen.dart'; 
import 'aarti_chatbot_screen.dart'; 
import 'ServicesScreen.dart'; 
import 'profile_screen.dart';
import 'bus_tracking_screen.dart';

// --- Widgets ---
import '../widgets/goal_card.dart'; 

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final User? user = FirebaseAuth.instance.currentUser;
  late ScrollController _scrollController;
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(() {
      if (_scrollController.offset > 50 && !_isScrolled) {
        setState(() => _isScrolled = true);
      } else if (_scrollController.offset <= 50 && _isScrolled) {
        setState(() => _isScrolled = false);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // --- 📸 AI RECEIPT SCANNER LOGIC ---
  Future<void> _handleReceiptScan() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);

    if (image != null) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              SizedBox(height: 10),
              CircularProgressIndicator(strokeWidth: 3, color: Colors.blueAccent),
              SizedBox(height: 25),
              Text("AI is extracting data...", style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87)),
              Text("Analyzing receipt items", style: TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        ),
      );

      await Future.delayed(const Duration(seconds: 3)); 
      if (!mounted) return;
      Navigator.pop(context); 
      _showScanResult("₹1,240.50", "Apple Store / Starbucks");
    }
  }

  void _showScanResult(String amount, String merchant) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildResultSheet(amount, merchant),
    );
  }

  Widget _buildResultSheet(String amount, String merchant) {
    return Container(
        height: MediaQuery.of(context).size.height * 0.5,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
        ),
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            Container(width: 45, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.auto_awesome, color: Colors.blue, size: 40),
            ),
            const SizedBox(height: 20),
            const Text("AI Scan Successful", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text("Merchant: $merchant", style: const TextStyle(fontSize: 15, color: Colors.black54)),
            const Spacer(),
            Text(amount, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: Colors.black)),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent, 
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text("SAVE TO EXPENSES", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      );
  }

  void _navigateTo(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  // --- REWARDS POPUP LOGIC ---
  void _showOfferDetails(String brand, String offer, Color color) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(35))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(30),
        height: 350,
        child: Column(
          children: [
            CircleAvatar(radius: 35, backgroundColor: color.withValues(alpha: 0.1), child: Icon(Icons.confirmation_number_outlined, color: color, size: 40)),
            const SizedBox(height: 20),
            Text(brand, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(offer, style: TextStyle(fontSize: 18, color: color, fontWeight: FontWeight.bold)),
            const Spacer(),
            const Text("Use code: GPayAarti2026", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: color, minimumSize: const Size(double.infinity, 55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
              onPressed: () => Navigator.pop(context),
              child: const Text("REDEEM NOW", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: _buildDynamicAppBar(),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
        builder: (context, snapshot) {
          String balance = "0.00";
          if (snapshot.hasData && snapshot.data!.exists) {
            var data = snapshot.data!.data() as Map<String, dynamic>;
            balance = (data['balance'] ?? 0.0).toStringAsFixed(2);
          }

          return ListView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            children: [
              _buildWalletCard(balance),
              _buildQuickActionsGrid(),
              
              _sectionHeader("Insights & Savings", () => _navigateTo(const AnalyticsScreen())),
              _buildAIPredictionCard(),
              
              _sectionHeader("People", () => _showUserPicker(context)),
              _peopleHorizontalList(),

              _sectionHeader("Utility & Bills", () => _navigateTo(const ServicesScreen())),
              _buildCategoryGrid(),

              _sectionHeader("Goals for 2026", () => _navigateTo(const AnalyticsScreen())),
              _buildGoalSection(),

              _sectionHeader("Exclusive Offers", () {}),
              _buildRewardsCarousel(),

              _sectionHeader("Recent Businesses", () {}),
              _buildBusinessSection(),
              
              const SizedBox(height: 60),
              _buildFooterBranding(),
              const SizedBox(height: 130),
            ],
          );
        },
      ),
      floatingActionButton: _buildMultiFAB(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  // --- UI COMPONENTS (Sub-widgets) ---

  Widget _buildFooterBranding() {
    return const Center(
      child: Column(
        children: [
          Text("SECURED BY GOOGLE PAY CLONE", style: TextStyle(color: Colors.black12, fontSize: 9, letterSpacing: 2)),
          SizedBox(height: 5),
          Text("AARTI SONIGRA — 202303103510292", style: TextStyle(color: Colors.black26, fontSize: 10, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildDynamicAppBar() {
    return AppBar(
      backgroundColor: _isScrolled ? Colors.white : const Color(0xFFF8F9FB),
      elevation: _isScrolled ? 2 : 0,
      centerTitle: false,
      leadingWidth: 70,
      leading: Padding(
        padding: const EdgeInsets.only(left: 20),
        child: GestureDetector(
          onTap: () => _navigateTo(const ProfileScreen()),
          child: CircleAvatar(
            backgroundColor: Colors.blue.shade50, 
            child: const Icon(Icons.person_rounded, color: Colors.blueAccent, size: 26)
          ),
        ),
      ),
      title: AnimatedOpacity(
        duration: const Duration(milliseconds: 200), opacity: _isScrolled ? 1 : 0,
        child: const Text("Payments", style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      actions: [
        IconButton(icon: const Icon(Icons.qr_code_scanner, color: Colors.black87), onPressed: () => _navigateTo(const ScanPayScreen())),
        IconButton(icon: const Icon(Icons.receipt_long_outlined, color: Colors.black87), onPressed: _handleReceiptScan),
        const SizedBox(width: 10),
      ],
    );
  }

  Widget _buildWalletCard(String balance) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 10, 20, 25),
      padding: const EdgeInsets.all(25),
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(colors: [Color(0xFF1A73E8), Color(0xFF0D47A1)]),
        boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 25, offset: const Offset(0, 12))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Primary Account", style: TextStyle(color: Colors.white70, fontSize: 13)),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(20)), child: const Text("UPI", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)))
            ],
          ),
          Text("₹$balance", style: const TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.bold, letterSpacing: -1)),
          const Text("AARTI SONIGRA", style: TextStyle(color: Colors.white, fontSize: 12, letterSpacing: 1.2, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildQuickActionsGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _actionItem(Icons.qr_code_scanner, "Scan QR", Colors.blue, const ScanPayScreen()),
          _actionItem(Icons.contact_page_outlined, "Contacts", Colors.orange, const SearchScreen()),
          _actionItem(Icons.account_balance_outlined, "Bank", Colors.purple, const BankTransferScreen()),
          _actionItem(Icons.history_rounded, "History", Colors.green, const HistoryScreen()),
        ],
      ),
    );
  }

  Widget _actionItem(IconData icon, String label, Color color, Widget screen) {
    return InkWell(
      onTap: () => _navigateTo(screen),
      borderRadius: BorderRadius.circular(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)]),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 10),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _peopleHorizontalList() {
    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 20),
        itemCount: AppData.people.length,
        itemBuilder: (context, i) => GestureDetector(
          onTap: () => _navigateTo(PayAmountScreen(user: AppData.people[i])),
          child: Padding(
            padding: const EdgeInsets.only(right: 25),
            child: Column(
              children: [
                CircleAvatar(radius: 30, backgroundColor: Colors.white, child: Text(AppData.people[i].name[0], style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent))),
                const SizedBox(height: 10),
                Text(AppData.people[i].name.split(' ')[0], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAIPredictionCard() {
    return InkWell(
      onTap: () => _navigateTo(const AnalyticsScreen()),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28), border: Border.all(color: Colors.blue.withOpacity(0.1))),
        child: Row(
          children: [
            const Icon(Icons.insights, color: Colors.blueAccent, size: 22),
            const SizedBox(width: 18),
            const Expanded(child: Text("You've saved ₹450 more than last month!", style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.w500))),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.black26),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryGrid() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
      child: GridView.count(
        shrinkWrap: true, crossAxisCount: 4, mainAxisSpacing: 20, physics: const NeverScrollableScrollPhysics(),
        children: [
          _miniAction(Icons.bolt, "Electric", Colors.amber, "electric"),
          _miniAction(Icons.phone_android, "Mobile", Colors.blue, "mobile"),
          _miniAction(Icons.tv, "DTH", Colors.red, "dth"),
          _miniAction(Icons.grid_view_rounded, "More", Colors.grey, "more"),
        ],
      ),
    );
  }

  Widget _miniAction(IconData icon, String label, Color col, String category) {
    return InkWell(
      onTap: () => _navigateTo(ServicesScreen(category: category)),
      child: Column(children: [Icon(icon, color: col, size: 24), const SizedBox(height: 8), Text(label, style: const TextStyle(fontSize: 11))]),
    );
  }

  Widget _buildGoalSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: InkWell(
        onTap: () => _navigateTo(const AnalyticsScreen()),
        child: GoalCard(
          goal: SavingsGoal(title: "MacBook Pro M3", targetAmount: 180000, currentSaved: 62000, categoryToReduce: "Dining"),
        ),
      ),
    );
  }

  Widget _buildRewardsCarousel() {
    return SizedBox(
      height: 100,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 20),
        children: [
          _rewardCard("Zomato", "50% OFF", Colors.red),
          _rewardCard("Amazon", "₹200 Back", Colors.orange),
          _rewardCard("Nykaa", "Free Gift", Colors.pink),
        ],
      ),
    );
  }

  Widget _rewardCard(String brand, String offer, Color col) {
    return InkWell(
      onTap: () => _showOfferDetails(brand, offer, col),
      child: Container(
        width: 160, margin: const EdgeInsets.only(right: 15), padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: col.withOpacity(0.08), borderRadius: BorderRadius.circular(24), border: Border.all(color: col.withOpacity(0.1))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(brand, style: TextStyle(color: col, fontWeight: FontWeight.w900, fontSize: 16)),
          Text(offer, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }

  Widget _buildBusinessSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _businessTile("Bright School", Icons.school, Colors.blue),
          const SizedBox(width: 25),
          _businessTile("Gajera Vidya.", Icons.account_balance, Colors.indigo),
          const SizedBox(width: 25),
          _businessTile("Local Store", Icons.storefront, Colors.orange),
        ],
      ),
    );
  }

  Widget _businessTile(String name, IconData icon, Color color) {
    return InkWell(
      onTap: () => _navigateTo(const BankTransferScreen()),
      child: Column(children: [
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: color, size: 24)),
        const SizedBox(height: 8),
        Text(name.split(' ')[0], style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  Widget _sectionHeader(String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 30, 24, 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          GestureDetector(onTap: onTap, child: const Text("See all", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 13))),
        ],
      ),
    );
  }

  Widget _buildMultiFAB() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FloatingActionButton(heroTag: "bot", mini: true, backgroundColor: Colors.black, onPressed: () => _navigateTo(const AartiChatbotScreen()), child: const Icon(Icons.bolt, color: Colors.yellowAccent)),
        const SizedBox(height: 15),
        SizedBox(
          height: 60, width: 220,
          child: FloatingActionButton.extended(
            heroTag: "scan", onPressed: () => _navigateTo(const ScanPayScreen()),
            label: const Text("SCAN ANY QR", style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white)),
            icon: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white),
            backgroundColor: const Color(0xFF1A73E8),
          ),
        ),
      ],
    );
  }

  void _showUserPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(35))),
      builder: (_) => Container(
        padding: const EdgeInsets.all(25),
        child: ListView.builder(
          itemCount: AppData.people.length,
          itemBuilder: (context, i) => ListTile(
            leading: CircleAvatar(child: Text(AppData.people[i].name[0])),
            title: Text(AppData.people[i].name, style: const TextStyle(fontWeight: FontWeight.bold)),
            onTap: () { Navigator.pop(context); _navigateTo(PayAmountScreen(user: AppData.people[i])); },
          ),
        ),
      ),
    );
  }
}