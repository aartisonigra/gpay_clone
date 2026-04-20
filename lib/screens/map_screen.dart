import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SpendingMapScreen extends StatefulWidget {
  const SpendingMapScreen({super.key});

  @override
  State<SpendingMapScreen> createState() => _SpendingMapScreenState();
}

class _SpendingMapScreenState extends State<SpendingMapScreen> {
  final User? user = FirebaseAuth.instance.currentUser;
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchTransactionLocations();
  }

  void _fetchTransactionLocations() async {
    try {
      // 🔥 Firestore mathi transactions fetch karva (Jema lat/lng hoy)
      var snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user?.uid)
          .collection('transactions')
          .get();

      Set<Marker> newMarkers = {};

      for (var doc in snapshot.docs) {
        var data = doc.data();
        if (data['lat'] != null && data['lng'] != null) {
          newMarkers.add(
            Marker(
              markerId: MarkerId(doc.id),
              position: LatLng(data['lat'], data['lng']),
              infoWindow: InfoWindow(
                title: "${data['vendor']} - ₹${data['amount']}",
                snippet: "Category: ${data['category']}",
              ),
              // Category mujab color change thase
              icon: BitmapDescriptor.defaultMarkerWithHue(
                data['category'] == 'Food' ? BitmapDescriptor.hueOrange : 
                data['category'] == 'Shopping' ? BitmapDescriptor.hueMagenta : 
                BitmapDescriptor.hueAzure
              ),
            ),
          );
        }
      }

      setState(() {
        _markers = newMarkers;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetching locations: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Spending Hotspots 📍", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : Stack(
            children: [
              GoogleMap(
                initialCameraPosition: const CameraPosition(
                  target: LatLng(21.1702, 72.8311), // Default: Surat
                  zoom: 12,
                ),
                markers: _markers,
                myLocationEnabled: true,
                onMapCreated: (controller) => _mapController = controller,
                mapType: MapType.normal,
              ),
              
              // 💡 TOP OVERLAY: SMART INSIGHT
              Positioned(
                bottom: 30,
                left: 15,
                right: 15,
                child: _buildInsightCard(),
              ),
            ],
          ),
    );
  }

  Widget _buildInsightCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 5))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.analytics_outlined, color: Colors.blueAccent),
              const SizedBox(width: 10),
              Text("Location Insight", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey[800])),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            "Tame aa mahine 'Adajan' area ma sau thi vadhare (₹2,500) kharcho karyo che. ☕",
            style: TextStyle(fontSize: 14, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}