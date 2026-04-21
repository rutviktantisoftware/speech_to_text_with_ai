// data/models/chat_history_model.dart

import 'package:hive/hive.dart';

part 'chat_history_model.g.dart';

@HiveType(typeId: 2)
class ChatSessionModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime createdAt;

  @HiveField(2)
  final DateTime updatedAt;

  @HiveField(3)
  final List<ChatMessageModel> chat;

  ChatSessionModel({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.chat,
  });

  factory ChatSessionModel.create({required String id}) {
    final now = DateTime.now();
    return ChatSessionModel(id: id, createdAt: now, updatedAt: now, chat: []);
  }

  ChatSessionModel copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<ChatMessageModel>? chat,
  }) {
    return ChatSessionModel(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      chat: chat ?? this.chat,
    );
  }
}

@HiveType(typeId: 3)
class ChatMessageModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime createdAt;

  @HiveField(2)
  final DateTime updatedAt;

  @HiveField(3)
  final String message;

  @HiveField(4)
  final String response;

  ChatMessageModel({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.message,
    required this.response,
  });

  factory ChatMessageModel.create({
    required String id,
    required String message,
    required String response,
  }) {
    final now = DateTime.now();
    return ChatMessageModel(
      id: id,
      createdAt: now,
      updatedAt: now,
      message: message,
      response: response,
    );
  }

  ChatMessageModel copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? message,
    String? response,
  }) {
    return ChatMessageModel(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      message: message ?? this.message,
      response: response ?? this.response,
    );
  }
}

// Alias for backward compatibility
typedef ChatHistoryModel = ChatSessionModel;
