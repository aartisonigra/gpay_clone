import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class AartiChatbotScreen extends StatefulWidget {
  const AartiChatbotScreen({super.key});

  @override
  State<AartiChatbotScreen> createState() => _AartiChatbotScreenState();
}

class _AartiChatbotScreenState extends State<AartiChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, String>> _messages = [
    {
      "role": "bot",
      "message": "Namaste! Hu Aarti chu 😊 Tamne GPay Clone ma kai help joie che?"
    }
  ];

  late stt.SpeechToText _speech;
  late FlutterTts _flutterTts;

  bool _isListening = false;
  bool _isBotTyping = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _flutterTts = FlutterTts();
    _setupTts();
  }

  void _setupTts() async {
    try {
      await _flutterTts.setLanguage("gu-IN");
      await _flutterTts.setPitch(1.0);
      await _flutterTts.setSpeechRate(0.5);
    } catch (e) {
      debugPrint("TTS error: $e");
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          localeId: "gu-IN",
          onResult: (val) {
            setState(() {
              _controller.text = val.recognizedWords;
              if (val.finalResult) {
                _isListening = false;
                _sendMessage();
              }
            });
          },
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  // 🔥 GEMINI FUNCTION FIXED
  Future<void> _getSmartResponse(String userText) async {
    setState(() => _isBotTyping = true);

    const String apiKey = "YOUR_API_KEY_HERE"; // 🔐 replace

    try {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash-latest', // ✅ FIXED
        apiKey: apiKey,
      );

      final prompt =
          "User: $userText. You are Aarti, a friendly Gujarati AI assistant for GPay app. Reply short in Gujarati.";

      final response =
          await model.generateContent([Content.text(prompt)]);

      String botReply = response.text ??
          "Mane samajayu nathi 😅 fari try karo.";

      setState(() {
        _messages.add({"role": "bot", "message": botReply});
        _isBotTyping = false;
      });

      _scrollToBottom();
      await _flutterTts.speak(botReply);
    } catch (e) {
      setState(() => _isBotTyping = false);
      debugPrint("Gemini Error: $e");

      _showError("AI connection fail 😢");
    }
  }

  void _sendMessage() {
    if (_controller.text.trim().isEmpty) return;

    String userMsg = _controller.text;

    setState(() {
      _messages.add({"role": "user", "message": userMsg});
      _controller.clear();
    });

    _scrollToBottom();
    _getSmartResponse(userMsg);
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true, // ✅ FIX
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("Aarti AI Assistant"),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  bool isUser = _messages[index]['role'] == "user";

                  return Align(
                    alignment: isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      constraints: BoxConstraints(
                          maxWidth:
                              MediaQuery.of(context).size.width * 0.75),
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isUser
                            ? Colors.deepPurple
                            : Colors.grey[900],
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        _messages[index]['message']!,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  );
                },
              ),
            ),

            if (_isBotTyping)
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  "Aarti vichari rahi che...",
                  style: TextStyle(color: Colors.purple),
                ),
              ),

            _buildInputArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(10), // ✅ FIXED
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E1E),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor:
                _isListening ? Colors.red : Colors.grey[800],
            child: IconButton(
              icon: Icon(
                _isListening ? Icons.mic : Icons.mic_none,
                color: Colors.white,
              ),
              onPressed: _listen,
            ),
          ),
          const SizedBox(width: 8),

          Expanded(
            child: TextField(
              controller: _controller,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Message...",
                hintStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.black,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),

          IconButton(
            icon: const Icon(Icons.send, color: Colors.purple),
            onPressed: _sendMessage,
          ),
        ],
      ),
    );
  }
}