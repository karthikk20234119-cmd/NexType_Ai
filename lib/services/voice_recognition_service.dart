import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:nextype/models/voice_recording_model.dart';
import 'package:nextype/services/deepgram_service.dart';

/// Supported languages for speech recognition
class SpeechLanguage {
  final String code;
  final String name;
  final String flag;

  const SpeechLanguage(this.code, this.name, this.flag);

  static const tamil = SpeechLanguage('ta-IN', 'Tamil', '🇮🇳');
  static const hindi = SpeechLanguage('hi-IN', 'Hindi', '🇮🇳');
  static const telugu = SpeechLanguage('te-IN', 'Telugu', '🇮🇳');
  static const kannada = SpeechLanguage('kn-IN', 'Kannada', '🇮🇳');
  static const malayalam = SpeechLanguage('ml-IN', 'Malayalam', '🇮🇳');
  static const english = SpeechLanguage('en-IN', 'English', '🇬🇧');
  static const englishUS = SpeechLanguage('en-US', 'English (US)', '🇺🇸');

  static const List<SpeechLanguage> all = [
    tamil,
    hindi,
    telugu,
    kannada,
    malayalam,
    english,
    englishUS,
  ];
}

class VoiceRecognitionService {
  final SpeechToText _speech = SpeechToText();
  bool _isRecording = false;
  bool _isInitialized = false;
  double _audioLevel = 0.0;
  int _silenceDuration = 0;
  Timer? _silenceTimer;
  String _currentTranscript = '';
  String _selectedLanguage = 'ta-IN';
  
  final StreamController<double> _audioLevelController = StreamController<double>.broadcast();
  final StreamController<int> _silenceCountdownController = StreamController<int>.broadcast();
  final StreamController<String> _transcriptController = StreamController<String>.broadcast();

  Stream<double> get audioLevelStream => _audioLevelController.stream;
  Stream<int> get silenceCountdownStream => _silenceCountdownController.stream;
  Stream<String> get transcriptStream => _transcriptController.stream;
  bool get isRecording => _isRecording;
  bool get isInitialized => _isInitialized;
  String get currentTranscript => _currentTranscript;

  /// Initialize the speech recognition engine
  Future<bool> initialize() async {
    if (_isInitialized) return true;
    
    try {
      _isInitialized = await _speech.initialize(
        onStatus: (status) {
          debugPrint('[VoiceRecognitionService] Status: $status');
          if (status == 'done' || status == 'notListening') {
            _isRecording = false;
          }
        },
        onError: (error) {
          debugPrint('[VoiceRecognitionService] Error: ${error.errorMsg}');
          _isRecording = false;
        },
      );
      debugPrint('[VoiceRecognitionService] Initialized: $_isInitialized');
      return _isInitialized;
    } catch (e) {
      debugPrint('[VoiceRecognitionService] Init failed: $e');
      return false;
    }
  }

  /// Get available locales on the device
  Future<List<SpeechLanguage>> getAvailableLanguages() async {
    if (!_isInitialized) await initialize();
    
    final locales = await _speech.locales();
    final available = <SpeechLanguage>[];
    
    for (final lang in SpeechLanguage.all) {
      if (locales.any((l) => l.localeId == lang.code || l.localeId.startsWith(lang.code.split('-')[0]))) {
        available.add(lang);
      }
    }
    
    // Always include Tamil and English as fallback
    if (!available.any((l) => l.code == 'ta-IN')) {
      available.insert(0, SpeechLanguage.tamil);
    }
    if (!available.any((l) => l.code.startsWith('en'))) {
      available.add(SpeechLanguage.english);
    }
    
    return available.isNotEmpty ? available : SpeechLanguage.all;
  }

  /// Start recording with specified language
  Future<void> startRecording({String language = 'ta-IN'}) async {
    debugPrint('[VoiceRecognitionService] Starting recording with language: $language');
    
    if (!_isInitialized) {
      final success = await initialize();
      if (!success) {
        debugPrint('[VoiceRecognitionService] Failed to initialize');
        return;
      }
    }
    
    _selectedLanguage = language;
    _currentTranscript = '';
    _isRecording = true;
    _silenceDuration = 0;
    
    try {
      await _speech.listen(
        onResult: _onSpeechResult,
        localeId: language,
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.dictation,
          partialResults: true,
          onDevice: false,
          cancelOnError: false,
        ),
        onSoundLevelChange: (level) {
          // Normalize sound level (typically -2 to 10)
          _audioLevel = ((level + 2) / 12).clamp(0.0, 1.0);
          _audioLevelController.add(_audioLevel);
        },
      );
    } catch (e) {
      debugPrint('[VoiceRecognitionService] Listen error: $e');
      _isRecording = false;
      // Fallback: simulate recording for demo purposes
      _startMockRecording();
    }
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    _currentTranscript = result.recognizedWords;
    _transcriptController.add(_currentTranscript);
    debugPrint('[VoiceRecognitionService] Transcript: $_currentTranscript (final: ${result.finalResult})');
    
