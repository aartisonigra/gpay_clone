import 'package:flutter/material.dart';
import 'bus_tracking_screen.dart';
import 'BillPaymentScreen.dart';
import 'RechargePlansScreen.dart';

class ServicesScreen extends StatefulWidget {
  final String? category; 
  const ServicesScreen({super.key, this.category});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  String selectedOperator = "Jio";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.category != null) {
        Future.delayed(const Duration(milliseconds: 100), () {
          _handleCategoryNavigation(widget.category!);
        });
      }
    });
  }

  void _handleCategoryNavigation(String cat) {
    String category = cat.toLowerCase();
    if (category == "mobile" || category == "recharge") {
      _showMobileRecharge(context);
    } else if (category == "electricity" || category == "electric") {
      _showElectricityProviders(context);
    } else if (category == "dth") {
      _showDTHOperators(context);
    } else if (category == "bus") {
      // હોમ પેજ પરથી સીધું બસ ટ્રેકિંગ ખોલવા માટે
      Navigator.push(context, MaterialPageRoute(builder: (_) => const BusTrackingScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text("Bills & Recharges", 
          style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle("Payment Categories"),
            _buildServiceGrid(context),
            const SizedBox(height: 30),
            
            _buildSectionTitle("Send money again"),
            _buildRecentContactsRow(),
            
            const SizedBox(height: 30),
            _buildSectionTitle("Recent Utility Bills"),
            _buildRecentTile(Icons.lightbulb_outline, "UGVCL - Home", "Consumer: 10292...", "UGVCL"),
            _buildRecentTile(Icons.water_drop, "SMC Water Bill", "Consumer: 55410...", "SMC Water"),
            
            const SizedBox(height: 40),
            Center(
              child: Text("AARTI SONIGRA — 202303103510292", 
                style: const TextStyle(color: Colors.black26, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // --- Grid Section ---
  Widget _buildServiceGrid(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(24)),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 4,
        mainAxisSpacing: 20,
        crossAxisSpacing: 10,
        children: [
          _buildServiceIcon(context, Icons.phone_android, "Mobile", () => _showMobileRecharge(context)),
          _buildServiceIcon(context, Icons.tv, "DTH", () => _showDTHOperators(context)),
          _buildServiceIcon(context, Icons.lightbulb, "Electric", () => _showElectricityProviders(context)),
          
          // --- અહીં ફેરફાર કર્યો છે: હવે બસ ટ્રેકિંગ ખૂલશે ---
          _buildServiceIcon(context, Icons.directions_bus, "Bus", () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const BusTrackingScreen()));
          }),

          _buildServiceIcon(context, Icons.water_drop, "Water", () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const BillPaymentScreen(providerName: "SMC Water")));
          }),
          _buildServiceIcon(context, Icons.house, "Rent", () {}),
          _buildServiceIcon(context, Icons.account_balance_wallet, "G-Play", () {}),
          _buildServiceIcon(context, Icons.more_horiz, "More", () {}),
        ],
      ),
    );
  }

  // --- બાકીના બધા ફંક્શન (Providers, Recharge, etc.) તારા કોડ મુજબ જ છે ---
  void _showElectricityProviders(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => Container(
        padding: const EdgeInsets.only(bottom: 20),
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.all(25),
              child: Text("Select Provider (Gujarat)", 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
            ),
            _buildElectricityTile("UGVCL"),
            _buildElectricityTile("PGVCL"),
            _buildElectricityTile("DGVCL"),
            _buildElectricityTile("Torrent Power"),
          ],
        ),
      ),
    );
  }

  Widget _buildElectricityTile(String name) {
    return ListTile(
      leading: const Icon(Icons.bolt, color: Colors.orange),
      title: Text(name, style: const TextStyle(color: Colors.black)),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(context, MaterialPageRoute(builder: (context) => BillPaymentScreen(providerName: name)));
      },
    );
  }

  void _showMobileRecharge(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, top: 25, left: 24, right: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Mobile Recharge", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)),
                  const SizedBox(height: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _operatorLogo(setModalState, "Jio", Colors.blue[900]!),
                      _operatorLogo(setModalState, "Airtel", Colors.red),
                      _operatorLogo(setModalState, "Vi", Colors.purple),
                    ],
                  ),
                  const SizedBox(height: 25),
                  TextField(
                    style: const TextStyle(color: Colors.black),
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      hintText: "Enter 10 digit number",
                      prefixIcon: const Icon(Icons.phone, color: Colors.blueAccent),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 25),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => RechargePlansScreen(operatorName: selectedOperator, phoneNumber: "")));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A73E8),
                      minimumSize: const Size(double.infinity, 55),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text("View Plans", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            );
          }
        );
      },
    );
  }

  Widget _buildServiceIcon(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Column(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: Colors.blueAccent.withOpacity(0.1),
            child: Icon(icon, color: Colors.blueAccent, size: 22),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }

  Widget _operatorLogo(StateSetter setModalState, String name, Color color) {
    bool isSelected = selectedOperator == name;
    return GestureDetector(
      onTap: () => setModalState(() => selectedOperator = name),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: isSelected ? color : Colors.transparent, width: 3),
            ),
            child: CircleAvatar(
              radius: 25,
              backgroundColor: color,
              child: Text(name[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 5),
          Text(name, style: TextStyle(color: Colors.black, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }

  Widget _buildRecentTile(IconData icon, String title, String sub, String providerName) {
    return ListTile(
      leading: CircleAvatar(backgroundColor: Colors.blue[50], child: Icon(icon, color: Colors.blueAccent, size: 20)),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black)),
      subtitle: Text(sub, style: const TextStyle(fontSize: 12, color: Colors.black54)),
      onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => BillPaymentScreen(providerName: providerName)));
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Text(title, style: const TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildRecentContactsRow() {
    return SizedBox(
      height: 100,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildAvatarBtn("Alice"),
          _buildAvatarBtn("Bob"),
          _buildAvatarBtn("Charlie"),
          _buildAvatarBtn("David"),
        ],
      ),
    );
  }

  Widget _buildAvatarBtn(String name) {
    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: InkWell(
        onTap: () => _navigateToSuccess(context, 500.0, name),
        child: Column(
          children: [
            CircleAvatar(radius: 30, backgroundColor: Colors.blue[50], child: Text(name[0])),
            const SizedBox(height: 8),
            Text(name, style: const TextStyle(fontSize: 12, color: Colors.black87)),
          ],
        ),
      ),
    );
  }

  void _showDTHOperators(BuildContext context) => _showListPicker(context, "Select DTH Operator", ["Tata Play", "Airtel Digital TV", "Dish TV"]);

  void _showListPicker(BuildContext context, String title, List<String> items) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
          ),
          ...items.map((item) => ListTile(
            title: Text(item, style: const TextStyle(color: Colors.black)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => BillPaymentScreen(providerName: item)));
            }
          )),
        ],
      ),
    );
  }
}

// --- Bill Payment Screen & Plans Screen (તારા કોડ મુજબ) ---
// ... (બાકીનો કોડ જેમ હતો તેમ જ રાખવો)

void _navigateToSuccess(BuildContext context, double amt, String to) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text("Payment of ₹$amt to $to Successful!"), backgroundColor: Colors.green)
  );
}