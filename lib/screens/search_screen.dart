import 'package:flutter/material.dart';
import 'link_student_screen.dart'; // 🏫 School link karva mate
import 'my_qr_screen.dart'; // 📱 QR Scan mate

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  // --- 📝 DATABASE (Schools & Friends) ---
  final List<Map<String, String>> allData = [
    {
      "name": "Bright Vision School",
      "type": "School",
      "course": "12th Commerce",
      "due": "15,000"
    },
    {
      "name": "Gajera Vidhyabhavan",
      "type": "School",
      "course": "10th SSC",
      "due": "8,000"
    },
    {
      "name": "Shailesh Sonigara",
      "type": "Friend",
      "due": "0"
    },
    {
      "name": "AARTI SONIGRA", // Professional Branding
      "type": "Friend",
      "due": "0"
    },
  ];

  List<Map<String, String>> searchResult = [];

  @override
  void initState() {
    super.initState();
    searchResult = allData; 
  }

  // --- 🔍 ADVANCED FILTER LOGIC ---
  void _runFilter(String keyword) {
    List<Map<String, String>> results = [];
    if (keyword.isEmpty) {
      results = allData;
    } else {
      results = allData
          .where((item) =>
              item["name"]!.toLowerCase().contains(keyword.toLowerCase()) ||
              item["type"]!.toLowerCase().contains(keyword.toLowerCase()))
          .toList();
    }

    setState(() {
      searchResult = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            Expanded(
              child: Container(
                height: 45,
                margin: const EdgeInsets.only(right: 10, top: 8, bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.grey.shade300, width: 0.5),
                ),
                child: TextField(
                  autofocus: true,
                  onChanged: _runFilter,
                  style: const TextStyle(fontSize: 15),
                  decoration: const InputDecoration(
                    hintText: "Search Schools, Friends...",
                    hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                    prefixIcon: Icon(Icons.search, color: Colors.black54, size: 20),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: IconButton(
              icon: const Icon(Icons.qr_code_scanner_rounded, color: Colors.blueAccent),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyQrScreen()),
                );
              },
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 1, thickness: 0.5),
          if (searchResult.isNotEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Text(
                "SEARCH RESULTS",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          Expanded(
            child: searchResult.isEmpty
                ? _buildNoResults()
                : ListView.separated(
                    padding: const EdgeInsets.only(top: 5),
                    itemCount: searchResult.length,
                    separatorBuilder: (context, index) => const Padding(
                      padding: EdgeInsets.only(left: 85),
                      child: Divider(height: 1, thickness: 0.3),
                    ),
                    itemBuilder: (context, index) {
                      final item = searchResult[index];
                      final bool isSchool = item['type'] == "School";

                      return ListTile(
                        onTap: () => _handleOnTap(item),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        leading: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: isSchool ? Colors.orange[50] : Colors.blue[50],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSchool ? Colors.orange.shade100 : Colors.blue.shade100,
                              width: 1,
                            ),
                          ),
                          child: Icon(
                            isSchool ? Icons.school_rounded : Icons.person_rounded,
                            color: isSchool ? Colors.orange[800] : Colors.blue[800],
                            size: 26,
                          ),
                        ),
                        title: Text(
                          item['name']!,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        ),
                        subtitle: Text(
                          isSchool ? item['course']! : "Contact",
                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),
                        trailing: isSchool && item['due'] != "0"
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    "₹${item['due']}",
                                    style: const TextStyle(
                                      color: Colors.redAccent,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const Text(
                                    "FEES DUE",
                                    style: TextStyle(
                                      color: Colors.red, 
                                      fontSize: 9, 
                                      fontWeight: FontWeight.w900
                                    ),
                                  ),
                                ],
                              )
                            : Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey.shade300, size: 14),
                      );
                    },
                  ),
          ),
          // --- Professional Branding Footer ---
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(top: BorderSide(color: Colors.grey.shade200, width: 0.5)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "AARTI SONIGRA",
                  style: TextStyle(
                    color: Colors.blueGrey[800], 
                    fontSize: 12, 
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  "Enrollment: 202303103510292",
                  style: TextStyle(color: Colors.grey, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.grey[100], shape: BoxShape.circle),
            child: Icon(Icons.search_off_rounded, size: 60, color: Colors.grey[400]),
          ),
          const SizedBox(height: 15),
          const Text(
            "No matching schools or contacts",
            style: TextStyle(color: Colors.grey, fontSize: 15, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  void _handleOnTap(Map<String, String> item) {
    if (item['type'] == "School") {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => LinkStudentScreen(schoolName: item['name']!),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Proceeding to pay ${item['name']}..."),
          backgroundColor: Colors.blueAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }
}