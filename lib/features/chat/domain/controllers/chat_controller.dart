// domain/chat_controller.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:speech_to_text_demo/data/models/chat_history_model.dart';
import 'package:speech_to_text_demo/data/repositories/chat_history_repository.dart';
import 'package:speech_to_text_demo/features/chat/domain/entities/chat_message.dart';
import 'package:uuid/uuid.dart';
import 'history_controller.dart';

class ChatController extends StateNotifier<List<ChatMessage>> {
  final ChatHistoryRepository _repo;
  final Ref _ref;
  final _uuid = const Uuid();
  String? _currentSessionId;

  ChatController({required ChatHistoryRepository repo, required Ref ref})
    : _repo = repo,
      _ref = ref,
      super([]) {
    _startNewSession();
  }

  void _startNewSession() {
    _currentSessionId = _uuid.v4();
    _chat = model.startChat();
    state = [
      ChatMessage(
        id: _uuid.v4(),
        text: 'What can I help you with?',
        isUser: false,
      ),
    ];
  }

  void loadHistory() {
    final sessions = _repo.getAll();
    if (sessions.isEmpty) {
      _startNewSession();
      return;
    }

    sessions.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    loadSession(sessions.first);
  }

  void loadSession(ChatSessionModel session) {
    _currentSessionId = session.id;
    _chat = model.startChat();

    final messages = <ChatMessage>[];
    for (final chat in session.chat) {
      messages.add(ChatMessage(id: chat.id, text: chat.message, isUser: true));
      messages.add(
        ChatMessage(id: chat.id, text: chat.response, isUser: false),
      );
    }
    if (messages.isEmpty) {
      _startNewSession();
    } else {
      state = messages;
      _chat = model.startChat();
    }
  }

  final model = GenerativeModel(
    model: 'gemini-2.5-flash-lite',
    apiKey: dotenv.env['GEMINI_API_KEY'] ?? '',
  );

  ChatSession? _chat;

  Future<void> sendMessage(String message) async {
    if (message.isEmpty) return;

    final userMsgId = _uuid.v4();
    state = [...state, ChatMessage(id: userMsgId, text: message, isUser: true)];
    state = [...state, ChatMessage.loading()];

    String sessionId = _currentSessionId ?? _uuid.v4();
    final chatMsg = ChatMessageModel.create(
      id: userMsgId,
      message: message,
      response: '',
    );

    var sessions = _repo.getAll();
    var session = sessions.firstWhere(
      (s) => s.id == sessionId,
      orElse: () => ChatSessionModel.create(id: sessionId),
    );

    final updatedChat = [...session.chat, chatMsg];
    session = session.copyWith(chat: updatedChat, updatedAt: DateTime.now());
    await _repo.save(session);
    _currentSessionId = sessionId;
    _updateHistoryProvider();

    _chat ??= model.startChat();

    try {
      final response = await _chat!.sendMessage(Content.text(message));
      final updated = state.where((m) => !m.isLoading).toList();
      if (response.text != null) {
        final asstMsgId = _uuid.v4();
        state = [
          ...updated,
          ChatMessage(id: asstMsgId, text: response.text!, isUser: false),
        ];

        final asstChatMsg = ChatMessageModel.create(
          id: asstMsgId,
          message: message,
          response: response.text!,
        );

        sessions = _repo.getAll();
        session = sessions.firstWhere((s) => s.id == sessionId);
        final updatedSessionChat = [...session.chat];
        updatedSessionChat[updatedSessionChat.length - 1] = asstChatMsg;

        final updatedSession = session.copyWith(
          chat: updatedSessionChat,
          updatedAt: DateTime.now(),
        );
        await _repo.save(updatedSession);
        _updateHistoryProvider();
      } else {
        state = updated;
      }
    } catch (e) {
      final updated = state.where((m) => !m.isLoading).toList();
      state = [
        ...updated,
        ChatMessage(
          id: _uuid.v4(),
          text: "Error: ${e.toString()}",
          isUser: false,
        ),
      ];
    }
  }

  Future<void> createNewSession() async {
    _startNewSession();
    _ref.read(selectedHistoryIndexProvider.notifier).state = 0;
  }

  void _updateHistoryProvider() {
    _ref.read(historyProvider.notifier).refresh();
  }
}

final chatProvider = StateNotifierProvider<ChatController, List<ChatMessage>>((
  ref,
) {
  return ChatController(repo: ref.watch(_chatHistoryRepoProvider), ref: ref);
});

final _chatHistoryRepoProvider = Provider<ChatHistoryRepository>(
  (_) => ChatHistoryRepository(),
);
