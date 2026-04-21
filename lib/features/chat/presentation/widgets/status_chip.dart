// features/speech/presentation/widgets/status_chip.dart
// Animated pill that shows current recognition status

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../domain/services/speech_service.dart';

class StatusChip extends StatelessWidget {
  final SpeechStatus status;
  final String? errorMessage;

  const StatusChip({super.key, required this.status, this.errorMessage});

  @override
  Widget build(BuildContext context) {
    final config = _config(status);
    final theme = Theme.of(context);

    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: config.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: config.color.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Animated dot
                    _StatusDot(
                      color: config.color,
                      pulse: status == SpeechStatus.listening,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      config.label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: config.color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              )
              .animate(key: ValueKey(status))
              .fadeIn(duration: 300.ms)
              .scale(
                begin: const Offset(0.9, 0.9),
                end: const Offset(1, 1),
                duration: 300.ms,
              ),

          // Error message below chip
          if (status == SpeechStatus.error && errorMessage != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                errorMessage!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.errorColor,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }

  _ChipConfig _config(SpeechStatus status) {
    switch (status) {
      case SpeechStatus.listening:
        return _ChipConfig(AppTheme.errorColor, '● Listening');
      case SpeechStatus.processing:
        return _ChipConfig(AppTheme.warningColor, 'Processing…');
      case SpeechStatus.error:
        return _ChipConfig(AppTheme.errorColor, 'Error');
      case SpeechStatus.unavailable:
        return _ChipConfig(AppTheme.errorColor, 'Unavailable');
      default:
        return _ChipConfig(AppTheme.accentColor, 'Ready');
    }
  }
}

class _ChipConfig {
  final Color color;
  final String label;
  const _ChipConfig(this.color, this.label);
}

class _StatusDot extends StatelessWidget {
  final Color color;
  final bool pulse;

  const _StatusDot({required this.color, required this.pulse});

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );

    if (!pulse) return dot;

    return dot
        .animate(onPlay: (c) => c.repeat())
        .scaleXY(begin: 1, end: 1.5, duration: 600.ms, curve: Curves.easeInOut)
        .then()
        .scaleXY(begin: 1.5, end: 1, duration: 600.ms, curve: Curves.easeInOut);
  }
}
