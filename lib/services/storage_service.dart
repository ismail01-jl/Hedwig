import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/message_model.dart';

class StorageService {
  static const String key = "chats";

  static Future<void> saveChats(List<List<MessageModel>> allChats) async {
    final prefs = await SharedPreferences.getInstance();

    final encoded = allChats.map((chat) {
      return jsonEncode(chat.map((m) => m.toJson()).toList());
    }).toList();

    await prefs.setStringList(key, encoded);
  }

  static Future<List<List<MessageModel>>> loadChats() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(key);

    if (data == null) return [[]];

    return data.map((chatString) {
      final decoded = jsonDecode(chatString) as List;
      return decoded.map((m) => MessageModel.fromJson(m)).toList();
    }).toList();
  }

  static Future<void> clearChats() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}