import 'package:flutter/material.dart';

class SchoolFeeChatScreen extends StatelessWidget {
  final String schoolName;
  final String dueAmount;

  const SchoolFeeChatScreen({
    super.key,
    required this.schoolName,
    required this.dueAmount,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      
      appBar: AppBar(
        title: Text(schoolName),
        elevation: 1,
      ),

      
      body: Column(
        children: [
        
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(15),
              children: [
                _buildSchoolMsg(
                  "Hello Shailesh 👋\nYour academic fees for Quarter 3 are pending.",
                ),
                _buildSchoolMsg(
                  "Pending Amount: $dueAmount\nDue Date: 10th Jan 2026",
                ),

                
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 15),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.blue),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "School Fees - Jan 2026",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        dueAmount,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Payment flow coming soon"),
                              ),
                            );
                          },
                          child: const Text("Pay Fees"),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

    
          _buildChatInput(),
        ],
      ),
    );
  }


  Widget _buildSchoolMsg(String txt) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          txt,
          style: const TextStyle(fontSize: 14),
        ),
      ),
    );
  }

  
  Widget _buildChatInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 5,
            offset: const Offset(0, -2),
          )
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              enabled: false, // demo only
              decoration: const InputDecoration(
                hintText: "You can’t reply to this chat",
                border: InputBorder.none,
              ),
            ),
          ),
          const Icon(Icons.lock, color: Colors.grey),
        ],
      ),
    );
  }
}
