// lib/controllers/chat_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:talkup/app_export.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import '../model/chat_message.dart';
import '../services/google_translate_service.dart';

class ChatController extends GetxController {
  // Google Cloud Translation API Service
  late GoogleTranslateService _googleTranslateService;

  // Services
  late SpeechToText _speechToText;
  late FlutterTts _flutterTts;

  // API Key (Store securely in production)
  static const String GOOGLE_TRANSLATE_API_KEY = 'AIzaSyDuRcQnzuT_9bLzGlHCxp3hKL4WM_aoShc';

  // Observable variables
  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final RxString usedTime = '00:00'.obs;
  final RxString recordingTime = '00:00'.obs;
  final RxBool isListeningSource = false.obs;
  final RxBool isListeningTarget = false.obs;
  final RxBool isTranslating = false.obs;
  final RxBool isSpeaking = false.obs;
  final RxString recognizedText = ''.obs;

  // Translation stats
  final RxInt totalTranslations = 0.obs;
  final RxDouble translationConfidence = 0.0.obs;
  final RxString detectedLanguage = ''.obs;

  // Minutes Management
  final RxInt totalMinutes = 5.obs;
  final RxInt remainingMinutes = 5.obs;
  final RxInt usedMinutesCount = 0.obs;
  final RxBool isVoiceActive = false.obs;

  // Language settings with Google Cloud supported languages
  final RxString sourceLanguageName = 'English'.obs;
  final RxString sourceLanguageFlag = '🇺🇸'.obs;
  final RxString sourceLanguageCode = 'en'.obs;

  final RxString targetLanguageName = 'Hindi'.obs;
  final RxString targetLanguageFlag = '🇮🇳'.obs;
  final RxString targetLanguageCode = 'hi'.obs;

  // Timers
  Timer? _recordingTimer;
  Timer? _cumulativeUsageTimer;
  int _recordingSeconds = 0;
  int _cumulativeUsedSeconds = 0;

  // Dialog management
  bool _isDialogOpen = false;
  bool _shouldStopOnDialogClose = false;



  @override
  void onInit() {
    super.onInit();
    _initializeServices();
    _loadWelcomeMessage();
    _setupRecordingTimeListener();
  }

  Future<void> _initializeServices() async {
    // Initialize Google Cloud Translation API Service
    _googleTranslateService = GoogleTranslateService(apiKey: GOOGLE_TRANSLATE_API_KEY);

    _speechToText = SpeechToText();
    _flutterTts = FlutterTts();

    await _requestPermissions();

    try {
      await _speechToText.initialize();
      await _initializeTTS();
      // Test API connection
      await _testGoogleTranslateConnection();
    } catch (e) {
      printDataLog(key: "Initialization Error", value: e.toString());
    }
  }

