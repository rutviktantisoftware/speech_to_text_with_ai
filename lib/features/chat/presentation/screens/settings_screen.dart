// features/speech/presentation/screens/settings_screen.dart
// App settings: theme, language default, about

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/theme_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../controllers/speech_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final themeNotifier = ref.read(themeModeProvider.notifier);
    final controller = ref.read(speechControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // ── Appearance ─────────────────────────────────────
          _SectionHeader(title: 'Appearance'),
          Card(
            child: Column(
              children: [
                RadioGroup<ThemeMode>(
                  groupValue: themeMode,
                  onChanged: (value) {
                    if (value != null) {
                      themeNotifier.setTheme(value);
                    }
                  },
                  child: Column(
                    children: [
                      _SettingsTile(
                        icon: Icons.light_mode_rounded,
                        title: 'Light',
                        trailing: const Radio<ThemeMode>(
                          value: ThemeMode.light,
                          activeColor: AppTheme.primaryColor,
                        ),
                      ),

                      const Divider(height: 1, indent: 56),

                      _SettingsTile(
                        icon: Icons.dark_mode_rounded,
                        title: 'Dark',
                        trailing: const Radio<ThemeMode>(
                          value: ThemeMode.dark,
                          activeColor: AppTheme.primaryColor,
                        ),
                      ),

                      const Divider(height: 1, indent: 56),

                      _SettingsTile(
                        icon: Icons.brightness_auto_rounded,
                        title: 'System Default',
                        trailing: const Radio<ThemeMode>(
                          value: ThemeMode.system,
                          activeColor: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ── Permissions ─────────────────────────────────────
          _SectionHeader(title: 'Permissions'),
          Card(
            child: _SettingsTile(
              icon: Icons.mic_rounded,
              title: 'Microphone Access',
              subtitle: 'Open settings to manage permission',
              onTap: controller.openAppSettings,
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            ),
          ),

          const SizedBox(height: 24),

          // ── About ────────────────────────────────────────────
          _SectionHeader(title: 'About'),
          Card(
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.info_outline_rounded,
                  title: 'VoiceScribe',
                  subtitle: 'Version 1.0.0',
                ),
                const Divider(height: 1, indent: 56),
                _SettingsTile(
                  icon: Icons.code_rounded,
                  title: 'Built with Flutter',
                  subtitle: 'speech_to_text + Riverpod + Hive',
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// ── Reusable widgets ──────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 4),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          letterSpacing: 1.2,
          fontWeight: FontWeight.w700,
          color: AppTheme.primaryColor,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget leading;
    if (icon != null) {
      leading = Icon(icon, color: AppTheme.primaryColor);
    } else {
      leading = const SizedBox(width: 40);
    }

    return ListTile(
      leading: leading,
      title: Text(title, style: theme.textTheme.bodyMedium),
      subtitle: subtitle != null
          ? Text(subtitle!, style: theme.textTheme.bodySmall)
          : null,
      trailing: trailing,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}
