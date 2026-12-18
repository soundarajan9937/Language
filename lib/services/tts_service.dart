import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../models/language_option.dart';

class TtsSpeakResult {
  final bool success;
  final String? message;

  const TtsSpeakResult({required this.success, this.message});
}

class TtsService extends ChangeNotifier {
  final FlutterTts _tts = FlutterTts();

  bool _initialized = false;
  bool _isSpeaking = false;
  String? _activeItemId;

  bool get isSpeaking => _isSpeaking;
  String? get activeItemId => _activeItemId;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    try {
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      await _tts.awaitSpeakCompletion(false);

      _tts.setStartHandler(() {
        _isSpeaking = true;
        notifyListeners();
      });
      _tts.setCompletionHandler(() {
        _isSpeaking = false;
        _activeItemId = null;
        notifyListeners();
      });
      _tts.setCancelHandler(() {
        _isSpeaking = false;
        _activeItemId = null;
        notifyListeners();
      });
      _tts.setErrorHandler((msg) {
        _isSpeaking = false;
        _activeItemId = null;
        notifyListeners();
      });
    } catch (_) {
      // Gracefully ignore platform initialization failures in unsupported hosts.
    }
    _initialized = true;
  }

  Future<TtsSpeakResult> speak({
    required String text,
    required String languageCode,
    double speechRate = 0.45,
    String? itemId,
  }) async {
    if (text.trim().isEmpty) {
      return const TtsSpeakResult(
        success: false,
        message: 'Nothing to pronounce for this entry.',
      );
    }

    await _ensureInitialized();

    final lang = SupportedLanguages.byCode(languageCode);
    try {
      await _tts.stop();
      await _tts.setSpeechRate(speechRate);

      final localeCandidates = <String>[
        lang.ttsLocale,
        lang.code,
      ];

      String? selectedLocale;
      for (final candidate in localeCandidates) {
        final dynamic available = await _tts.isLanguageAvailable(candidate);
        if (available == true || available == 1) {
          selectedLocale = candidate;
          break;
        }
      }

      if (selectedLocale == null) {
        _isSpeaking = false;
        _activeItemId = null;
        notifyListeners();
        return TtsSpeakResult(
          success: false,
          message:
              '${lang.name} pronunciation voice is not installed on this device\'s TTS engine.',
        );
      }

      await _tts.setLanguage(selectedLocale);
      _activeItemId = itemId;
      _isSpeaking = true;
      notifyListeners();

      final dynamic result = await _tts.speak(text);
      if (result == 0) {
        _isSpeaking = false;
        _activeItemId = null;
        notifyListeners();
        return TtsSpeakResult(
          success: false,
          message:
              'Could not play ${lang.name} speech on this device right now.',
        );
      }

      return const TtsSpeakResult(success: true);
    } catch (_) {
      _isSpeaking = false;
      _activeItemId = null;
      notifyListeners();
      return TtsSpeakResult(
        success: false,
        message:
            'Pronunciation is unavailable on this device for ${lang.name}.',
      );
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {
      // Ignore stop errors if platform channel is unavailable.
    }
    _isSpeaking = false;
    _activeItemId = null;
    notifyListeners();
  }

  @override
  void dispose() {
    try {
      _tts.stop().catchError((_) => 0);
    } catch (_) {
      // Ignore platform channel errors when disposing in headless environments.
    }
    super.dispose();
  }
}
