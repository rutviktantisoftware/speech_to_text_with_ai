// domain/history_controller.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text_demo/data/repositories/chat_history_repository.dart';
import 'package:speech_to_text_demo/features/chat/domain/states/history_state.dart';

class HistoryController extends StateNotifier<HistoryState> {
  final ChatHistoryRepository _repo;
  int _currentMax = 20;
  static const int _pageSize = 20;

  HistoryController(this._repo) : super(HistoryState()) {
    refresh();
  }

  void loadMore() {
    if (!state.hasMore) return;
    _currentMax += _pageSize;
    _fetch();
  }

  void refresh() {
    _fetch();
  }

  void remove(String id) {
    final newItems = state.items.where((e) => e.id != id).toList();
    state = HistoryState(items: newItems, hasMore: state.hasMore);
  }

  void clear() {
    state = HistoryState();
  }

  void _fetch() {
    try {
      final allItems = _repo.getAll();
      allItems.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

      final items = allItems.take(_currentMax).toList();
      state = HistoryState(
        items: items,
        hasMore: items.length < allItems.length,
      );
    } catch (e, _) {
      state = HistoryState();
    }
  }
}

final historyProvider = StateNotifierProvider<HistoryController, HistoryState>((
  ref,
) {
  return HistoryController(ref.watch(_chatHistoryRepoProvider));
});

final _chatHistoryRepoProvider = Provider<ChatHistoryRepository>(
  (_) => ChatHistoryRepository(),
);

final selectedHistoryIndexProvider = StateProvider<int>((ref) => -1);
