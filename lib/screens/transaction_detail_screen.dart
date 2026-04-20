import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:intl/intl.dart'; 
import '../models/person_model.dart';
import 'pay_amount_screen.dart';

class TransactionDetailScreen extends StatefulWidget {
  final Person user;
  final String currentLanguage;

  const TransactionDetailScreen({
    super.key, 
    required this.user, 
    this.currentLanguage = "Gujarati"
  });

  @override
  State<TransactionDetailScreen> createState() => _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late ConfettiController _confettiController;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String? _currentUid = FirebaseAuth.instance.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  String _t(String en, String gu) => widget.currentLanguage == "Gujarati" ? gu : en;

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  // --- 🎁 REWARD & OFFER HANDLERS ---
  void _handleOfferClick(String offerTitle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1F1F1F),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(offerTitle, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(_t("This offer will be applied automatically on your next transaction above ₹500.", 
                        "આ ઓફર તમારા ₹500 થી વધુના આગામી ટ્રાન્ઝેક્શન પર આપમેળે લાગુ થશે."),
                    style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(_t("Got it", "સમજાઈ ગયું"), style: const TextStyle(color: Colors.blueAccent)))
        ],
      ),
    );
  }

  void _showGiftReward() {
    _confettiController.play();
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: const Color(0xFF2D2D2D), borderRadius: BorderRadius.circular(30)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.card_giftcard_rounded, color: Colors.orangeAccent, size: 80),
              const SizedBox(height: 20),
              Text(_t("You Won a Scratch Card!", "તમે સ્ક્રેચ કાર્ડ જીત્યા છો!"), 
                   style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text("₹5 - ₹50 Cashback", style: TextStyle(color: Colors.greenAccent, fontSize: 24, fontWeight: FontWeight.w900)),
              const SizedBox(height: 25),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, shape: StadiumBorder()),
                onPressed: () => Navigator.pop(context),
                child: Text(_t("Claim Now", "અત્યારે મેળવો")),
              )
            ],
          ),
        ),
      ),
    );
  }

  // --- 🚀 MESSAGE & TRANSACTION LOGIC ---
  void _handleSendMessage(String text, {String type = "text"}) async {
    if (text.trim().isEmpty || _currentUid == null) return;

    final messageData = {
      "text": text,
      "senderId": _currentUid,
      "receiverId": widget.user.uid,
      "timestamp": FieldValue.serverTimestamp(),
      "type": type,
      "status": type == "request" ? "pending" : "completed"
    };

    if (type == "text") _messageController.clear();
    await _db.collection('chats').add(messageData);

    if (type == "payment") {
      // History collection updates for both users
      await _db.collection('users').doc(_currentUid).collection('transactions').add({
        'title': 'Paid to ${widget.user.name}',
        'amount': text.replaceAll('₹', ''),
        'date': FieldValue.serverTimestamp(),
        'type': 'debit',
        'status': 'Success',
      });
    }
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: const Color(0xFF1F1F1F),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
        title: Row(
          children: [
            CircleAvatar(radius: 18, backgroundColor: Colors.blueGrey, child: Text(widget.user.name[0])),
            const SizedBox(width: 12),
            Text(widget.user.name, style: const TextStyle(fontSize: 16, color: Colors.white)),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.card_giftcard, color: Colors.orangeAccent), onPressed: _showGiftReward),
          const SizedBox(width: 5),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              _buildRewardBanner(),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _db.collection('chats').orderBy('timestamp', descending: false).snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                    
                    var docs = snapshot.data!.docs.where((doc) {
                      var data = doc.data() as Map<String, dynamic>;
                      return (data['senderId'] == _currentUid && data['receiverId'] == widget.user.uid) ||
                             (data['senderId'] == widget.user.uid && data['receiverId'] == _currentUid);
                    }).toList();

                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(15, 20, 15, 100),
                      itemCount: docs.length,
                      itemBuilder: (context, index) => _buildChatBubble(docs[index].data() as Map<String, dynamic>),
                    );
                  },
                ),
              ),
              _buildBottomControls(),
            ],
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              colors: const [Colors.green, Colors.blue, Colors.orange, Colors.pink],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardBanner() {
    return InkWell(
      onTap: () => _handleOfferClick(_t("Exclusive Cashback Offer", "ખાસ કેશબેક ઓફર")),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Colors.blueAccent.withOpacity(0.2), Colors.purpleAccent.withOpacity(0.1)]),
          border: const Border(bottom: BorderSide(color: Colors.white10))
        ),
        child: Row(
          children: [
            const Icon(Icons.stars_rounded, color: Colors.blueAccent, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(_t("Click to Activate: 50% OFF on next payment", "સક્રિય કરવા ક્લિક કરો: આગલી ચુકવણી પર 50% છૂટ"), 
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
            ),
            const Icon(Icons.chevron_right, color: Colors.white38, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 35),
      decoration: const BoxDecoration(
        color: Color(0xFF1F1F1F),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 10)]
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _messageController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: _t("Send money or message", "પૈસા અથવા સંદેશ મોકલો"),
              hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
              filled: true,
              fillColor: Colors.white.withOpacity(0.05),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
              prefixIcon: const Icon(Icons.currency_rupee_rounded, color: Colors.blueAccent),
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(_t("Pay", "ચુકવો"), Colors.blueAccent, Colors.white, () async {
                  final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => PayAmountScreen(user: widget.user)));
                  if (result != null) { 
                    _handleSendMessage("₹$result", type: "payment");
                    _showGiftReward(); // Payment thતા જ ગિફ્ટ બતાવો
                  }
                }),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(_t("Request", "વિનંતી"), Colors.white10, Colors.white, () {
                   _handleSendMessage("₹", type: "request");
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String label, Color bg, Color textCol, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg, 
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
      ),
      child: Text(label, style: TextStyle(color: textCol, fontWeight: FontWeight.bold, fontSize: 16)),
    );
  }

  Widget _buildChatBubble(Map<String, dynamic> data) {
    bool isMe = data['senderId'] == _currentUid;
    String type = data['type'] ?? "text";
    String text = data['text'] ?? "";
    
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
        decoration: BoxDecoration(
          color: type == "payment" ? (isMe ? Colors.green.shade900 : Colors.blueGrey.shade800) : (isMe ? const Color(0xFF0D47A1) : const Color(0xFF2C2C2C)),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (type == "payment") const Icon(Icons.verified_rounded, color: Colors.white70, size: 16),
            Text(text, style: TextStyle(color: Colors.white, fontSize: type == "payment" ? 24 : 15, fontWeight: type == "payment" ? FontWeight.bold : FontWeight.normal)),
            const SizedBox(height: 4),
            Text(type == "payment" ? _t("Successful", "સફળ") : "", style: const TextStyle(color: Colors.white38, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}