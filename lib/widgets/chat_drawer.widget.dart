import 'package:flutter/material.dart';
import '../models/message_model.dart';

class ChatDrawer extends StatelessWidget {
  final List<List<MessageModel>> allChats;
  final int currentIndex;
  final Function(int) onSelect;
  final Function(int) onDelete;
  final VoidCallback onAdd;

  const ChatDrawer({
    super.key,
    required this.allChats,
    required this.currentIndex,
    required this.onSelect,
    required this.onDelete,
    required this.onAdd,
  });

  String title(int index) {
    if (allChats[index].isEmpty) return "Chat ${index + 1}";
    return allChats[index].first.message;
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          const DrawerHeader(child: Text("Chats")),
          Expanded(
            child: ListView.builder(
              itemCount: allChats.length,
              itemBuilder: (_, i) => ListTile(
                selected: i == currentIndex,
                title: Text(title(i)),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => onDelete(i),
                ),
                onTap: () => onSelect(i),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text("New Chat"),
            onTap: onAdd,
          )
        ],
      ),
    );
  }
}