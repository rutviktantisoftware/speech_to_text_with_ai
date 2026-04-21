// features/speech/presentation/widgets/mic_button.dart
// Central microphone button with pulsing glow animation while listening

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';

class MicButton extends StatefulWidget {
  final bool isListening;
  final double soundLevel; // 0.0 – 1.0
  final VoidCallback onTap;

  const MicButton({
    super.key,
    required this.isListening,
    required this.soundLevel,
    required this.onTap,
  });

  @override
  State<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<MicButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glowController;
  late final Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _glowAnim = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.isListening
        ? AppTheme.errorColor
        : AppTheme.primaryColor;
    const double buttonSize = 36.0;

    return GestureDetector(
          onTap: widget.onTap,
          child: SizedBox(
            width: buttonSize,
            height: buttonSize,
            child: AnimatedBuilder(
              animation: _glowAnim,
              builder: (context, child) {
                // Dynamic glow radius driven by sound level + pulse animation
                final dynamicGlow = widget.isListening
                    ? 8.0 + (widget.soundLevel * 15) + (_glowAnim.value * 8)
                    : 0.0;

                return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    // Outer ripple rings (visible when listening)
                    if (widget.isListening) ...[
                      _RippleRing(
                        size: buttonSize + 24 + dynamicGlow * 1.5,
                        color: color.withValues(alpha: 0.08 * _glowAnim.value),
                      ),
                      _RippleRing(
                        size: buttonSize + 12 + dynamicGlow,
                        color: color.withValues(alpha: 0.12 * _glowAnim.value),
                      ),
                    ],

                    // Glow shadow behind button
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: buttonSize,
                      height: buttonSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: widget.isListening
                            ? [
                                BoxShadow(
                                  color: color.withValues(
                                    alpha: 0.5 * _glowAnim.value,
                                  ),
                                  blurRadius: dynamicGlow,
                                  spreadRadius: dynamicGlow / 4,
                                ),
                              ]
                            : [
                                BoxShadow(
                                  color: AppTheme.primaryColor.withValues(
                                    alpha: 0.25,
                                  ),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ],
                      ),
                    ),

                    // Main button
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: buttonSize,
                      height: buttonSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: widget.isListening
                              ? [AppTheme.errorColor, const Color(0xFFFF6B8A)]
                              : [AppTheme.primaryColor, AppTheme.primaryLight],
                        ),
                      ),
                      child: Icon(
                        widget.isListening
                            ? Icons.stop_rounded
                            : Icons.mic_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        )
        // Scale-in animation on widget appear
        .animate()
        .scale(
          begin: const Offset(0.8, 0.8),
          end: const Offset(1.0, 1.0),
          duration: 400.ms,
          curve: Curves.elasticOut,
        );
  }
}

class _RippleRing extends StatelessWidget {
  final double size;
  final Color color;

  const _RippleRing({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 1.5),
      ),
    );
  }
}
