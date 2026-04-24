import 'package:flutter/material.dart';
import '../models/message_model.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;

  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8)
          .copyWith(
        left: message.isUser ? 20 : 80,
        right: message.isUser ? 80 : 20,
      ),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: message.isUser ? Colors.grey[300] : Colors.deepPurple,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        message.message,
        style: TextStyle(
          color: message.isUser ? Colors.black : Colors.white,
        ),
      ),
    );
  }
}