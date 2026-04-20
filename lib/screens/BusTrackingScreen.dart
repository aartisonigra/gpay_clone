import 'package:flutter/material.dart';

class BusTrackingScreen extends StatefulWidget {
  const BusTrackingScreen({super.key});

  @override
  State<BusTrackingScreen> createState() => _BusTrackingScreenState();
}

class _BusTrackingScreenState extends State<BusTrackingScreen> {
  bool is3DView = false;

  // View સ્વિચ કરવા માટેનું ફંક્શન
  void toggleView() {
    setState(() {
      is3DView = !is3DView;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // --- MAP LAYER (With 2D/3D Animation) ---
          _buildMapLayer(),

          // --- TOP INTERFACE (Search & Back) ---
          _buildTopInterface(context),

          // --- BOTTOM INFO SHEET ---
          _buildBottomInfoSheet(),
        ],
      ),
    );
  }

  Widget _buildMapLayer() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color(0xFFE3F2FD), // Light blue map background
      child: Stack(
        alignment: Alignment.center,
        children: [
          // મેપ ઈમેજ પર 3D ઇફેક્ટ
          AnimatedContainer(
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeInOutCubic,
            transform: is3DView
                ? (Matrix4.identity()
                  ..setEntry(3, 2, 0.001) // Perspective depth
                  ..rotateX(-0.5)) // મેપને પાછળ નમાવવા માટે
                : Matrix4.identity(),
            alignment: Alignment.center,
            child: Image.network(
              "https://maps.googleapis.com/maps/api/staticmap?center=21.1702,72.8311&zoom=14&size=600x1200&sensor=false&key=YOUR_API_KEY",
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.blue[50],
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.map_outlined, size: 80, color: Colors.blue[200]),
                        const SizedBox(height: 10),
                        const Text("Surat City Map View", style: TextStyle(color: Colors.blueGrey)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // --- BUS MARKER (Animated Position) ---
          AnimatedPositioned(
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeInOutCubic,
            // 3D વ્યુમાં બસની પોઝિશન થોડી એડજસ્ટ થશે
            bottom: is3DView ? MediaQuery.of(context).size.height * 0.42 : MediaQuery.of(context).size.height * 0.48,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // બસ નંબર પ્લેટ
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
                  ),
                  child: const Text(
                    "GJ-05-BT-1234",
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                  ),
                ),
                const SizedBox(height: 5),
                // બસ આઈકોન વિથ ગ્લો
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.orange.withOpacity(0.4), blurRadius: 20, spreadRadius: 5)
                    ],
                  ),
                  child: const Icon(Icons.directions_bus_rounded, color: Colors.orange, size: 55),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopInterface(BuildContext context) {
    return Positioned(
      top: 60,
      left: 20,
      right: 20,
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                style: IconButton.styleFrom(backgroundColor: Colors.white, elevation: 5),
                icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  height: 55,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.location_on, color: Colors.redAccent, size: 20),
                      SizedBox(width: 10),
                      Text("Surat Railway Station", style: TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerRight,
            child: FloatingActionButton.extended(
              heroTag: "view_toggle",
              onPressed: toggleView,
              backgroundColor: Colors.white,
              elevation: 8,
              icon: Icon(is3DView ? Icons.map : Icons.view_in_ar_rounded, color: Colors.blueAccent),
              label: Text(
                is3DView ? "2D MAP" : "3D VIEW",
                style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, letterSpacing: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomInfoSheet() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: 320,
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(25, 15, 25, 25),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 10)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildBadge("GSRTC EXPRESS", Colors.orange),
                const Text("₹340.00", style: TextStyle(color: Colors.green, fontWeight: FontWeight.w900, fontSize: 24)),
              ],
            ),
            const SizedBox(height: 20),
            const Text("Surat ➔ Ahmedabad", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Text("Estimated arrival: 15 mins", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.w500)),
            const Divider(height: 40, color: Colors.black12),
            Row(
              children: [
                const CircleAvatar(
                  radius: 25,
                  backgroundColor: Color(0xFFF0F7FF),
                  child: Icon(Icons.person_pin, color: Colors.blueAccent, size: 30),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text("Ramesh Bhai", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text("Top Rated Driver", style: TextStyle(color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () {},
                  icon: const Icon(Icons.call, color: Colors.green),
                ),
              ],
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 0,
              ),
              child: const Text("PROCEED TO BOOK SEAT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1)),
            ),
            const SizedBox(height: 15),
            Center(
              child: Text(
                "AARTI SONIGRA — 202303103510292",
                style: TextStyle(color: Colors.grey[400], fontSize: 9, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
    );
  }
}