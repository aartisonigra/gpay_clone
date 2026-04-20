import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:lottie/lottie.dart';

class VoiceAssistantUI extends StatefulWidget {
  const VoiceAssistantUI({super.key});

  @override
  State<VoiceAssistantUI> createState() => _VoiceAssistantUIState();
}

class _VoiceAssistantUIState extends State<VoiceAssistantUI> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _text = "Sambhadi rahyo chu... Bolo";
  FlutterTts flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(onResult: (val) => setState(() {
          _text = val.recognizedWords;
          if (val.hasConfidenceRating && val.confidence > 0) {
            _handleVoiceCommand(_text);
          }
        }));
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  void _handleVoiceCommand(String command) async {
    String cmd = command.toLowerCase();
    
    // Logic: "Send 500 to Rahul"
    if (cmd.contains("send") || cmd.contains("pay")) {
      await flutterTts.speak("Okay Aarti, processing payment of 500 to Rahul.");
      
      // Fake Processing Delay
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) Navigator.pop(context); // Success thay etle close
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 350,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Color(0xFF121212),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        children: [
          const Text("Aarti AI Assistant", style: TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          // 🌊 Lottie Animation for Voice Waves
          Lottie.network(
            'https://assets10.lottiefiles.com/packages/lf20_6p8ovm.json', // Voice wave animation
            height: 100,
            animate: _isListening,
          ),
          const SizedBox(height: 20),
          Text(_text, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 18)),
          const Spacer(),
          FloatingActionButton(
            onPressed: _listen,
            backgroundColor: _isListening ? Colors.redAccent : Colors.purpleAccent,
            child: Icon(_isListening ? Icons.mic : Icons.mic_none),
          ),
        ],
      ),
    );
  }
}