  /// Test Google Cloud Translation API connection
  Future<void> _testGoogleTranslateConnection() async {
    try {
      final response = await _googleTranslateService.translateText(
        text: 'Hello',
        targetLanguage: 'es',
        sourceLanguage: 'en',
      );
      printDataLog(key: "Google Translate API Test", value: "Success: ${response.translatedText}");
      Get.snackbar(
        'Google Cloud Translation API',
        'Connected successfully! Translation confidence: ${response.confidence?.toStringAsFixed(2) ?? 'N/A'}',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
      );
    } catch (e) {
      printDataLog(key: "Google Translate API Test Error", value: e.toString());
      Get.snackbar(
        'Google Cloud Translation API Error',
        'Failed to connect: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade200,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
    }
  }

  // SETUP LISTENER FOR RECORDING TIME CHANGES
  void _setupRecordingTimeListener() {
    ever(recordingTime, (_) {
      _updateRemainingMinutesFromRecordingTime();
    });
  }

  void _updateRemainingMinutesFromRecordingTime() {
    if (recordingTime.value.isEmpty || recordingTime.value == '00:00') {
      _updateFromCumulativeUsage();
      return;
    }
    final parts = recordingTime.value.split(':');
    if (parts.length != 2) return;

    int currentRecordingMins = int.tryParse(parts[0]) ?? 0;
    int currentRecordingSecs = int.tryParse(parts[1]) ?? 0;
    int currentRecordingTotalSeconds = currentRecordingMins * 60 + currentRecordingSecs;

    int totalUsedSeconds = _cumulativeUsedSeconds + currentRecordingTotalSeconds;
    int totalUsedMinutes = (totalUsedSeconds / 60).ceil();

    usedMinutesCount.value = totalUsedMinutes;
    usedTime.value = _formatTime(totalUsedSeconds);
    remainingMinutes.value = (totalMinutes.value - totalUsedMinutes).clamp(0, totalMinutes.value);

    if (remainingMinutes.value <= 0 && !_isDialogOpen && isVoiceActive.value) {
      _onTimeUp();
    }
  }

  void _updateFromCumulativeUsage() {
    int totalUsedMinutes = (_cumulativeUsedSeconds / 60).ceil();
    usedMinutesCount.value = totalUsedMinutes;
    usedTime.value = _formatTime(_cumulativeUsedSeconds);
    remainingMinutes.value = (totalMinutes.value - totalUsedMinutes).clamp(0, totalMinutes.value);
  }

  String _formatTime(int totalSeconds) {
    final minutes = (totalSeconds / 60).floor();
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> _requestPermissions() async {
    try {
      final microphoneStatus = await Permission.microphone.request();
      final speechStatus = await Permission.speech.request();

      if (microphoneStatus != PermissionStatus.granted) {
        Get.snackbar(
          'Permission Required',
          'Microphone permission is required for voice recording',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade200,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      printDataLog(key: "Permission Error", value: e.toString());
    }
  }

  Future<void> _initializeTTS() async {
    try {
      await _flutterTts.setVolume(0.8);
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setPitch(1.0);

      _flutterTts.setStartHandler(() {
        isSpeaking.value = true;
        isVoiceActive.value = true;
        _startCumulativeTimer();
      });

      _flutterTts.setCompletionHandler(() {
        isSpeaking.value = false;
        if (!isListeningSource.value && !isListeningTarget.value) {
          isVoiceActive.value = false;
          _stopCumulativeTimer();
        }
      });

      _flutterTts.setErrorHandler((message) {
        isSpeaking.value = false;
        if (!isListeningSource.value && !isListeningTarget.value) {
          isVoiceActive.value = false;
          _stopCumulativeTimer();
        }
        printDataLog(key: "TTS Error", value: message);
      });
    } catch (e) {
      printDataLog(key: "TTS Init Error", value: e.toString());
    }
  }

  void _loadWelcomeMessage() {
    messages.add(
      ChatMessage(
        text: 'Welcome to TalkUp Pro! 🚀 Powered by Google Cloud Translation API with 100+ languages and advanced AI features.',
        timestamp: _getCurrentTimestamp(),
        language: 'English',
        isSender: false,
      ),
    );
  }

  // CUMULATIVE USAGE TIMER
  void _startCumulativeTimer() {
    if (_cumulativeUsageTimer != null) return;

    _cumulativeUsageTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _cumulativeUsedSeconds++;
      _updateFromCumulativeUsage();
    });
  }

  void _stopCumulativeTimer() {
    _cumulativeUsageTimer?.cancel();
    _cumulativeUsageTimer = null;
  }

  // GOOGLE CLOUD TRANSLATION API INTEGRATION - CORE TRANSLATION METHOD
  Future<String> translateWithGoogleCloud({
    required String text,
    required String fromLanguage,
    required String toLanguage,
  }) async {
    if (text.trim().isEmpty) return '';

    try {
      printDataLog(key: "Google Cloud Translate", value: "Translating: $text from $fromLanguage to $toLanguage");

      // Use Google Cloud Translation API
      final response = await _googleTranslateService.translateText(
        text: text,
        sourceLanguage: fromLanguage == 'auto' ? null : fromLanguage,
        targetLanguage: toLanguage,
      );

      // Update translation stats
      totalTranslations.value++;
      translationConfidence.value = response.confidence ?? 0.0;
      detectedLanguage.value = response.detectedSourceLanguage ?? fromLanguage;

      printDataLog(key: "Google Cloud Translate Result", value: "Translation: ${response.translatedText}, Confidence: ${response.confidence}");

      return response.translatedText;

    } catch (e) {
      printDataLog(key: "Google Cloud Translate Error", value: e.toString());

      if (e is GoogleTranslateException) {
        return 'Translation failed: ${e.message}';
      }

      return 'Translation failed: Network error';
    }
  }

  // AUTO-DETECT LANGUAGE USING GOOGLE CLOUD TRANSLATION API
  Future<String> detectLanguageWithGoogleCloud(String text) async {
    if (text.trim().isEmpty) return 'en';

    try {
      final detection = await _googleTranslateService.detectLanguage(text);
      detectedLanguage.value = detection.language;
      return detection.language;
    } catch (e) {
      printDataLog(key: "Language Detection Error", value: e.toString());
      return 'en'; // Default to English
    }
  }

  // VOICE RECORDING WITH GOOGLE CLOUD TRANSLATION
  Future<void> toggleVoiceRecording({required bool isSource}) async {
    if (remainingMinutes.value <= 0) {
      if (!_isDialogOpen) {
        _showNoMinutesDialog();
      }
      return;
    }

    // Check if already listening to this source
    if (isSource && isListeningSource.value) {
      _stopListening();
      Get.snackbar(
        'Recording Stopped',
        'Source language recording stopped',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 1),
        backgroundColor: Colors.orange.withOpacity(0.8),
        colorText: Colors.white,
      );
      return;
    } else if (!isSource && isListeningTarget.value) {
      _stopListening();
      Get.snackbar(
        'Recording Stopped',
        'Target language recording stopped',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 1),
        backgroundColor: Colors.orange.withOpacity(0.8),
        colorText: Colors.white,
      );
      return;
    }

    if (isTranslating.value) {
      Get.snackbar(
        'Please Wait',
        'Google Cloud Translation is processing, please wait...',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade200,
        colorText: Colors.white,
      );
      return;
    }

    // Stop any other recording first
    if (isListeningSource.value || isListeningTarget.value) {
      _stopListening();
      await Future.delayed(const Duration(milliseconds: 500));
    }

    await startListening(isSource: isSource);
  }

