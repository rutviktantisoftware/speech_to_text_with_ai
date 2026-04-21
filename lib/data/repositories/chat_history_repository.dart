// data/repositories/chat_history_repository.dart
// Repository abstraction over Hive for chat history CRUD

import 'package:hive/hive.dart';
import '../models/chat_history_model.dart';

abstract class IChatHistoryRepository {
  List<ChatHistoryModel> getAll();
  Future<void> save(ChatHistoryModel entry);
  Future<void> delete(String id);
  Future<void> clearAll();
}

class ChatHistoryRepository implements IChatHistoryRepository {
  Box<ChatHistoryModel>? _box;

  Box<ChatHistoryModel> get box {
    _box ??= Hive.box<ChatHistoryModel>('chat_history_box');
    return _box!;
  }

  /// Returns all history entries
  @override
  List<ChatHistoryModel> getAll() {
    return box.values.toList();
  }

  @override
  Future<void> save(ChatHistoryModel entry) async {
    await box.put(entry.id, entry);
  }

  @override
  Future<void> delete(String id) async {
    await box.delete(id);
  }

  @override
  Future<void> clearAll() async {
    await box.clear();
  }
}
