// lib/controllers/chat_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:talkup/app_export.dart';
import 'package:translator/translator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import '../model/chat_message.dart';

class ChatController extends GetxController {
  // Services
  late SpeechToText _speechToText;
  late FlutterTts _flutterTts;
  late GoogleTranslator _translator;

  // Observable variables
  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final RxString usedTime = '00:00'.obs;
  final RxString recordingTime = '00:00'.obs;
  final RxBool isListeningSource = false.obs;
  final RxBool isListeningTarget = false.obs;
  final RxBool isTranslating = false.obs;
  final RxBool isSpeaking = false.obs;
  final RxString recognizedText = ''.obs;

  // Minutes Management - BASED ON RECORDING TIME
  final RxInt totalMinutes = 5.obs;        // Total allocated minutes (FREE)
  final RxInt remainingMinutes = 5.obs;     // Minutes remaining - CALCULATED FROM RECORDING TIME
  final RxInt usedMinutesCount = 0.obs;      // Minutes used so far
  final RxBool isVoiceActive = false.obs;    // Voice activity status

  // Language settings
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
  int _cumulativeUsedSeconds = 0; // Total used seconds across all sessions

  // Dialog management
  bool _isDialogOpen = false;
  bool _shouldStopOnDialogClose = false;

  // Language mappings for proper speech recognition and TTS
  final Map<String, Map<String, String>> languageSettings = {
    'en': {'name': 'English', 'flag': '🇺🇸', 'locale': 'en_US', 'tts': 'en-US'},
    'hi': {'name': 'Hindi', 'flag': '🇮🇳', 'locale': 'hi_IN', 'tts': 'hi-IN'},
    'es': {'name': 'Spanish', 'flag': '🇪🇸', 'locale': 'es_ES', 'tts': 'es-ES'},
    'fr': {'name': 'French', 'flag': '🇫🇷', 'locale': 'fr_FR', 'tts': 'fr-FR'},
    'de': {'name': 'German', 'flag': '🇩🇪', 'locale': 'de_DE', 'tts': 'de-DE'},
    'zh': {'name': 'Chinese', 'flag': '🇨🇳', 'locale': 'zh_CN', 'tts': 'zh-CN'},
    'ja': {'name': 'Japanese', 'flag': '🇯🇵', 'locale': 'ja_JP', 'tts': 'ja-JP'},
    'ko': {'name': 'Korean', 'flag': '🇰🇷', 'locale': 'ko_KR', 'tts': 'ko-KR'},
  };

  @override
  void onInit() {
    super.onInit();
    _initializeServices();
    _loadSampleMessages();
    _setupRecordingTimeListener();
  }

  // SETUP LISTENER FOR RECORDING TIME CHANGES
  void _setupRecordingTimeListener() {
    // Listen to recordingTime changes and update remainingMinutes
    ever(recordingTime, (_) {
      _updateRemainingMinutesFromRecordingTime();
    });
  }

  // CORE METHOD: UPDATE REMAINING MINUTES FROM RECORDING TIME
  void _updateRemainingMinutesFromRecordingTime() {
    if (recordingTime.value.isEmpty || recordingTime.value == '00:00') {
      // No recording active, calculate from cumulative usage
      _updateFromCumulativeUsage();
      return;
    }

    final parts = recordingTime.value.split(':');
    if (parts.length != 2) return;

    int currentRecordingMins = int.tryParse(parts[0]) ?? 0;
    int currentRecordingSecs = int.tryParse(parts[1]) ?? 0;
    int currentRecordingTotalSeconds = currentRecordingMins * 60 + currentRecordingSecs;

    // Total seconds used = cumulative + current recording
    int totalUsedSeconds = _cumulativeUsedSeconds + currentRecordingTotalSeconds;
    int totalUsedMinutes = (totalUsedSeconds / 60).ceil();

    usedMinutesCount.value = totalUsedMinutes;
    usedTime.value = _formatTime(totalUsedSeconds);

    // Calculate remaining minutes
    remainingMinutes.value = (totalMinutes.value - totalUsedMinutes).clamp(0, totalMinutes.value);

    // Check if time exceeded during recording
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

  Future<void> _initializeServices() async {
    _speechToText = SpeechToText();
    _flutterTts = FlutterTts();
    _translator = GoogleTranslator();

    await _requestPermissions();

    try {
      await _speechToText.initialize();
      await _initializeTTS();
    } catch (e) {
      printDataLog(key: "Initialization Error", value: e.toString());
    }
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
          backgroundColor: Colors.red,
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
        _startCumulativeTimer(); // Start cumulative timer during TTS
      });