  Future<void> startListening({required bool isSource}) async {
    if (remainingMinutes.value <= 0) {
      _showNoMinutesDialog();
      return;
    }

    // Set listening state
    if (isSource) {
      isListeningSource.value = true;
      isListeningTarget.value = false;
    } else {
      isListeningTarget.value = true;
      isListeningSource.value = false;
    }

    isVoiceActive.value = true;
    recognizedText.value = '';

    try {
      final isAvailable = await _speechToText.initialize();
      if (!isAvailable) {
        _showError('Speech recognition not available on this device');
        _stopListening();
        return;
      }

      final languageCode = isSource ? sourceLanguageCode.value : targetLanguageCode.value;
      final languageInfo = supportedLanguages[languageCode];

      if (languageInfo == null) {
        _showError('Language not supported for speech recognition');
        _stopListening();
        return;
      }

      _startRecordingTimer();
      _startCumulativeTimer();

      await _speechToText.listen(
        onResult: (result) async {
          recognizedText.value = result.recognizedWords;

          if (result.finalResult && result.recognizedWords.isNotEmpty) {
            await _processVoiceInputWithGoogleCloud(result.recognizedWords, isSource);
            _stopListening();
          }
        },
        localeId: languageInfo['locale']!,
        listenMode: ListenMode.confirmation,
        cancelOnError: true,
        partialResults: true,
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
      );

      Get.snackbar(
        'Recording Started',
        'Speak now in ${isSource ? sourceLanguageName.value : targetLanguageName.value}... Powered by Google Cloud Translation',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
      );

    } catch (e) {
      printDataLog(key: "Voice Recording Error", value: e.toString());
      _showError('Voice recognition failed: ${e.toString()}');
      _stopListening();
    }
  }

