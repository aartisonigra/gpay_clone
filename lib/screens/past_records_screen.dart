import 'package:flutter/material.dart';

class PastRecordsScreen extends StatelessWidget {
  const PastRecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    
    final List<Map<String, dynamic>> pastData = [
      {
        "term": "Final Term - 2024",
        "amount": "₹12,500",
        "status": "Paid",
        "date": "15 Mar 2024"
      },
      {
        "term": "Quarter 2 - 2024",
        "amount": "₹12,500",
        "status": "Paid",
        "date": "10 Oct 2023"
      },
      {
        "term": "Admission Fees",
        "amount": "₹5,000",
        "status": "Paid",
        "date": "05 June 2023"
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Past Year Records"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Column(
        children: [
         
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Row(
              children: [
                const CircleAvatar(child: Icon(Icons.person)),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "Shailesh Sonigara",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      "Last Session: 2023-2024",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                )
              ],
            ),
          ),

       
          Expanded(
            child: ListView.builder(
              itemCount: pastData.length,
              itemBuilder: (context, index) {
                final item = pastData[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    title: Text(
                      item['term'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text("Paid on ${item['date']}"),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          item['amount'],
                          style: const TextStyle(
                              color: Colors.green, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          "Download PDF",
                          style: TextStyle(
                            color: Colors.blue,
                            fontSize: 10,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                    onTap: () {
                    
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Downloading Receipt...")),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
