// domain/chat_message.dart

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final bool isLoading;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    this.isLoading = false,
  });

  factory ChatMessage.loading() =>
      ChatMessage(id: 'loading', text: '', isUser: false, isLoading: true);
}