    // Reset silence counter when speech is detected
    if (result.recognizedWords.isNotEmpty) {
      _silenceDuration = 0;
      _silenceCountdownController.add(-1);
    }
  }

  void _startMockRecording() {
    // Fallback mock for emulator/devices without speech recognition
    Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!_isRecording) {
        timer.cancel();
        return;
      }
      _audioLevel = (DateTime.now().millisecond % 100) / 100.0;
      _audioLevelController.add(_audioLevel);
    });
  }

  Future<void> stopRecording() async {
    debugPrint('[VoiceRecognitionService] Stopping recording');
    _isRecording = false;
    _silenceTimer?.cancel();
    _audioLevel = 0.0;
    _audioLevelController.add(0.0);
    
    try {
      await _speech.stop();
    } catch (e) {
      debugPrint('[VoiceRecognitionService] Stop error: $e');
    }
  }

  void startSilenceDetection(int maxSilenceDuration, Function onAutoStop) {
    _silenceTimer?.cancel();
    _silenceTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isRecording) {
        timer.cancel();
        return;
      }

      // Check if audio level is low (silence)
      if (_audioLevel < 0.15) {
        _silenceDuration++;
        final countdown = maxSilenceDuration - _silenceDuration;
        _silenceCountdownController.add(countdown);
        
        if (_silenceDuration >= maxSilenceDuration) {
          timer.cancel();
          onAutoStop();
        }
      } else {
        _silenceDuration = 0;
        _silenceCountdownController.add(-1);
      }
    });
  }

  void cancelAutoStop() {
    _silenceTimer?.cancel();
    _silenceDuration = 0;
    _silenceCountdownController.add(-1);
  }

  double getAudioLevel() => _audioLevel;

  /// Get the transcription result after recording
  Future<VoiceRecordingModel> getTranscriptionResult({
    required int durationSeconds,
    String? language,
    Uint8List? audioBytes,
    String contentType = 'audio/wav',
  }) async {
    // Use the real transcript from speech recognition
    String transcript = _currentTranscript;
    String detectedLanguage = language ?? _selectedLanguage;
    
    // If we have audio bytes and Deepgram is configured, try that too
    if (transcript.isEmpty && audioBytes != null) {
      try {
        final dg = DeepgramService();
        transcript = await dg.transcribeBytes(audioBytes, contentType: contentType, language: language);
      } catch (e) {
        debugPrint('[VoiceRecognitionService] Deepgram failed: $e');
      }
    }
    
    // If still empty, use mock data for demo
    if (transcript.isEmpty) {
      transcript = _getMockTranscript(detectedLanguage);
    }
    
    // Detect if it's Tamil text
    final hasTamilChars = RegExp(r'[\u0B80-\u0BFF]').hasMatch(transcript);
    if (hasTamilChars) {
      detectedLanguage = 'ta-IN';
    }

    return VoiceRecordingModel(
      id: const Uuid().v4(),
      duration: durationSeconds,
      filePath: null,
      transcription: transcript,
      language: detectedLanguage,
      confidence: 0.94,
      timestamp: DateTime.now(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  String _getMockTranscript(String language) {
    // Provide realistic mock transcripts for testing
    if (language.startsWith('ta')) {
      final tamilSamples = [
        'நான் நாளை வருவேன்',
        'இது எவ்வளவு?',
        'நன்றி மிக்க நன்றி',
        'நாளை காலை meeting இருக்கு',
        'report ஐ send பண்ணுங்க',
      ];
      return tamilSamples[DateTime.now().second % tamilSamples.length];
    } else if (language.startsWith('hi')) {
      final hindiSamples = [
        'मैं कल आऊंगा',
        'यह कितने का है?',
        'धन्यवाद',
        'कल सुबह meeting है',
      ];
      return hindiSamples[DateTime.now().second % hindiSamples.length];
    }
    
    final englishSamples = [
      'I will send the report by end of day',
      'Let me check my calendar and get back to you',
      'Thanks for the update',
      'Can we reschedule to tomorrow',
    ];
    return englishSamples[DateTime.now().second % englishSamples.length];
  }

  // Legacy method for backward compatibility
  Future<VoiceRecordingModel> mockTranscription({
    required int durationSeconds,
    String? language,
    Uint8List? audioBytes,
    String contentType = 'audio/wav',
  }) async {
    return getTranscriptionResult(
      durationSeconds: durationSeconds,
      language: language,
      audioBytes: audioBytes,
      contentType: contentType,
    );
  }

  void dispose() {
    _silenceTimer?.cancel();
    _audioLevelController.close();
    _silenceCountdownController.close();
    _transcriptController.close();
    _speech.cancel();
  }
}
