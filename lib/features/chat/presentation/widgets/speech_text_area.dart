// features/speech/presentation/widgets/speech_text_area.dart
// Displays recognized + interim text with a blinking cursor while listening

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';

class SpeechTextArea extends StatelessWidget {
  final String text;
  final bool isListening;

  const SpeechTextArea({
    super.key,
    required this.text,
    required this.isListening,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? AppTheme.darkCard : AppTheme.lightCard;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      constraints: const BoxConstraints(minHeight: 180, maxHeight: 320),
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isListening
              ? AppTheme.primaryColor.withValues(alpha: (isDark ? 0.2 : 0.4))
              : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: isListening
            ? [
                BoxShadow(
                  color: AppTheme.primaryColor.withValues(alpha: 0.08),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ]
            : [],
      ),
      padding: const EdgeInsets.all(20),
      child: text.isEmpty
          ? _PlaceholderText(isListening: isListening)
          : _RecognizedText(text: text, isListening: isListening),
    );
  }
}

// ── Placeholder ───────────────────────────────────────────────

class _PlaceholderText extends StatelessWidget {
  final bool isListening;
  const _PlaceholderText({required this.isListening});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isListening
                ? Icons.graphic_eq_rounded
                : Icons.record_voice_over_rounded,
            size: 40,
            color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 12),
          Text(
            isListening
                ? 'Listening… speak now'
                : 'Tap the mic button to start',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.5),
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ── Recognized text ───────────────────────────────────────────

class _RecognizedText extends StatelessWidget {
  final String text;
  final bool isListening;

  const _RecognizedText({required this.text, required this.isListening});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontSize: 17,
              height: 1.6,
            ),
          ).animate(key: ValueKey(text.length ~/ 10)).fadeIn(duration: 150.ms),
          if (isListening) ...[const SizedBox(width: 2), _BlinkingCursor()],
        ],
      ),
    );
  }
}

class _BlinkingCursor extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 2, height: 20, color: AppTheme.primaryColor)
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .fadeIn(duration: 500.ms)
        .then()
        .fadeOut(duration: 500.ms);
  }
}
