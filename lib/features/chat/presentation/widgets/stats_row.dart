// features/speech/presentation/widgets/stats_row.dart
// Word count + character count display row

import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class StatsRow extends StatelessWidget {
  final int wordCount;
  final int charCount;

  const StatsRow({super.key, required this.wordCount, required this.charCount});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _StatItem(
          icon: Icons.text_fields_rounded,
          value: wordCount.toString(),
          label: 'words',
        ),
        Container(
          height: 16,
          width: 1,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          color: theme.dividerColor,
        ),
        _StatItem(
          icon: Icons.format_size_rounded,
          value: charCount.toString(),
          label: 'characters',
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: AppTheme.primaryColor.withValues(alpha: .7),
        ),
        const SizedBox(width: 5),
        Text(
          value,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(width: 3),
        Text(label, style: theme.textTheme.labelSmall),
      ],
    );
  }
}
