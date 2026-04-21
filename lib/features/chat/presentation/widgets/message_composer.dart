// widgets/message_composer.dart

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import 'mic_button.dart';

class MessageComposer extends StatelessWidget {
  final TextEditingController controller;
  final bool isListening;
  final VoidCallback onMicTap;
  final double soundLevel;
  final VoidCallback onSend;

  const MessageComposer({
    super.key,
    required this.controller,
    required this.isListening,
    required this.onMicTap,
    required this.soundLevel,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;


    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final hasText = controller.text.isNotEmpty;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Stack(
                children: [
                  TextField(
                    controller: controller,
                    minLines: 3,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText: 'Speak or type...',
                      filled: true,
                      fillColor: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.5),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.only(
                        left: 16,
                        top: 12,
                        right: 48,
                        bottom: 12,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Column(
                      spacing: 8,
                      children: [
                        MicButton(
                          isListening: isListening,
                          soundLevel: soundLevel,
                          onTap: onMicTap,
                        ),
                        ClipOval(
                          child: Container(
                            width: 36,
                            height: 36,
                            color: hasText && !isListening
                                ? AppTheme.primaryColor
                                : theme.colorScheme.surfaceContainerHighest,
                            child: InkWell(
                              onTap: hasText && !isListening ? onSend : null,
                              child: Transform.rotate(
                                origin: const Offset(-1, -2),
                                angle: -0.25 * 3.141,
                                child: Icon(Icons.send_rounded, size: 20, color: (hasText && !isListening) || isDark ? Colors.white : Colors.black),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
