/**
 * Developed by DinkAdink Team in collaboration with Innovation Center
 * 
 * DinkAdink Members:
 * 1. Getaneh Sintayehu
 * 2. Getaneh Desie
 * 3. Gedu Silamlak
 * 4. Gebre Maryam Difabaw
 * 5. Habtamu Belete
 */

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import '../services/chat_service.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [
    {
      'sender': 'bot',
      'text': 'እንኳን ወደ ጎንደር ዩኒቨርሲቲ ስማርት ረዳት በሰላም መጡ! ምን ላግዝህ?'
    }
  ];
  
  final ScrollController _scrollController = ScrollController();
  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();
  final ChatService _chatService = ChatService(); 
  bool _isListening = false;
  String _pendingAction = ""; 

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() async {
    await _tts.setVolume(1.0);
    await _tts.setSpeechRate(0.5);
    await _tts.setPitch(1.0);
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(onResult: (val) {
          setState(() => _controller.text = val.recognizedWords);
          if (val.finalResult) {
            setState(() => _isListening = false);
            _handleMessage(val.recognizedWords);
          }
        });
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  Future<void> _speak(String text) async {
    String cleanText = text.replaceAll(RegExp(r'\[.*?\]'), "").trim();
    if (cleanText.isEmpty) return;
    bool isAmharic = cleanText.contains(RegExp(r'[\u1200-\u137F]'));
    await _tts.setLanguage(isAmharic ? "am-ET" : "en-US");
    await _tts.speak(cleanText);
  }

  Future<void> _handleMessage(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add({'sender': 'user', 'text': text});
    });
    _controller.clear();
    _scrollToBottom();

    final response = await _chatService.getAiResponse(text);
    
    if (response == "[CONFIRM_MOVE]" && _pendingAction.isNotEmpty) {
      if (mounted) Navigator.pop(context, _pendingAction);
      return;
    }

    String displayReply = response;
    
    if (response.contains("[PROMPT_MARAKI]")) {
      _pendingAction = "move_maraki";
      displayReply = response.replaceAll("[PROMPT_MARAKI]", "");
    } else if (response.contains("[PROMPT_FASIL]")) {
      _pendingAction = "move_fasil";
      displayReply = response.replaceAll("[PROMPT_FASIL]", "");
    } else if (response.contains("[PROMPT_TEWODROS]")) {
      _pendingAction = "move_tewodros";
      displayReply = response.replaceAll("[PROMPT_TEWODROS]", "");
    } else if (response.contains("[PROMPT_GC]")) {
      _pendingAction = "move_gc";
      displayReply = response.replaceAll("[PROMPT_GC]", "");
    } else if (response.contains("[PROMPT_TEDA]")) {
      _pendingAction = "move_teda";
      displayReply = response.replaceAll("[PROMPT_TEDA]", "");
    }

    setState(() {
      _messages.add({'sender': 'bot', 'text': displayReply});
    });

    _speak(displayReply);
    _scrollToBottom();
  }

  Future<void> _shareOnTelegram() async {
    // 1. ቦክሱን ወዲያውኑ ያሳያል (Instant Dialog)
    String? result = await showDialog<String>(
      context: context,
      builder: (context) {
        String input = "";
        return AlertDialog(
          title: const Text("Share Location on Telegram"),
          content: TextField(
            onChanged: (val) => input = val,
            decoration: const InputDecoration(hintText: "Username (optional)"),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, null), child: const Text("CANCEL", style: TextStyle(color: Colors.red))),
            TextButton(onPressed: () => Navigator.pop(context, ""), child: const Text("PICK CONTACT")),
            ElevatedButton(onPressed: () => Navigator.pop(context, input), child: const Text("SHARE")),
          ],
        );
      },
    );

    if (result == null) return;

    try {
      // 2. ተጠቃሚው SHARE ካለ በኋላ ቦታውን መፈለግ ይጀምራል
      Position? position = await Geolocator.getLastKnownPosition();
      position ??= await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.medium);

      String deepLink = "uogmap://location?lat=${position.latitude}&lng=${position.longitude}";
      String message = "የጎንደር ዩኒቨርሲቲ ካምፓስ ውስጥ እዚህ ጋር ነኝ፣ ሊንኩን በመንካት ማፑ ላይ እዩኝ፦ $deepLink";

      Uri telegramUrl;
      if (result.isNotEmpty) {
        String username = result.startsWith("@") ? result.substring(1) : result;
        telegramUrl = Uri.parse("https://t.me/$username?text=${Uri.encodeComponent(message)}");
      } else {
        telegramUrl = Uri.parse("tg://msg?text=${Uri.encodeComponent(message)}");
      }

      if (await canLaunchUrl(telegramUrl)) {
        await launchUrl(telegramUrl, mode: LaunchMode.externalApplication);
        if (mounted) Navigator.pop(context); 
      } else {
        // Fallback for Web/HTTPS
        await launchUrl(Uri.parse("https://t.me/share/url?url=${Uri.encodeComponent(deepLink)}&text=${Uri.encodeComponent(message)}"), mode: LaunchMode.externalApplication);
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('UoG Chatbot'),
        backgroundColor: const Color(0xFF003366),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.telegram, size: 30),
            onPressed: _shareOnTelegram,
            tooltip: "Telegram Share",
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, i) {
                final isUser = _messages[i]['sender'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isUser ? const Color(0xFF003366) : Colors.grey[200],
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      _messages[i]['text']!,
                      style: TextStyle(color: isUser ? Colors.white : Colors.black87),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Colors.grey[300]!))),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(_isListening ? Icons.mic : Icons.mic_none, color: Colors.red),
                  onPressed: _listen,
                ),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onSubmitted: _handleMessage,
                    decoration: const InputDecoration(hintText: 'ጥያቄዎን እዚህ ይጻፉ...', border: InputBorder.none),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Color(0xFF003366)),
                  onPressed: () => _handleMessage(_controller.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tts.stop();
    _speech.stop();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
