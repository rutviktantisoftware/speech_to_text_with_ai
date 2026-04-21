// features/speech/domain/speech_state.dart
// Immutable state object for the speech feature

import '../../../../domain/services/speech_service.dart';

class SpeechState {
  final SpeechStatus status;
  final String recognizedText; // Final / confirmed text
  final String interimText; // Partial (streaming) text
  final double soundLevel; // 0.0 – 1.0, mic amplitude
  final String? errorMessage;

  const SpeechState({
    this.status = SpeechStatus.idle,
    this.recognizedText = '',
    this.interimText = '',
    this.soundLevel = 0.0,
    this.errorMessage,
  });

  /// Combined text shown in the main text area
  String get displayText =>
      interimText.isNotEmpty ? interimText : recognizedText;

  bool get hasText => displayText.isNotEmpty;

  int get wordCount => displayText.trim().isEmpty
      ? 0
      : displayText.trim().split(RegExp(r'\s+')).length;

  int get charCount => displayText.length;

  bool get isListening => status == SpeechStatus.listening;
  bool get isError => status == SpeechStatus.error;

  SpeechState copyWith({
    SpeechStatus? status,
    String? recognizedText,
    String? interimText,
    double? soundLevel,
    String? errorMessage,
  }) {
    return SpeechState(
      status: status ?? this.status,
      recognizedText: recognizedText ?? this.recognizedText,
      interimText: interimText ?? this.interimText,
      soundLevel: soundLevel ?? this.soundLevel,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpeechState &&
          status == other.status &&
          recognizedText == other.recognizedText &&
          interimText == other.interimText &&
          soundLevel == other.soundLevel &&
          errorMessage == other.errorMessage;

  @override
  int get hashCode => Object.hash(
    status,
    recognizedText,
    interimText,
    soundLevel,
    errorMessage,
  );
}