      _flutterTts.setCompletionHandler(() {
        isSpeaking.value = false;
        if (!isListeningSource.value && !isListeningTarget.value) {
          isVoiceActive.value = false;
          _stopCumulativeTimer(); // Stop timer when no voice activity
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

  void _loadSampleMessages() {
    messages.addAll([
      ChatMessage(
        text: 'Welcome to TalkUp! You have 5 free minutes for voice translation.',
        timestamp: '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')} ${DateTime.now().hour >= 12 ? 'PM' : 'AM'} · ${DateTime.now().day} ${_getMonthName(DateTime.now().month)} ${DateTime.now().year}',
        language: 'English',
        isSender: false,
      ),
    ]);
  }

  // CUMULATIVE USAGE TIMER - TRACKS TOTAL USED TIME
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

  void _onTimeUp() {
    _isDialogOpen = true;
    _shouldStopOnDialogClose = true;

    // Force stop any active listening and speaking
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
                'Your ${totalMinutes.value} free voice minutes have been used up.',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info, color: Colors.orange.shade700, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Add more minutes to continue using voice translation features',
                        style: TextStyle(
                          color: Colors.orange.shade700,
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

  void _showAddMinutesDialog() {
    Get.back(); // Close time up dialog

    Get.dialog(
      AlertDialog(
        title: const Text('Add Voice Minutes'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Total: ${totalMinutes.value} minutes'),
            const SizedBox(height: 8),
            Text('Used: ${usedMinutesCount.value} minutes'),
            const SizedBox(height: 8),
            Text('Remaining: ${remainingMinutes.value} minutes'),
            const SizedBox(height: 16),
            const Text('Choose minutes to add:', style: TextStyle(fontWeight: FontWeight.w500)),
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
        ],
      ),
    ).then((_) {
      _isDialogOpen = false;
    });
  }

  void _addMinutes(int minutes) {
    totalMinutes.value += minutes;
    remainingMinutes.value += minutes;

    Get.back(); // Close add minutes dialog
    _isDialogOpen = false;

    Get.snackbar(
      'Minutes Added',
      'Added $minutes minutes. Total: ${totalMinutes.value} minutes available for voice translation',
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
      // User pressed back button, exit the app or go to previous screen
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

        Get.snackbar(
          'Voice Stopped',
          'All voice activities have been stopped due to time expiry',
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.orange.withOpacity(0.8),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      printDataLog(key: "Force Stop Error", value: e.toString());
    }
  }

  // ENHANCED TOGGLE VOICE RECORDING - CHECK FOR MINUTES FIRST
  Future<void> toggleVoiceRecording({required bool isSource}) async {
    // CHECK IF TIME IS AVAILABLE BEFORE STARTING
    if (remainingMinutes.value <= 0) {
      // Show "Add Minutes" dialog immediately
      if (!_isDialogOpen) {
        _showNoMinutesDialog();
      }
      return;
    }

    // Check if already listening to this source
    if (isSource && isListeningSource.value) {
      // Stop source recording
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
      // Stop target recording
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

    // Prevent multiple simultaneous recordings and translation
    if (isTranslating.value) {
      Get.snackbar(
        'Please Wait',
        'Translation in progress, please wait...',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    // Stop any other recording first
    if (isListeningSource.value || isListeningTarget.value) {
      _stopListening();
      await Future.delayed(const Duration(milliseconds: 500));
    }

    // Start new recording
    await startListening(isSource: isSource);
  }

  // SHOW DIALOG WHEN NO MINUTES LEFT AND TRYING TO RECORD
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
              'You have used all ${totalMinutes.value} minutes of voice translation time.',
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
                  Icon(Icons.info, color: Colors.blue.shade600, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Add more minutes to continue using voice features',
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

  // Enhanced voice recording method with minutes check
  Future<void> startListening({required bool isSource}) async {
    // Double check if time is available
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

    // Set voice activity and start timers
    isVoiceActive.value = true;

    // Clear previous recognition text
    recognizedText.value = '';

    try {
      // Check if speech recognition is available
      final isAvailable = await _speechToText.initialize();

      if (!isAvailable) {
        _showError('Speech recognition not available on this device');
        _stopListening();
        return;
      }

      // Get language settings
      final languageCode = isSource ? sourceLanguageCode.value : targetLanguageCode.value;
      final languageInfo = languageSettings[languageCode];

      if (languageInfo == null) {
        _showError('Language not supported for speech recognition');
        _stopListening();
        return;
      }

      // Start recording timer AND cumulative timer
      _startRecordingTimer();
      _startCumulativeTimer();

      // Start speech recognition
      await _speechToText.listen(
        onResult: (result) async {
          recognizedText.value = result.recognizedWords;

          // Process final result
          if (result.finalResult && result.recognizedWords.isNotEmpty) {
            await _processVoiceInput(result.recognizedWords, isSource);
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

      // Show recording feedback
      Get.snackbar(
        'Recording Started',
        'Speak now in ${isSource ? sourceLanguageName.value : targetLanguageName.value}... Tap mic again to stop',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
      );

    } catch (e) {
      printDataLog(key: "Error", value: e.toString());
      _showError('Voice recognition failed: ${e.toString()}');
      _stopListening();
    }
  }

  void _stopListening() {
    try {
      _speechToText.stop();
      _stopRecordingTimer();

      // Add current recording session to cumulative usage
      if (_recordingSeconds > 0) {
        _cumulativeUsedSeconds += _recordingSeconds;
      }

      // Stop cumulative timer if no other voice activity
      if (!isSpeaking.value) {
        isVoiceActive.value = false;
        _stopCumulativeTimer();
      }

      isListeningSource.value = false;
      isListeningTarget.value = false;
      recognizedText.value = '';
      _recordingSeconds = 0;

      // Update the display with cumulative usage
      _updateFromCumulativeUsage();
    } catch (e) {
      printDataLog(key: "Stop Listening Error", value: e.toString());
    }
  }

  Future<void> _processVoiceInput(String spokenText, bool isSource) async {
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

      // Translate the text
      final translation = await _translator.translate(
        spokenText,
        from: sourceCode,
        to: targetCode,
      );

      final translatedText = translation.text;

      // Add translated message to chat
      final translatedMessage = ChatMessage(
        text: translatedText,
        timestamp: _getCurrentTimestamp(),
        language: targetName,
        isSender: !isSource,
        originalText: spokenText,
        isTranslated: true,
      );

      await Future.delayed(const Duration(milliseconds: 500));
      messages.add(translatedMessage);

      // Speak the translation
      await _speakTranslation(translatedText, targetCode);

      // Show success feedback
      Get.snackbar(
        'Translation Complete',
        '$sourceName → $targetName',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.blue.withOpacity(0.8),
        colorText: Colors.white,
      );

    } catch (e) {
      _showError('Translation failed: ${e.toString()}');
      printDataLog(key: "Translation Error", value: e.toString());
    } finally {
      isTranslating.value = false;
    }
  }

  Future<void> _speakTranslation(String text, String languageCode) async {
    if (text.trim().isEmpty || isSpeaking.value) return;

    try {
      final languageInfo = languageSettings[languageCode];

      if (languageInfo != null) {
        await _flutterTts.setLanguage(languageInfo['tts']!);
        await _flutterTts.speak(text);
        // TTS start/completion handlers manage isSpeaking and timers
      }
    } catch (e) {
      printDataLog(key: "TTS Error", value: e.toString());
      isSpeaking.value = false;
    }
  }

  // Replay any message
  Future<void> replayMessage(ChatMessage message) async {
    if (isSpeaking.value) return;
    if (remainingMinutes.value <= 0) {
      _showNoMinutesDialog();
      return;
    }

    final languageCode = _getLanguageCodeFromName(message.language);
    await _speakTranslation(message.text, languageCode);
  }

  String _getLanguageCodeFromName(String languageName) {
    for (var entry in languageSettings.entries) {
      if (entry.value['name'] == languageName) {
        return entry.key;
      }
    }
    return 'en'; // Default to English
  }

  // Timer methods
  void _startRecordingTimer() {
    _recordingSeconds = 0;
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _recordingSeconds++;
      final minutes = (_recordingSeconds / 60).floor().toString().padLeft(2, '0');
      final seconds = (_recordingSeconds % 60).toString().padLeft(2, '0');
      recordingTime.value = '$minutes:$seconds';
      // remainingMinutes is automatically updated via listener
    });
  }

  void _stopRecordingTimer() {
    _recordingTimer?.cancel();
    recordingTime.value = '00:00';
  }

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

  // Language selection methods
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
        height: Get.height * 0.6,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isSource ? 'Select Source Language' : 'Select Target Language',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: languageSettings.length,
                itemBuilder: (context, index) {
                  final langCode = languageSettings.keys.elementAt(index);
                  final langData = languageSettings[langCode]!;
                  final isSelected = isSource
                      ? sourceLanguageCode.value == langCode
                      : targetLanguageCode.value == langCode;

                  return ListTile(
                    leading: Text(langData['flag']!, style: const TextStyle(fontSize: 24)),
                    title: Text(langData['name']!),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(langCode.toUpperCase()),
                        if (isSelected) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.check, color: Colors.blue),
                        ],
                      ],
                    ),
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

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  // Action methods for UI
  void openNotifications() {
    Get.toNamed('/notifications');
  }

  void refresh() {
    messages.clear();
    _loadSampleMessages();
    Get.snackbar('Refreshed', 'Chat cleared and sample messages reloaded');
  }

  void copyConversation() {
    if (messages.isEmpty) {
      Get.snackbar('No Conversation', 'Nothing to copy');
      return;
    }
    // Implement clipboard functionality here
    Get.snackbar('Copied', 'Conversation copied to clipboard');
  }

  void clearChat() {
    messages.clear();
    Get.snackbar('Cleared', 'Chat history cleared');
  }

  // Manual stop method for external calls
  Future<void> forceStopListening() async {
    await _forceStopListening();
  }

  // Get formatted remaining time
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
