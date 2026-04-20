import 'package:flutter/material.dart';
import 'pay_amount_screen.dart';
import '../models/person_model.dart';

class CategoryDetailScreen extends StatelessWidget {
  final String categoryName;

  const CategoryDetailScreen({super.key, required this.categoryName});

  @override
  Widget build(BuildContext context) {
    List<Map<String, String>> items = [];
    
    // Logic for Category items
    if (categoryName == "Food") {
      items = [
        {"title": "Pizza Hut", "subtitle": "40% OFF on first order", "icon": "🍕"},
        {"title": "Burger King", "subtitle": "Buy 1 Get 1 Free", "icon": "🍔"},
        {"title": "Starbucks", "subtitle": "Free delivery above ₹299", "icon": "☕"},
      ];
    } else if (categoryName == "Travel") {
      items = [
        {"title": "Bus Booking", "subtitle": "Intercity bus services", "icon": "🚌"},
        {"title": "Flight Tickets", "subtitle": "Get ₹500 cashback", "icon": "✈️"},
        {"title": "Train Status", "subtitle": "Check PNR & Live status", "icon": "🚆"},
      ];
    } else if (categoryName == "Shopping") {
      items = [
        {"title": "Amazon", "subtitle": "Trending Electronics", "icon": "🛍️"},
        {"title": "Flipkart", "subtitle": "Big Billion Days Live", "icon": "🛒"},
        {"title": "Myntra", "subtitle": "New Fashion Arrival", "icon": "👗"},
      ];
    } else {
      items = [
        {"title": "Generic Store", "subtitle": "Popular products", "icon": "🛒"},
      ];
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(categoryName, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue[800],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: Text(item['icon']!, style: const TextStyle(fontSize: 30)),
              title: Text(
                item['title']!,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(item['subtitle']!),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              onTap: () {
                // 🔹 FIXED: Added 'uid' to Person model instance
                final demoUser = Person(
                  uid: "temp_${item['title']!.replaceAll(' ', '_')}", // Added UID here
                  name: item['title']!,
                  avatar: 'assets/images/default_avatar.png', // Fallback avatar
                  phone: '000-000-0000',  // Placeholder phone
                  balance: 0.0,
                  transactions: [],
                );

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PayAmountScreen(user: demoUser),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}