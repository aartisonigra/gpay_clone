import 'package:flutter/material.dart';
import 'package:scratcher/scratcher.dart';

class ScratchCardScreen extends StatelessWidget {
  const ScratchCardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[900],
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "You've won a reward!",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),

            // ---------------- SCRATCH CARD ----------------
            Scratcher(
              brushSize: 50,
              threshold: 50,
              color: Colors.grey[300]!,
              image: Image.network(
                "https://png.pngtree.com/png-vector/20221101/ourmid/pngtree-golden-scratch-card-texture-design-png-image_6404930.png",
                fit: BoxFit.cover,
              ),
              onThreshold: () {
                // Optional: action when scratched enough
              },
              child: Container(
                height: 250,
                width: 250,
                color: Colors.white,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.network(
                      "https://cdn-icons-png.flaticon.com/512/6159/6159871.png",
                      height: 80,
                    ),
                    const Text("You Won", style: TextStyle(fontSize: 18)),
                    const Text(
                      "₹10",
                      style: TextStyle(
                          fontSize: 45,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange),
                    ),
                    const Text(
                      "Cashback sent to bank",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
              onPressed: () =>
                  Navigator.popUntil(context, (route) => route.isFirst),
            )
          ],
        ),
      ),
    );
  }
}
