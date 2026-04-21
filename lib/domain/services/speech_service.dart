// domain/services/speech_service.dart
// Encapsulates all speech_to_text interactions

import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import '../../core/constants/app_constants.dart';

/// Status of the speech recognition engine
enum SpeechStatus {
  idle, // Ready but not listening
  listening, // Actively recording
  processing, // Brief post-recognition gap
  error, // Something went wrong
  unavailable, // Microphone / engine not available
}

class SpeechService {
  final SpeechToText _stt = SpeechToText();

  bool _isInitialized = false;
  List<LocaleName> _locales = [];

  /// Initializes the STT engine. Returns true on success.
  Future<bool> initialize({
    required void Function(SpeechRecognitionError) onError,
    required void Function(String) onStatus,
  }) async {
    if (_isInitialized) return true;

    _isInitialized = await _stt.initialize(
      onError: onError,
      onStatus: onStatus,
      debugLogging: false,
    );

    if (_isInitialized) {
      _locales = await _stt.locales();
    }

    return _isInitialized;
  }

  /// Returns true if the STT engine is ready
  bool get isAvailable => _isInitialized && _stt.isAvailable;

  /// Returns true if currently recording
  bool get isListening => _stt.isListening;

  /// All locales supported by the device
  List<LocaleName> get availableLocales => _locales;

  /// Checks whether a given locale code is supported on this device
  bool supportsLocale(String localeId) {
    return _locales.any((l) => l.localeId == localeId);
  }

  /// Starts listening; invokes [onResult] on each recognition update
  Future<void> startListening({
    required String localeId,
    required void Function(SpeechRecognitionResult) onResult,
    required void Function(SpeechRecognitionError) onError,
    required void Function(String) onStatus,
  }) async {
    if (!_isInitialized) {
      await initialize(onError: onError, onStatus: onStatus);
    }

    if (!_isInitialized) return;

    await _stt.listen(
      onResult: onResult,
      localeId: localeId,
      pauseFor: const Duration(seconds: AppConstants.pauseForSeconds),
      listenFor: const Duration(seconds: AppConstants.listenForSeconds),
      listenOptions: SpeechListenOptions(
        cancelOnError: true,
        partialResults: true,
      ),
    );
  }

  /// Stops the active listening session
  Future<void> stopListening() async {
    if (_stt.isListening) {
      await _stt.stop();
    }
  }

  /// Cancels and discards the current session
  Future<void> cancelListening() async {
    await _stt.cancel();
  }

  /// Returns the last confidence score (0.0 – 1.0)
  double get lastConfidence => _stt.lastSoundLevel;
}
