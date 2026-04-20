import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 🔥 Firebase import
import 'school_education_screen.dart';

class LinkStudentScreen extends StatefulWidget {
  final String schoolName;

  const LinkStudentScreen({super.key, required this.schoolName});

  @override
  State<LinkStudentScreen> createState() => _LinkStudentScreenState();
}

class _LinkStudentScreenState extends State<LinkStudentScreen> {
  final TextEditingController _rollNoController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _rollNoController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  // ================= 🛠️ FIRESTORE FETCH LOGIC =================
  Future<void> _linkAccount() async {
    final roll = _rollNoController.text.trim();
    final dob = _dobController.text.trim();

    if (roll.isEmpty || dob.isEmpty) {
      _showSnack("Please enter all details");
      return;
    }

    // DOB Validation (DD/MM/YYYY)
    final dobRegex = RegExp(r'^\d{2}/\d{2}/\d{4}$');
    if (!dobRegex.hasMatch(dob)) {
      _showSnack("Format: DD/MM/YYYY (e.g. 15/08/2005)");
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 🔥 Firestore mathi student find karva mate
      final QuerySnapshot result = await FirebaseFirestore.instance
          .collection('students')
          .where('rollNumber', isEqualTo: roll)
          .where('dob', isEqualTo: dob)
          .get();

      if (result.docs.isNotEmpty) {
        // Jo student mali jay to data extract karo
        var studentData = result.docs.first.data() as Map<String, dynamic>;
        
        _showConfirmBottomSheet(
          name: studentData['name'] ?? "Unknown Student",
          className: studentData['class'] ?? "N/A",
          rollNo: roll,
          dueAmount: studentData['dueAmount'] ?? "₹0",
        );
      } else {
        _showSnack("No student found with these details!");
      }
    } catch (e) {
      _showSnack("Error: ${e.toString()}");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ================= 📝 CONFIRMATION BOTTOM SHEET =================
  void _showConfirmBottomSheet({
    required String name,
    required String className,
    required String rollNo,
    required String dueAmount,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Account linked to", style: TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 8),
            Text(
              name.toUpperCase(),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 1, color: Colors.black),
            ),
            const SizedBox(height: 5),
            Text(
              "Class: $className | Roll No: $rollNo",
              style: TextStyle(color: Colors.grey[800], fontSize: 15),
            ),
            const Divider(height: 40, thickness: 1),
            Row(
              children: const [
                Icon(Icons.info_outline, size: 18, color: Colors.orange),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Make sure this name matches the student's official ID card records.",
                    style: TextStyle(fontSize: 12, color: Colors.orange, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[800],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 0,
                ),
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SchoolEducationScreen(
                        institutionName: widget.schoolName,
                        studentName: name,
                        rollNo: rollNo,
                        className: className,
                        dueAmount: dueAmount,
                        courseInfo: widget.schoolName,
                      ),
                    ),
                  );
                },
                child: const Text(
                  "CONFIRM & LINK ACCOUNT",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating, backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text("Link Student Account", style: TextStyle(color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Enter details provided by\n${widget.schoolName}",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20, height: 1.4),
            ),
            const SizedBox(height: 35),
            _buildTextField(
              controller: _rollNoController,
              label: "Roll / GR Number",
              hint: "Enter your unique ID",
              icon: Icons.numbers,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            _buildTextField(
              controller: _dobController,
              label: "Date of Birth",
              hint: "DD/MM/YYYY",
              icon: Icons.calendar_today,
              keyboardType: TextInputType.datetime,
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E1E1E),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: const BorderSide(color: Colors.white24),
                  ),
                ),
                onPressed: _isLoading ? null : _linkAccount,
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Fetch Student Details", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required TextInputType keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white24),
            prefixIcon: Icon(icon, color: Colors.blueAccent, size: 20),
            filled: true,
            fillColor: const Color(0xFF1A1A1A),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white10)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.blueAccent)),
          ),
        ),
      ],
    );
  }
}