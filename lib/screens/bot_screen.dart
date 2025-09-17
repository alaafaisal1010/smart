import 'package:flutter/material.dart';
import '../widgets/chat_bubble.dart';
import '../services/bot_service.dart';

class BotScreen extends StatefulWidget {
  const BotScreen({super.key});

  @override
  State<BotScreen> createState() => _BotScreenState();
}

class _BotScreenState extends State<BotScreen> {
  final List<Map<String, dynamic>> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late BotService botService;
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    botService = BotService(token: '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');
    _sendWelcomeMessage();
  }

  Future<void> _sendWelcomeMessage() async {
    setState(() =>
        _messages.add({'text': '...جارٍ الاتصال بالبوت', 'isUser': false}));
    _scrollToBottom();

    try {
      final welcomeText = await botService.sendToHF("مرحبا");
      setState(() => _messages.add({'text': welcomeText, 'isUser': false}));
      _scrollToBottom();
    } catch (e) {
      setState(() =>
          _messages.add({'text': 'حدث خطأ أثناء الاتصال', 'isUser': false}));
      _scrollToBottom();
    }
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() => _messages.add({'text': text, 'isUser': true}));
    _controller.clear();
    _scrollToBottom();

    setState(() => _isTyping = true);

    String responseText;
    try {
      responseText = await botService.sendToHF(text);
    } catch (e) {
      responseText = 'حدث خطأ أثناء الاتصال';
    }

    setState(() {
      _isTyping = false;
      _messages.add({'text': responseText, 'isUser': false});
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 60,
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
        title: const Text('بوت AI'),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE3F2FD), Colors.white],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: _messages.length + (_isTyping ? 1 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemBuilder: (context, i) {
                    if (_isTyping && i == _messages.length) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              SizedBox(
                                  width: 6,
                                  height: 6,
                                  child: CircleAvatar(
                                      radius: 3,
                                      backgroundColor: Colors.black54)),
                              SizedBox(width: 4),
                              SizedBox(
                                  width: 6,
                                  height: 6,
                                  child: CircleAvatar(
                                      radius: 3,
                                      backgroundColor: Colors.black54)),
                              SizedBox(width: 4),
                              SizedBox(
                                  width: 6,
                                  height: 6,
                                  child: CircleAvatar(
                                      radius: 3,
                                      backgroundColor: Colors.black54)),
                            ],
                          ),
                        ),
                      );
                    }
                    final msg = _messages[i];
                    return ChatBubble(text: msg['text'], isUser: msg['isUser']);
                  },
                ),
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                color: Colors.white,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.send,
                        decoration: const InputDecoration(
                            hintText: 'اكتب رسالتك هنا...'),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      backgroundColor: Colors.blue[600],
                      child: IconButton(
                        icon: const Icon(Icons.send, color: Colors.white),
                        onPressed: _sendMessage,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
