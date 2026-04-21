// widgets/history_drawer.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text_demo/features/chat/domain/controllers/chat_controller.dart';
import 'package:speech_to_text_demo/features/chat/domain/controllers/history_controller.dart';

import '../../../../data/models/chat_history_model.dart';
import '../controllers/speech_controller.dart';

class HistoryDrawer extends ConsumerStatefulWidget {
  const HistoryDrawer({super.key});

  @override
  ConsumerState<HistoryDrawer> createState() => _HistoryDrawerState();
}

class _HistoryDrawerState extends ConsumerState<HistoryDrawer> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 50) {
      ref.read(historyProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToIndex(int index) {
    if (_scrollController.hasClients) {
      const itemHeight = 88.0;
      _scrollController.animateTo(
        index * itemHeight,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
      );
    }
  }

  void _selectPrevious() {
    final currentIndex = ref.read(selectedHistoryIndexProvider);
    if (currentIndex > 0) {
      ref.read(selectedHistoryIndexProvider.notifier).state = currentIndex - 1;
      _scrollToIndex(currentIndex - 1);
    }
  }

  void _selectNext() {
    final history = ref.read(historyProvider).items;
    final currentIndex = ref.read(selectedHistoryIndexProvider);
    if (currentIndex < history.length - 1) {
      ref.read(selectedHistoryIndexProvider.notifier).state = currentIndex + 1;
      _scrollToIndex(currentIndex + 1);
    }
  }

  void _confirmDelete(ChatHistoryModel item) {
    final preview = item.chat.isEmpty
        ? 'Empty conversation'
        : item.chat.last.message.length > 50
        ? '${item.chat.last.message.substring(0, 50)}...'
        : item.chat.last.message;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Session?'),
        content: Text('Delete chat session with $preview?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref
                  .read(speechControllerProvider.notifier)
                  .deleteHistoryEntry(item.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final historyState = ref.watch(historyProvider);
    final history = historyState.items;
    final selectedIndex = ref.watch(selectedHistoryIndexProvider);
    final theme = Theme.of(context);

    return Drawer(
      child: SafeArea(
        child: Focus(
          autofocus: false,
          onKeyEvent: (node, event) {
            if (event is KeyDownEvent) {
              if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
                _selectPrevious();
                return KeyEventResult.handled;
              } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
                _selectNext();
                return KeyEventResult.handled;
              } else if (event.logicalKey == LogicalKeyboardKey.enter) {
                final currentIndex = ref.read(selectedHistoryIndexProvider);
                if (history.isNotEmpty && currentIndex < history.length) {
                  ref
                      .read(chatProvider.notifier)
                      .loadSession(history[currentIndex]);
                  Navigator.pop(context);
                }
                return KeyEventResult.handled;
              }
            }
            return KeyEventResult.ignored;
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                child: Text(
                  'History',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: history.isEmpty
                    ? Center(
                        child: Text(
                          'No history available.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        itemCount:
                            history.length + (historyState.hasMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index >= history.length) {
                            return const Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Center(
                                child: SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                            );
                          }
                          final item = history[index];
                          final isSelected = index == selectedIndex;
                          final previewText = item.chat.isEmpty
                              ? 'Empty conversation'
                              : item.chat.last.message.length > 50
                              ? '${item.chat.last.message.substring(0, 50)}...'
                              : item.chat.last.message;
                          return ListTile(
                            selected: isSelected,
                            selectedTileColor: theme
                                .colorScheme
                                .primaryContainer
                                .withValues(alpha: 0.3),
                            leading: const Icon(Icons.history_rounded),
                            title: Text(
                              previewText,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              'Created: ${_formatDate(item.createdAt)}\nUpdated: ${_formatDate(item.updatedAt)}',
                              style: theme.textTheme.bodySmall,
                            ),
                            onTap: () {
                              ref
                                      .read(
                                        selectedHistoryIndexProvider.notifier,
                                      )
                                      .state =
                                  index;
                              ref.read(chatProvider.notifier).loadSession(item);
                              Navigator.pop(context);
                            },
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 20,
                              ),
                              onPressed: () => _confirmDelete(item),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
