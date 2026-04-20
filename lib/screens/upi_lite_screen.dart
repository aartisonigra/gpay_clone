import 'package:flutter/material.dart';

class UpiLiteScreen extends StatelessWidget {
  const UpiLiteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text("UPI Lite"), backgroundColor: Colors.transparent),
      body: Column(
        children: [
          const ListTile(
            title: Text("Balance", style: TextStyle(color: Colors.white)),
            trailing: Text("₹0.00", style: TextStyle(color: Colors.white, fontSize: 18)),
          ),
          ElevatedButton(onPressed: () {}, child: const Text("Add Money")),
        ],
      ),
    );
  }
}