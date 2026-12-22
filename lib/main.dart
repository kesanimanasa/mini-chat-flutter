import 'package:flutter/material.dart';

void main() {
  runApp(const MiniChatApp());
}

class MiniChatApp extends StatelessWidget {
  const MiniChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mini Chat',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1F1F1F),
        ),
      ),
      home: const ChatScreen(),
    );
  }
}

// Message data
class ChatMessage {
  final String sender;
  final String english;
  final String telugu;
  final String time;
  bool translated;

  ChatMessage({
    required this.sender,
    required this.english,
    required this.telugu,
    required this.time,
    this.translated = false,
  });
}

// Chat screen
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController controller =
      TextEditingController();

  final ScrollController scrollController =
      ScrollController();

  final List<ChatMessage> messages = [
    ChatMessage(
      sender: 'Ravi',
      english: 'Good morning!',
      telugu: 'శుభోదయం!',
      time: '09:00 AM',
    ),
    ChatMessage(
      sender: 'Me',
      english: 'How are you?',
      telugu: 'మీరు ఎలా ఉన్నారు?',
      time: '09:01 AM',
    ),
    ChatMessage(
      sender: 'Ravi',
      english: 'I am fine, thank you.',
      telugu: 'నేను బాగున్నాను, ధన్యవాదాలు.',
      time: '09:02 AM',
    ),
    ChatMessage(
      sender: 'Ravi',
      english: 'Are you coming to the meeting?',
      telugu: 'మీరు సమావేశానికి వస్తున్నారా?',
      time: '09:03 AM',
    ),
    ChatMessage(
      sender: 'Me',
      english: 'Yes, I will be there at 10.',
      telugu: 'అవును, నేను 10 గంటలకు అక్కడ ఉంటాను.',
      time: '09:04 AM',
    ),
  ];

  void sendMessage() {
    String text = controller.text.trim();

    if (text.isEmpty) {
      return;
    }

    setState(() {
      messages.add(
        ChatMessage(
          sender: 'Me',
          english: text,
          telugu: text,
          time: TimeOfDay.now().format(context),
        ),
      );

      controller.clear();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mini Chat'),
        centerTitle: true,
      ),

      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return MessageBubble(
                  message: messages[index],
                  onTranslate: () {
                    setState(() {
                      messages[index].translated =
                          !messages[index].translated;
                    });
                  },
                );
              },
            ),
          ),

          // Message input
          Container(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    onSubmitted: (_) => sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      filled: true,
                      fillColor: Colors.grey[900],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                ElevatedButton(
                  onPressed: sendMessage,
                  child: const Text('Send'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Individual message widget
class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback onTranslate;

  const MessageBubble({
    super.key,
    required this.message,
    required this.onTranslate,
  });

  @override
  Widget build(BuildContext context) {
    bool isMe = message.sender == 'Me';

    return Align(
      alignment:
          isMe ? Alignment.centerRight : Alignment.centerLeft,

      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: isMe
              ? Colors.blue.shade800
              : Colors.grey.shade800,
          borderRadius: BorderRadius.circular(15),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.sender,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              message.translated
                  ? message.telugu
                  : message.english,
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 4),

            Text(
              message.time,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.white70,
              ),
            ),

            TextButton(
              onPressed: onTranslate,
              child: Text(
                message.translated
                    ? 'Show English'
                    : 'Translate to Telugu',
              ),
            ),
          ],
        ),
      ),
    );
  }
}