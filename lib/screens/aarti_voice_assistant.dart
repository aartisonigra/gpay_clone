import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'pay_amount_screen.dart';
import '../models/person_model.dart';

class AartiVoiceAssistant extends StatefulWidget {
  const AartiVoiceAssistant({super.key});

  @override
  State<AartiVoiceAssistant> createState() => _AartiVoiceAssistantState();
}

class _AartiVoiceAssistantState extends State<AartiVoiceAssistant> {
  late stt.SpeechToText _speech;
  late FlutterTts _flutterTts;

  bool _isListening = false;
  bool _isLoading = false;

  String _text = "Tap karo ane bolo 🎤";

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _flutterTts = FlutterTts();
    _initVoice();
  }

  // 🔊 INIT
  void _initVoice() async {
    await _speech.initialize();
    try {
      await _flutterTts.setLanguage("gu-IN");
      await _flutterTts.setPitch(1.0);
      await _flutterTts.setSpeechRate(0.5);
    } catch (e) {
      debugPrint("TTS error: $e");
    }
  }

  // 🎤 LISTEN
  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();

      if (available) {
        setState(() => _isListening = true);

        _speech.listen(
          localeId: "gu-IN",
          onResult: (val) {
            setState(() {
              _text = val.recognizedWords;

              if (val.finalResult) {
                _isListening = false;
                _processCommand(_text.toLowerCase());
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

  // 🧠 MAIN LOGIC
  Future<void> _processCommand(String command) async {
    setState(() => _isLoading = true);

    // 🎯 SMART PAYMENT NAVIGATION
    if (command.contains("pay") &&
        (command.contains("vidhi") || command.contains("mam"))) {
      await _flutterTts.speak("Vidhi Mam ne payment screen kholi rahi chu");

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (c) => PayAmountScreen(
                user: Person(
                  uid: "vidhi_sutaria_001",
                  name: "Vidhi Sutaria",
                  phone: "9876543210",
                  avatar: "assets/images/alice.jpg",
                  balance: 1000.0,
                  transactions: [],
                ),
              ),
            ),
          );
        }
      });

      setState(() => _isLoading = false);
      return;
    }

    // 🔐 API KEY (IMPORTANT: Replace)
    const String apiKey = "YOUR_API_KEY_HERE";

    try {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash-latest', // ✅ FIXED
        apiKey: apiKey,
      );

      final prompt =
          "User: $command. You are Aarti, Gujarati female assistant for GPay. Reply short and clear in Gujarati.";

      final response =
          await model.generateContent([Content.text(prompt)]);

      String reply =
          response.text ?? "Mane samajayu nathi 😅 fari bolo.";

      setState(() {
        _text = reply;
        _isLoading = false;
      });

      await _flutterTts.speak(reply);
    } catch (e) {
      setState(() {
        _isLoading = false;
        _text = "Connection problem 😢";
      });

      debugPrint("Gemini Error: $e");
      _showError("AI connection fail!");
    }
  }

  // ❌ ERROR UI
  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  // 🎨 UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text("Aarti Voice Assistant"),
        backgroundColor: const Color(0xFF1E1E1E),
      ),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🧠 RESPONSE TEXT
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                _isLoading ? "Aarti vichari rahi che..." : _text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 40),

            // 🎤 MIC BUTTON
            GestureDetector(
              onTap: _listen,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: _isListening ? 110 : 90,
                width: _isListening ? 110 : 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isListening
                      ? Colors.redAccent
                      : Colors.purpleAccent,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.withOpacity(0.6),
                      blurRadius: 20,
                    )
                  ],
                ),
                child: Icon(
                  _isListening ? Icons.mic : Icons.mic_none,
                  color: Colors.white,
                  size: 45,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // 📢 STATUS TEXT
            Text(
              _isListening
                  ? "Hu sambhali rahi chu..."
                  : "Tap karo ane bolo",
              style: TextStyle(
                color:
                    _isListening ? Colors.redAccent : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}