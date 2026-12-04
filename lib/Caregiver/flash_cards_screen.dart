import 'package:flutter/material.dart';
import 'package:grad3/constants.dart';

class FlashCardsScreen extends StatelessWidget {
  const FlashCardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mockMessages = [
      {
        'fromCaregiver': false,
        'text': 'Good morning! How was the night?',
        'time': '08:15'
      },
      {
        'fromCaregiver': true,
        'text': 'He slept well, woke up once around 3 AM.',
        'time': '08:17'
      },
      {
        'fromCaregiver': false,
        'text': 'Can you send a photo of his breakfast?',
        'time': '08:18'
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat & Photos'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: mockMessages.length,
              itemBuilder: (context, index) {
                final msg = mockMessages[index];
                final isMe = msg['fromCaregiver'] as bool;
                return Align(
                  alignment:
                      isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isMe
                          ? kAccent.withOpacity(0.95)
                          : kSecondary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg['text'] as String,
                          style: TextStyle(
                            color: isMe ? Colors.white : kTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          msg['time'] as String,
                          style: TextStyle(
                            color: isMe
                                ? Colors.white70
                                : Colors.black.withOpacity(0.6),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
            decoration: BoxDecoration(
              color: kSecondary.withOpacity(0.55),
              border: const Border(
                top: BorderSide(color: Colors.black12),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.photo),
                  onPressed: () {
                    // Later: pick & send image
                  },
                ),
                const Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () {
                    // Later: send text message
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

