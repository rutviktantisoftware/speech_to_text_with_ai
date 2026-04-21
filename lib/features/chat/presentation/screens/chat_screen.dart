// features/speech/presentation/screens/home_screen.dart
// Main speech recognition screen

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text_demo/features/chat/domain/controllers/chat_controller.dart';
import 'package:speech_to_text_demo/features/chat/presentation/widgets/chat_message_bubble.dart';
import 'package:speech_to_text_demo/features/chat/presentation/widgets/message_composer.dart';
import 'package:speech_to_text_demo/features/chat/presentation/widgets/history_drawer.dart';

import '../../../../core/providers/theme_provider.dart';
import '../../../../core/router/app_router.dart';
import '../controllers/speech_controller.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final ValueNotifier<bool> _showScrollDown = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final show =
        _scrollController.hasClients && _scrollController.position.pixels > 50;
    if (show != _showScrollDown.value) {
      _showScrollDown.value = show;
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _showScrollDown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(speechControllerProvider.select((s) => s.displayText), (
      _,
      next,
    ) {
      if (next != _textController.text) {
        _textController.text = next;
      }
    });

    final state = ref.watch(speechControllerProvider);
    final conversation = ref.watch(chatProvider);

    final controller = ref.read(speechControllerProvider.notifier);
    final chatController = ref.read(chatProvider.notifier);
    final themeNotifier = ref.read(themeModeProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomKeyboardPadding = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        scrolledUnderElevation: 0,
        title: const Text('VoiceScribe'),
        actions: [
          IconButton(
            tooltip: 'New Chat',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => chatController.createNewSession(),
          ),
          IconButton(
            tooltip: 'Toggle theme',
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              
              ),
            ),
            onPressed: themeNotifier.toggle,
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => Navigator.pushNamed(context, AppRouter.settings),
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: const HistoryDrawer(),
      floatingActionButton: ValueListenableBuilder<bool>(
        valueListenable: _showScrollDown,
        builder: (context, show, child) {
          if (!show) return const SizedBox.shrink();
          return FloatingActionButton.small(
            heroTag: 'scrollDown',
            onPressed: _scrollToBottom,
            child: const Icon(Icons.keyboard_arrow_down),
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + bottomKeyboardPadding),
        child: MessageComposer(
          controller: _textController,
          isListening: state.isListening,
          onMicTap: controller.toggleListening,
          soundLevel: state.soundLevel,
          onSend: () {
            if (_textController.text.isEmpty) return;
            chatController.sendMessage(_textController.text);
            controller.clearText();
            _textController.clear();
          },
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              reverse: true,
              itemCount: conversation.length,
              itemBuilder: (context, index) {
                final message = conversation.reversed.toList()[index];
                return ChatMessageBubble(message: message);
              },
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
