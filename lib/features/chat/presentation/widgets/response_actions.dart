// widgets/response_actions.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:share_plus/share_plus.dart';

class TtsManager {
  static final TtsManager _instance = TtsManager._internal();
  factory TtsManager() => _instance;
  TtsManager._internal();

  final FlutterTts _flutterTts = FlutterTts();
  String? _currentText;
  bool _isSpeaking = false;
  final List<VoidCallback> _listeners = [];

  bool get isSpeaking => _isSpeaking;
  String? get currentText => _currentText;

  Future<void> init() async {
    await _flutterTts.setLanguage('en-US');
    await _flutterTts.setSpeechRate(0.5);
    _flutterTts.setCompletionHandler(() {
      _isSpeaking = false;
      _currentText = null;
      _notifyListeners();
    });
    _flutterTts.setCancelHandler(() {
      _isSpeaking = false;
      _currentText = null;
      _notifyListeners();
    });
  }

  void addListener(VoidCallback listener) => _listeners.add(listener);
  void removeListener(VoidCallback listener) => _listeners.remove(listener);

  void _notifyListeners() {
    for (final listener in _listeners) {
      listener();
    }
  }

  Future<void> speak(String text) async {
    if (_isSpeaking) {
      await _flutterTts.stop();
    }

    _currentText = text;
    _isSpeaking = true;
    _notifyListeners();

    await _flutterTts.speak(text);
  }

  Future<void> stop() async {
    await _flutterTts.stop();
    _isSpeaking = false;
    _currentText = null;
    _notifyListeners();
  }

  bool isCurrentText(String text) => _currentText == text && _isSpeaking;
}

class ResponseActions extends StatefulWidget {
  final String text;

  const ResponseActions({super.key, required this.text});

  @override
  State<ResponseActions> createState() => _ResponseActionsState();
}

class _ResponseActionsState extends State<ResponseActions> {
  final TtsManager _tts = TtsManager();
  DateTime? _createdAt;
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _createdAt = DateTime.now();
    _tts.init();
    _tts.addListener(_onTtsState);
    _isSpeaking = _tts.isCurrentText(widget.text);
  }

  void _onTtsState() {
    if (mounted) {
      setState(() {
        _isSpeaking = _tts.isCurrentText(widget.text);
      });
    }
  }

  Future<void> _speak() async {
    if (_tts.isCurrentText(widget.text)) {
      await _tts.stop();
    } else {
      await _tts.speak(widget.text);
    }
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Copied to clipboard')));
    }
  }

  Future<void> _share() async {
    await SharePlus.instance.share(ShareParams(text: widget.text));
  }

  @override
  void dispose() {
    _tts.removeListener(_onTtsState);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ActionButton(
          icon: _isSpeaking ? Icons.stop_rounded : Icons.volume_up_rounded,
          tooltip: _isSpeaking ? 'Stop' : 'Speak',
          onTap: _speak,
        ),
        _ActionButton(icon: Icons.copy_rounded, tooltip: 'Copy', onTap: _copy),
        _ActionButton(
          icon: Icons.share_rounded,
          tooltip: 'Share',
          onTap: _share,
        ),
        const SizedBox(width: 8),
        Tooltip(
          triggerMode: TooltipTriggerMode.tap,
          message: 'Created: ${_createdAt?.toString() ?? "Unknown"}',
          child: Icon(
            Icons.more_horiz_rounded,
            size: 20,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon, size: 18),
      tooltip: tooltip,
      onPressed: onTap,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.all(4),
      constraints: const BoxConstraints(),
    );
  }
}
