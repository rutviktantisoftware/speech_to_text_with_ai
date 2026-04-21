// features/speech/presentation/controllers/speech_controller.dart
// Riverpod StateNotifier that orchestrates speech recognition

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text_demo/features/chat/domain/states/speech_state.dart';

import '../../../../data/repositories/chat_history_repository.dart';
import '../../../../domain/services/export_service.dart';
import '../../../../domain/services/permission_service.dart';
import '../../../../domain/services/speech_service.dart';
import '../../domain/controllers/chat_controller.dart';
import '../../domain/controllers/history_controller.dart';

// ── Providers ──────────────────────────────────────────────────

final permissionServiceProvider = Provider<PermissionService>(
  (_) => PermissionService(),
);

final exportServiceProvider = Provider<ExportService>((_) => ExportService());

final speechControllerProvider =
    StateNotifierProvider<SpeechController, SpeechState>(
      (ref) => SpeechController(
        ref: ref,
        speechService: SpeechService(),
        historyRepo: ref.watch(chatHistoryRepoProvider),
        permissionService: ref.watch(permissionServiceProvider),
        exportService: ref.watch(exportServiceProvider),
      ),
    );

final chatHistoryRepoProvider = Provider<ChatHistoryRepository>(
  (_) => ChatHistoryRepository(),
);

// ── Controller ─────────────────────────────────────────────────

class SpeechController extends StateNotifier<SpeechState> {
  final Ref _ref;
  final SpeechService _speechService;
  final ChatHistoryRepository _historyRepo;
  final PermissionService _permissionService;
  final ExportService _exportService;

  SpeechController({
    required Ref ref,
    required SpeechService speechService,
    required ChatHistoryRepository historyRepo,
    required PermissionService permissionService,
    required ExportService exportService,
  }) : _ref = ref,
       _speechService = speechService,
       _historyRepo = historyRepo,
       _permissionService = permissionService,
       _exportService = exportService,
       super(const SpeechState());

  // ── Public API ─────────────────────────────────────────────

  /// Toggles listening on/off
  Future<void> toggleListening() async {
    if (state.isListening) {
      await stopListening();
    } else {
      await startListening();
    }
  }

  /// Starts the recognition session after permission check
  Future<void> startListening() async {
    // 1. Check permission
    final permStatus = await _permissionService.requestMicrophonePermission();
    if (permStatus != MicPermissionStatus.granted) {
      final msg = permStatus == MicPermissionStatus.permanentlyDenied
          ? 'Microphone permission permanently denied. Enable it in Settings.'
          : 'Microphone permission is required for speech recognition.';
      state = state.copyWith(status: SpeechStatus.error, errorMessage: msg);
      return;
    }

    // 2. Initialize STT engine
    final initialized = await _speechService.initialize(
      onError: _handleError,
      onStatus: _handleStatus,
    );
    if (!initialized) {
      state = state.copyWith(
        status: SpeechStatus.unavailable,
        errorMessage: 'Speech recognition is not available on this device.',
      );
      return;
    }

    // 3. Clear interim text and start
    state = state.copyWith(
      status: SpeechStatus.listening,
      interimText: '',
      errorMessage: null,
    );

    await _speechService.startListening(
      localeId: 'en_US',
      onResult: _handleResult,
      onError: _handleError,
      onStatus: _handleStatus,
    );
  }

  /// Stops the active session and saves result
  Future<void> stopListening() async {
    await _speechService.stopListening();
    // Final text is consolidated in _handleResult with isFinal = true
    // State update happens via onStatus callback
  }

  /// Clears current text (does NOT delete saved history)
  void clearText() {
    state = state.copyWith(recognizedText: '', interimText: '');
  }

  /// Copies recognized text to clipboard
  Future<void> copyToClipboard() async {
    if (state.displayText.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: state.displayText));
  }

  /// Deletes a history entry by id
  Future<void> deleteHistoryEntry(String id) async {
    await _historyRepo.delete(id);

    final historyState = _ref.read(historyProvider);
    final indexToDelete = historyState.items.indexWhere((e) => e.id == id);

    _ref.read(historyProvider.notifier).remove(id);

    if (indexToDelete != -1) {
      final selectedIndex = _ref.read(selectedHistoryIndexProvider);
      if (indexToDelete == selectedIndex) {
        _ref.read(chatProvider.notifier).createNewSession();
      } else if (indexToDelete < selectedIndex) {
        _ref.read(selectedHistoryIndexProvider.notifier).state = selectedIndex - 1;
      }
    }
  }

  /// Clears entire history
  Future<void> clearHistory() async {
    await _historyRepo.clearAll();
    _ref.read(historyProvider.notifier).clear();
    _ref.read(chatProvider.notifier).createNewSession();
  }

  /// Exports and shares recognized text as a .txt file
  Future<void> shareAsFile() async {
    if (state.displayText.isEmpty) return;
    await _exportService.shareAsFile(state.displayText);
  }

  /// Shares recognized text as plain text
  Future<void> shareText() async {
    if (state.displayText.isEmpty) return;
    await _exportService.shareText(state.displayText);
  }

  /// Opens OS settings for permission grant
  Future<void> openAppSettings() => _permissionService.openSettings();

  // ── Private Handlers ─────────────────────────────────────────

  void _handleResult(SpeechRecognitionResult result) {
    if (result.finalResult) {
      // Commit the final text
      state = state.copyWith(
        recognizedText: result.recognizedWords,
        interimText: '',
        status: SpeechStatus.idle,
      );
    } else {
      // Streaming partial result
      state = state.copyWith(
        interimText: result.recognizedWords,
        soundLevel: _speechService.lastConfidence,
      );
    }
  }

  void _handleError(SpeechRecognitionError error) {
    final isNoMatch = error.errorMsg == 'error_no_match';
    state = state.copyWith(
      status: isNoMatch ? SpeechStatus.idle : SpeechStatus.error,
      errorMessage: isNoMatch ? null : _friendlyError(error.errorMsg),
      interimText: '',
    );
  }

  void _handleStatus(String status) {
    // 'listening' | 'notListening' | 'done'
    if (status == 'notListening' || status == 'done') {
      if (state.status == SpeechStatus.listening) {
        state = state.copyWith(status: SpeechStatus.idle, interimText: '');
      }
    }
  }

  String _friendlyError(String raw) {
    switch (raw) {
      case 'error_audio':
        return 'Audio error. Please try again.';
      case 'error_client':
        return 'Client error. Please restart the app.';
      case 'error_network':
        return 'Network error. Check your internet connection.';
      case 'error_network_timeout':
        return 'Network timeout. Try again.';
      case 'error_no_match':
        return 'No speech detected. Please speak clearly.';
      case 'error_recognizer_busy':
        return 'Recognizer is busy. Please wait.';
      case 'error_server':
        return 'Server error. Try again later.';
      case 'error_speech_timeout':
        return 'Speech timeout. Tap mic to retry.';
      case 'error_too_many_requests':
        return 'Too many requests. Please wait.';
      default:
        return 'An error occurred: $raw';
    }
  }

  @override
  void dispose() {
    _speechService.cancelListening();
    super.dispose();
  }
}
