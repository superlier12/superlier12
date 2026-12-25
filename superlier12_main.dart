import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() => runApp(const SuperlierApp());

class SuperlierApp extends StatelessWidget {
  const SuperlierApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Superlier12',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF071426),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF268CFF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const AssistantScreen(),
    );
  }
}

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  final TextEditingController _messageController = TextEditingController();

  String _status = 'Tap the microphone and speak';
  String _reply = 'Hello! I am Superlier12. How can I help you?';
  bool _isListening = false;
  bool _isThinking = false;

  // IMPORTANT:
  // Do not put a private AI API key in this app.
  // Create a secure backend and replace this URL with your backend endpoint.
  // The backend should accept: {"message": "..."}
  // and return: {"reply": "..."}.
  static const String assistantEndpoint =
      'https://YOUR-BACKEND.example.com/assistant';

  Future<void> _startListening() async {
    final available = await _speech.initialize(
      onStatus: (status) {
        if (mounted) setState(() => _status = status);
      },
      onError: (error) {
        if (mounted) setState(() => _status = 'Microphone error: ${error.errorMsg}');
      },
    );

    if (!available) {
      setState(() => _status = 'Speech recognition is not available.');
      return;
    }

    setState(() {
      _isListening = true;
      _status = 'Listening...';
    });

    await _speech.listen(
      onResult: (result) {
        setState(() => _messageController.text = result.recognizedWords);
        if (result.finalResult && result.recognizedWords.trim().isNotEmpty) {
          _sendMessage(result.recognizedWords);
        }
      },
    );
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    if (mounted) {
      setState(() {
        _isListening = false;
        _status = 'Tap the microphone and speak';
      });
    }
  }

  Future<void> _sendMessage([String? spokenText]) async {
    final message = (spokenText ?? _messageController.text).trim();
    if (message.isEmpty || _isThinking) return;

    setState(() {
      _isThinking = true;
      _status = 'Superlier12 is thinking...';
      _messageController.clear();
    });

    try {
      final response = await http
          .post(
            Uri.parse(assistantEndpoint),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'message': message}),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Server returned ${response.statusCode}');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final answer = data['reply']?.toString();

      if (answer == null || answer.isEmpty) {
        throw Exception('The server did not return a reply.');
      }

      if (!mounted) return;
      setState(() {
        _reply = answer;
        _status = 'Ready';
      });
      await _speak(answer);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _reply = 'I cannot connect right now. Check your internet connection '
            'and make sure the backend URL is configured.';
        _status = 'Connection problem';
      });
    } finally {
      if (mounted) setState(() => _isThinking = false);
    }
  }

  Future<void> _speak(String text) async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.48);
    await _tts.setPitch(1.05);
    await _tts.speak(text);
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SUPERLIER12',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 124,
                height: 124,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF35B7FF), Color(0xFF1455D9)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF268CFF).withOpacity(0.35),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    'S',
                    style: TextStyle(
                      fontSize: 68,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _status,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.lightBlueAccent),
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF10243D),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF24476D)),
                ),
                child: Text(
                  _reply,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, height: 1.5),
                ),
              ),
              const Spacer(),
              TextField(
                controller: _messageController,
                minLines: 1,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Type a message to Superlier12',
                  filled: true,
                  fillColor: const Color(0xFF10243D),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: IconButton(
                    tooltip: 'Send message',
                    onPressed: _isThinking ? null : () => _sendMessage(),
                    icon: const Icon(Icons.send),
                  ),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 76,
                height: 76,
                child: FloatingActionButton(
                  heroTag: 'microphone',
                  onPressed: _isListening ? _stopListening : _startListening,
                  backgroundColor: _isListening
                      ? Colors.redAccent
                      : const Color(0xFF1976D2),
                  child: Icon(
                    _isListening ? Icons.stop : Icons.mic,
                    size: 34,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Voice and text assistant',
                style: TextStyle(color: Colors.white60),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
