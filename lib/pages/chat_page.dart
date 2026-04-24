import 'package:flutter/material.dart';
import '../models/message_model.dart';
import '../services/llama_service.dart';
import '../services/storage_service.dart';
import '../widgets/message_input.widget.dart';
import '../widgets/message_bubble.widget.dart';
import '../widgets/chat_drawer.widget.dart';

class ChatPage extends StatefulWidget {
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  List<List<MessageModel>> allChats = [[]];
  int currentChatIndex = 0;

  List<MessageModel> get chat {
    if (allChats.isEmpty) return [];
    if (currentChatIndex >= allChats.length) return [];
    return allChats[currentChatIndex];
  }
  final TextEditingController controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    loadChats();
  }

  Future<void> loadChats() async {
    final data = await StorageService.loadChats();

    setState(() {
      if (data.isEmpty) {
        allChats = [[]]; // ✅ always keep at least one chat
      } else {
        allChats = data;
      }
    });

    scrollToBottom();
  }

  Future<void> saveChats() async {
    await StorageService.saveChats(allChats);
  }

  void scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> sendMessage() async {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    controller.clear();

    // User message
    setState(() {
      chat.add(MessageModel(
        isUser: true,
        message: text,
        time: DateTime.now(),
      ));
    });

    scrollToBottom();

    // AI response
    final reply = await LlamaService.sendMessage(text);

    setState(() {
      chat.add(MessageModel(
        isUser: false,
        message: reply,
        time: DateTime.now(),
      ));
    });

    scrollToBottom(); // ✅ scroll after AI msg

    await saveChats();
  }

  void addChat() {
    setState(() {
      allChats.add([]);
      currentChatIndex = allChats.length - 1;
    });
    saveChats();
  }

  void deleteChat(int index) {
    setState(() {
      allChats.removeAt(index);

      // ✅ prevent empty list
      if (allChats.isEmpty) {
        allChats.add([]);
      }

      currentChatIndex = 0;
    });

    saveChats();
  }

  void selectChat(int index) {
    setState(() => currentChatIndex = index);
    Navigator.pop(context);

    scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: ChatDrawer(
        allChats: allChats,
        currentIndex: currentChatIndex,
        onSelect: selectChat,
        onDelete: deleteChat,
        onAdd: addChat,
      ),

      // 🔥 BEAUTIFUL APPBAR WITH OWL
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple, Colors.indigo],
            ),
          ),
        ),
        title: Row(
          children: [
            const SizedBox(width: 10),
            const Text(
              "Hedwig Chat",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),

      // 🔥 BODY
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(10),
              itemCount: chat.length,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: MessageBubble(message: chat[i]),
              ),
            ),
          ),

          // INPUT
          MessageInput(
            controller: controller,
            onSend: sendMessage,
            onTap: scrollToBottom,
          ),
        ],
      ),
    );
  }
}