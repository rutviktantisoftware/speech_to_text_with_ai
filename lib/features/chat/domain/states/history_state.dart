// domain/history_state.dart

import 'package:speech_to_text_demo/data/models/chat_history_model.dart';

class HistoryState {
  final List<ChatHistoryModel> items;
  final bool hasMore;

  HistoryState({this.items = const [], this.hasMore = false});

  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;
  int get length => items.length;
  ChatHistoryModel operator [](int index) => items[index];
}