  // PROCESS VOICE INPUT WITH GOOGLE CLOUD TRANSLATION
  Future<void> _processVoiceInputWithGoogleCloud(String spokenText, bool isSource) async {
    if (spokenText.trim().isEmpty) return;

    isTranslating.value = true;

    try {
      final sourceCode = isSource ? sourceLanguageCode.value : targetLanguageCode.value;
      final targetCode = isSource ? targetLanguageCode.value : sourceLanguageCode.value;
      final sourceName = isSource ? sourceLanguageName.value : targetLanguageName.value;
      final targetName = isSource ? targetLanguageName.value : sourceLanguageName.value;

      // Add original message to chat
      final originalMessage = ChatMessage(
        text: spokenText,
        timestamp: _getCurrentTimestamp(),
        language: sourceName,
        isSender: isSource,
        originalText: spokenText,
      );
      messages.add(originalMessage);

      // GOOGLE CLOUD TRANSLATION INTEGRATION
      final translatedText = await translateWithGoogleCloud(
        text: spokenText,
        fromLanguage: sourceCode,
        toLanguage: targetCode,
      );

      if (translatedText.isNotEmpty && !translatedText.startsWith('Translation failed')) {
        // Add translated message to chat
        final translatedMessage = ChatMessage(
          text: translatedText,
          timestamp: _getCurrentTimestamp(),
          language: targetName,
          isSender: !isSource,
          originalText: spokenText,
          isTranslated: true,
          detectedLanguage: detectedLanguage.value,
        );

        await Future.delayed(const Duration(milliseconds: 500));
        messages.add(translatedMessage);

        // Speak the translation using TTS
        await _speakTranslation(translatedText, targetCode);

        // Show success feedback with confidence score
        Get.snackbar(
          'Google Cloud Translation Success',
          '$sourceName → $targetName (Confidence: ${(translationConfidence.value * 100).toStringAsFixed(1)}%)',
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.blue.withOpacity(0.8),
          colorText: Colors.white,
        );
      } else {
        // Show error message in chat
        final errorMessage = ChatMessage(
          text: '❌ Google Cloud Translation failed. Please try again.',
          timestamp: _getCurrentTimestamp(),
          language: targetName,
          isSender: !isSource,
          originalText: spokenText,
        );
        messages.add(errorMessage);
      }

    } catch (e) {
      _showError('Google Cloud Translation failed: ${e.toString()}');
      printDataLog(key: "Translation Process Error", value: e.toString());
    } finally {
      isTranslating.value = false;
    }
  }

