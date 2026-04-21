// core/router/app_router.dart
// Centralized named-route navigation

import 'package:flutter/material.dart';
import 'package:speech_to_text_demo/features/chat/presentation/screens/chat_screen.dart';
import '../../features/chat/presentation/screens/settings_screen.dart';

class AppRouter {
  static const String home = '/';
  // static const String history = '/history';
  static const String settings = '/settings';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return _fadeRoute(const ChatScreen(), settings);
      case AppRouter.settings:
        return _fadeRoute(const SettingsScreen(), settings);
      default:
        return _fadeRoute(const ChatScreen(), settings);
    }
  }

  /// Custom fade page transition
  static PageRoute _fadeRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}
