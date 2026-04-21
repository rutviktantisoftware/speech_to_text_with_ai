// features/speech/presentation/widgets/action_buttons_row.dart
// Row of icon-action buttons: Copy, Clear, Share, Export, Save

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';

class ActionButtonsRow extends StatelessWidget {
  final bool hasText;
  final bool isSaved;
  final VoidCallback onCopy;
  final VoidCallback onClear;
  final VoidCallback onShare;
  final VoidCallback onExport;
  final VoidCallback onSave;

  const ActionButtonsRow({
    super.key,
    required this.hasText,
    required this.isSaved,
    required this.onCopy,
    required this.onClear,
    required this.onShare,
    required this.onExport,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ActionButton(
              icon: Icons.copy_rounded,
              tooltip: 'Copy to clipboard',
              onTap: hasText ? onCopy : null,
              color: AppTheme.primaryColor,
            ),
            const SizedBox(width: 12),
            _ActionButton(
              icon: Icons.delete_outline_rounded,
              tooltip: 'Clear text',
              onTap: hasText ? onClear : null,
              color: AppTheme.errorColor,
            ),
            const SizedBox(width: 12),
            _ActionButton(
              icon: Icons.share_rounded,
              tooltip: 'Share text',
              onTap: hasText ? onShare : null,
              color: AppTheme.accentColor,
            ),
            const SizedBox(width: 12),
            _ActionButton(
              icon: Icons.file_download_outlined,
              tooltip: 'Export as .txt',
              onTap: hasText ? onExport : null,
              color: AppTheme.warningColor,
            ),
            const SizedBox(width: 12),
            _ActionButton(
              icon: isSaved
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              tooltip: isSaved ? 'Saved!' : 'Save to history',
              onTap: hasText && !isSaved ? onSave : null,
              color: isSaved ? AppTheme.accentColor : AppTheme.primaryColor,
            ),
          ],
        )
        .animate()
        .fadeIn(duration: 400.ms, delay: 200.ms)
        .slideY(begin: 0.2, end: 0, duration: 400.ms, delay: 200.ms);
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final Color color;

  const _ActionButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = onTap != null;

    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isEnabled
                ? color.withValues(alpha: .12)
                : color.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isEnabled
                  ? color.withValues(alpha: 0.3)
                  : color.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            size: 22,
            color: isEnabled ? color : color.withValues(alpha: 0.3),
          ),
        ),
      ),
    );
  }
}