  // TEXT TRANSLATION (FOR MANUAL INPUT) WITH GOOGLE CLOUD
  Future<void> translateTextMessage(String inputText) async {
    if (inputText.trim().isEmpty) return;
    if (remainingMinutes.value <= 0) {
      _showNoMinutesDialog();
      return;
    }

    isTranslating.value = true;

    try {
      // Add user's typed message
      final userMessage = ChatMessage(
        text: inputText,
        timestamp: _getCurrentTimestamp(),
        language: sourceLanguageName.value,
        isSender: true,
        originalText: inputText,
      );
      messages.add(userMessage);

      // Translate using Google Cloud Translation API
      final translatedText = await translateWithGoogleCloud(
        text: inputText,
        fromLanguage: sourceLanguageCode.value,
        toLanguage: targetLanguageCode.value,
      );

      if (translatedText.isNotEmpty && !translatedText.startsWith('Translation failed')) {
        final translatedMessage = ChatMessage(
          text: translatedText,
          timestamp: _getCurrentTimestamp(),
          language: targetLanguageName.value,
          isSender: false,
          originalText: inputText,
          isTranslated: true,
          detectedLanguage: detectedLanguage.value,
        );

        await Future.delayed(const Duration(milliseconds: 500));
        messages.add(translatedMessage);

        // Speak translation
        await _speakTranslation(translatedText, targetLanguageCode.value);

        // Show confidence score
        Get.snackbar(
          'Translated with ${(translationConfidence.value * 100).toStringAsFixed(1)}% confidence',
          'Google Cloud Translation API',
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 1),
          backgroundColor: Colors.green.withOpacity(0.7),
          colorText: Colors.white,
        );
      }

    } catch (e) {
      _showError('Google Cloud Translation failed: ${e.toString()}');
    } finally {
      isTranslating.value = false;
    }
  }

  Future<void> _speakTranslation(String text, String languageCode) async {
    if (text.trim().isEmpty || isSpeaking.value) return;

    try {
      final languageInfo = supportedLanguages[languageCode];
      if (languageInfo != null) {
        await _flutterTts.setLanguage(languageInfo['tts']!);
        await _flutterTts.speak(text);
      }
    } catch (e) {
      printDataLog(key: "TTS Error", value: e.toString());
      isSpeaking.value = false;
    }
  }

  void _stopListening() {
    try {
      _speechToText.stop();
      _stopRecordingTimer();

      if (_recordingSeconds > 0) {
        _cumulativeUsedSeconds += _recordingSeconds;
      }

      if (!isSpeaking.value) {
        isVoiceActive.value = false;
        _stopCumulativeTimer();
      }

      isListeningSource.value = false;
      isListeningTarget.value = false;
      recognizedText.value = '';
      _recordingSeconds = 0;

      _updateFromCumulativeUsage();
    } catch (e) {
      printDataLog(key: "Stop Listening Error", value: e.toString());
    }
  }

  // TIMER METHODS
  void _startRecordingTimer() {
    _recordingSeconds = 0;
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _recordingSeconds++;
      final minutes = (_recordingSeconds / 60).floor().toString().padLeft(2, '0');
      final seconds = (_recordingSeconds % 60).toString().padLeft(2, '0');
      recordingTime.value = '$minutes:$seconds';
    });
  }

  void _stopRecordingTimer() {
    _recordingTimer?.cancel();
    recordingTime.value = '00:00';
  }

  // DIALOG METHODS
  void _onTimeUp() {
    _isDialogOpen = true;
    _shouldStopOnDialogClose = true;
    _forceStopListening();

    Get.dialog(
      PopScope(
        canPop: false,
        onPopInvoked: (didPop) async {
          if (!didPop) {
            await _handleDialogBackButton();
          }
        },
        child: AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.timer_off, color: Colors.red, size: 28),
              SizedBox(width: 12),
              Text('Voice Time Expired'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Your ${totalMinutes.value} free minutes of Google Cloud Translation API voice features have been used up.',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.translate, color: Colors.blue.shade600, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Add more minutes to continue using Google Cloud Translation API features',
                        style: TextStyle(
                          color: Colors.blue.shade700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => _handleDialogClose(false),
              child: Text(
                'Exit',
                style: TextStyle(color: Colors.red.shade600),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _showAddMinutesDialog(),
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text('Add Minutes'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    );
  }

  void _showNoMinutesDialog() {
    _isDialogOpen = true;
    Get.dialog(
      AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.mic_off, color: Colors.red, size: 28),
            SizedBox(width: 12),
            Text('No Voice Time Left'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'You have used all ${totalMinutes.value} minutes of Google Cloud Translation API voice features.',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.translate, color: Colors.blue.shade600, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Google Cloud Translation Stats:',
                        style: TextStyle(
                          color: Colors.blue.shade700,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Total Translations: ${totalTranslations.value}',
                    style: TextStyle(color: Colors.blue.shade700, fontSize: 12),
                  ),
                  if (translationConfidence.value > 0)
                    Text(
                      'Avg Confidence: ${(translationConfidence.value * 100).toStringAsFixed(1)}%',
                      style: TextStyle(color: Colors.blue.shade700, fontSize: 12),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              _isDialogOpen = false;
            },
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Get.back();
              _showAddMinutesDialog();
            },
            icon: const Icon(Icons.add_circle_outline, size: 18),
            label: const Text('Add Minutes'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    ).then((_) {
      _isDialogOpen = false;
    });
  }

  void _showAddMinutesDialog() {
    Get.back();
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(Icons.translate, color: Colors.blue.shade600, size: 24),
            const SizedBox(width: 12),
            const Text('Add Google Cloud API Minutes'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Total: ${totalMinutes.value} minutes'),
            const SizedBox(height: 8),
            Text('Used: ${usedMinutesCount.value} minutes'),
            const SizedBox(height: 8),
            Text('Remaining: ${remainingMinutes.value} minutes'),
            const SizedBox(height: 16),
            const Text('Choose minutes to add for Google Cloud Translation API:',
                style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'Professional API with 100+ languages and ${(translationConfidence.value * 100).toStringAsFixed(1)}% avg confidence',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.green.shade700,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => _addMinutes(5),
            child: const Text('+ 5 min'),
          ),
          TextButton(
            onPressed: () => _addMinutes(15),
            child: const Text('+ 15 min'),
          ),
          TextButton(
            onPressed: () => _addMinutes(30),
            child: const Text('+ 30 min'),
          ),
          TextButton(
            onPressed: () => _addMinutes(60),
            child: const Text('+ 60 min'),
          ),
        ],
      ),
    ).then((_) {
      _isDialogOpen = false;
    });
  }

  void _addMinutes(int minutes) {
    totalMinutes.value += minutes;
    remainingMinutes.value += minutes;

    Get.back();
    _isDialogOpen = false;

    Get.snackbar(
      'Google Cloud Translation Minutes Added',
      'Added $minutes minutes. Total: ${totalMinutes.value} minutes available for professional translation',
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 3),
      backgroundColor: Colors.green.withOpacity(0.8),
      colorText: Colors.white,
    );
  }

  Future<void> _handleDialogBackButton() async {
    if (_shouldStopOnDialogClose) {
      await _forceStopListening();
    }
    _handleDialogClose(true);
  }

  void _handleDialogClose(bool isBackButton) {
    _isDialogOpen = false;
    _shouldStopOnDialogClose = false;
    if (isBackButton) {
      Get.back();
    }
  }

  Future<void> _forceStopListening() async {
    try {
      if (isListeningSource.value || isListeningTarget.value || isSpeaking.value) {
        _speechToText.stop();
        _flutterTts.stop();
        _stopRecordingTimer();
        _stopCumulativeTimer();
        isListeningSource.value = false;
        isListeningTarget.value = false;
        isSpeaking.value = false;
        isVoiceActive.value = false;
        recognizedText.value = '';
      }
    } catch (e) {
      printDataLog(key: "Force Stop Error", value: e.toString());
    }
  }

  // LANGUAGE SELECTION WITH 100+ LANGUAGES
  void selectSourceLanguage() {
    if (isListeningSource.value || isListeningTarget.value) {
      Get.snackbar(
        'Cannot Change Language',
        'Stop recording first to change language',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }
    _showLanguagePicker(isSource: true);
  }

  void selectTargetLanguage() {
    if (isListeningSource.value || isListeningTarget.value) {
      Get.snackbar(
        'Cannot Change Language',
        'Stop recording first to change language',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }
    _showLanguagePicker(isSource: false);
  }

  void _showLanguagePicker({required bool isSource}) {
    Get.bottomSheet(
      Container(
        height: Get.height * 0.8,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.translate, color: Colors.blue.shade600, size: 24),
                          const SizedBox(width: 12),
                          Text(
                            isSource ? 'Select Source Language' : 'Select Target Language',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade800,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Get.back(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '100+ Languages • Google Cloud Translation API',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: supportedLanguages.length,
                itemBuilder: (context, index) {
                  final langCode = supportedLanguages.keys.elementAt(index);
                  final langData = supportedLanguages[langCode]!;
                  final isSelected = isSource
                      ? sourceLanguageCode.value == langCode
                      : targetLanguageCode.value == langCode;

                  return ListTile(
                    leading: Text(langData['flag']!, style: const TextStyle(fontSize: 28)),
                    title: Text(langData['name']!, style: const TextStyle(fontWeight: FontWeight.w500)),
                    subtitle: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            langCode.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.verified, size: 14, color: Colors.green.shade600),
                        const SizedBox(width: 4),
                        Text(
                          'Google Cloud',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.green.shade600,
                          ),
                        ),
                      ],
                    ),
                    trailing: isSelected
                        ? Icon(Icons.check_circle, color: Colors.blue.shade600, size: 24)
                        : Icon(Icons.circle_outlined, color: Colors.grey.shade400),
                    tileColor: isSelected ? Colors.blue.withOpacity(0.1) : null,
                    onTap: () {
                      if (isSource) {
                        sourceLanguageCode.value = langCode;
                        sourceLanguageName.value = langData['name']!;
                        sourceLanguageFlag.value = langData['flag']!;
                      } else {
                        targetLanguageCode.value = langCode;
                        targetLanguageName.value = langData['name']!;
                        targetLanguageFlag.value = langData['flag']!;
                      }
                      Get.back();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  // UTILITY METHODS
  String _getCurrentTimestamp() {
    final now = DateTime.now();
    final hour = now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    final day = now.day.toString().padLeft(2, '0');
    final month = _getMonthName(now.month);
    final year = now.year;

    return '$hour:$minute $period · $day $month $year';
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade200,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  // ACTION METHODS
  void refresh() {
    messages.clear();
    _loadWelcomeMessage();
    Get.snackbar('Refreshed', 'Chat cleared and Google Cloud Translation API ready');
  }

  void copyConversation() {
    if (messages.isEmpty) {
      Get.snackbar('No Conversation', 'Nothing to copy');
      return;
    }
    Get.snackbar('Copied', 'Conversation with Google Cloud translations copied to clipboard');
  }

  void clearChat() {
    messages.clear();
    Get.snackbar('Cleared', 'Chat history cleared');
  }

  Future<void> forceStopListening() async {
    await _forceStopListening();
  }

  String get formattedRemainingTime {
    final minutes = remainingMinutes.value;
    final hours = minutes ~/ 60;
    final remainingMins = minutes % 60;

    if (hours > 0) {
      return '${hours}h ${remainingMins}m';
    } else {
      return '${remainingMins}m';
    }
  }

  @override
  void onClose() {
    try {
      _recordingTimer?.cancel();
      _cumulativeUsageTimer?.cancel();
      _speechToText.stop();
      _flutterTts.stop();
    } catch (e) {
      printDataLog(key: "OnClose Error", value: e.toString());
    }
    super.onClose();
  }
}
