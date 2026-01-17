import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:talkup/app_export.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import '../../../widgets/custom_image_view.dart';
import '../../auth_screen/services/firebase_auth_service.dart';
import '../../dashboard_screen/controllers/drawer_controller.dart';
import '../model/chat_message.dart';
import '../services/google_translate_service.dart';
import '../../../api_service/api_controller.dart';
class ChatController extends GetxController with WidgetsBindingObserver {
  // Google Cloud Translation API Service
  late GoogleTranslateService _googleTranslateService;
  final FirebaseAuthService authService = Get.find<FirebaseAuthService>();
  final DrawerCustomController _drawerCustomController = Get.find<DrawerCustomController>();
  final ApiController _apiController = Get.find<ApiController>();
  final prefs = Get.find<PrefUtils>();
  // Services
  late SpeechToText _speechToText;
  late FlutterTts _flutterTts;
  // API Key (Store securely in production)
  static const String GOOGLE_TRANSLATE_API_KEY = 'AIzaSyDuRcQnzuT_9bLzGlHCxp3hKL4WM_aoShc';

  // Constants for local storage keys
  static const String PREF_USED_TIME = 'chat_used_time';
  static const String PREF_CUMULATIVE_SECONDS = 'chat_cumulative_seconds';
  static const String PREF_TOTAL_MINUTES = 'chat_total_minutes';
  static const String PREF_REMAINING_MINUTES = 'chat_remaining_minutes';

  // Observable variables
  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final RxString usedTime = '00:00'.obs;
  final RxString recordingTime = '00:00'.obs;
  final RxString remainingTimeFromApi = '00:00:00'.obs; // Store the original time string from API
  final RxBool isListeningSource = false.obs;
  final RxBool isListeningTarget = false.obs;
  final RxBool isTranslating = false.obs;
  final RxBool isSpeaking = false.obs;
  final RxBool isDeductingTime = false.obs;
  final RxString recognizedText = ''.obs;

  // Translation stats
  final RxInt totalTranslations = 0.obs;
  final RxDouble translationConfidence = 0.0.obs;
  final RxString detectedLanguage = ''.obs;

  // Minutes Management
  final RxInt totalMinutes = 0.obs;
  final RxInt remainingMinutes = 0.obs;
  final RxInt usedMinutesCount = 0.obs;
  final RxInt usedMinuteUpdate = 0.obs;
  final RxBool isVoiceActive = false.obs;  // Language settings with Google Cloud supported languages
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
  final bool _shouldStopOnDialogClose = false;

  @override
  void onInit() {
    super.onInit();
    _initializeServices();
    //_loadWelcomeMessage();
    _setupRecordingTimeListener();
    WidgetsBinding.instance.addObserver(this);
    print("onInit i am changes....");
    _loadTimerData().then((hasLocalData) {
      print("onInit - hasLocalData: $hasLocalData");
    }); // Load timer data from local storage first
    loadUserdata(); // Then load user data from Firebase
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _recordingSeconds = 0;
      _cumulativeUsedSeconds = 0;
      isVoiceActive.value = false;
      // Don't reset totalMinutes, remainingMinutes, and usedMinutesCount to zero
      // They should be preserved from local storage or loaded from Firebase
      loadUserdata();
      _loadTimerData().then((hasLocalData) {
        print("didChangeAppLifecycleState - hasLocalData: $hasLocalData");
      }); // Also reload timer data to ensure consistency
      print("didChangeAppLifecycleState i am changes....");
    }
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
      printDataLog(key: "Translate API Test", value: "Success: ${response.translatedText}");
    } catch (e) {
      printDataLog(key: "Translate API Test Error", value: e.toString());
      Get.snackbar(
        'Translation API Error',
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
    // Save timer data whenever it's updated
    _saveTimerData();

    if (recordingTime.value.isEmpty || recordingTime.value == '00:00') {
      return;
    }

    final parts = recordingTime.value.split(':');
    if (parts.length != 2) return;
    int currentRecordingMins = int.tryParse(parts[0]) ?? 0;
    int currentRecordingSecs = int.tryParse(parts[1]) ?? 0;
    int currentRecordingTotalSeconds = currentRecordingMins * 60 + currentRecordingSecs;
    
    // Calculate used time but don't update remaining minutes locally
    usedTime.value = formatTime(currentRecordingTotalSeconds);
    usedMinutesCount.value = currentRecordingTotalSeconds;
  }

// Call this method whenever a recording session is finished to deduct time via API
  Future<void> accumulateUsedSeconds(int seconds) async {
    // Set the time deduction flag to show loader
    isDeductingTime.value = true;
    printDataLog(key: "Time Deduction", value: "Starting time deduction process");
    
    try {
      // Convert seconds to HH:MM:SS format
      final hours = (seconds / 3600).floor();
      final minutes = ((seconds % 3600) / 60).floor();
      final secs = seconds % 60;
      
      final timeString = '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
      
      // Call the deduct user time API
      var userID = await prefs.getString(uuid);
      if (userID != null) {
        final response = await _apiController.deductUserTime(userId: int.parse(userID), time: timeString);
        
        if (response != null && response['status'] == true) {
          // Reload user data to get updated remaining time
          loadUserdata();
          
          printDataLog(key: "Time Deduction", value: "Successfully deducted $timeString from user ID $userID");
        } else {
          printDataLog(key: "Time Deduction Error", value: "Failed to deduct time: ${response != null ? response['message'] : 'Unknown error'}");
          // Even if deduction failed, reload user data to get current time
          loadUserdata();
        }
      }
    } catch (e) {
      printDataLog(key: "Time Deduction API Error", value: "Error calling deductUserTime API: $e");
    } finally {
      // Always hide the loader when done
      isDeductingTime.value = false;
      printDataLog(key: "Time Deduction", value: "Finished time deduction process, hiding loader");
    }
  }




  /// Add free minutes method
  void _addFreeMinutes() async {
    try {
      // Close the dialog first
      Get.back();
      _isDialogOpen = false;
      
      var userID = await prefs.getString(uuid);
      if (userID != null) {
        final response = await _apiController.addFreeMinutes(userId: int.parse(userID), freeTime: "00:05:00");
        
        if (response != null && response['status'] == true) {
          // Update local values
          totalMinutes.value += 5;
          remainingMinutes.value += 5;
          
          Get.snackbar(
            'Success',
            '5 free minutes added successfully!',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          
          // Refresh the timer data
          _saveTimerData();
          
          // Reload total time from API to get updated values
          loadUserdata();
        } else {
          Get.snackbar(
            'Error',
            'Failed to add free minutes. Please try again.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      print("Error adding free minutes: $e");
      Get.snackbar(
        'Error',
        'Failed to add free minutes. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  String formatTime(int totalSeconds) {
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
        text: 'Welcome to TalkUp Pro! 🚀 Powered by Talkup Translation API with 100+ languages and advanced AI features.',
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
      // Save timer data periodically
      _saveTimerData();
     // _updateFromCumulativeUsage();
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
    // Check if remaining time is zero (00:00:00) and show dialog
    if (remainingTimeFromApi.value == '00:00:00') {
      _showNoMinutesDialog();
      return;
    }
    
    // Check if already listening to this source
    if (isSource && isListeningSource.value) {
      await _stopListening();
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
      await _stopListening();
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
      await _stopListening();
      await Future.delayed(const Duration(milliseconds: 500));
    }

    await startListening(isSource: isSource);
  }

  Future<void> startListening({required bool isSource}) async {
    // Removed the dialog popup when remaining minutes are zero
    // Proceed directly to start listening regardless of remaining minutes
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
        await _stopListening();
        return;
      }

      final languageCode = isSource ? sourceLanguageCode.value : targetLanguageCode.value;
      final languageInfo = supportedLanguages[languageCode];

      if (languageInfo == null) {
        _showError('Language not supported for speech recognition');
        await _stopListening();
        return;
      }

      _startRecordingTimer();
      _startCumulativeTimer();

      await _speechToText.listen(
        onResult: (result) async {
          recognizedText.value = result.recognizedWords;

          if (result.finalResult && result.recognizedWords.isNotEmpty) {
            await _processVoiceInputWithGoogleCloud(result.recognizedWords, isSource);
            await _stopListening();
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
        'Speak now in ${isSource ? sourceLanguageName.value : targetLanguageName.value}...',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
      );

    } catch (e) {
      printDataLog(key: "Voice Recording Error", value: e.toString());
      _showError('Voice recognition failed: ${e.toString()}');
      await _stopListening();
    }
  }

  // PROCESS VOICE INPUT WITH GOOGLE CLOUD TRANSLATION
  Future<void> _processVoiceInputWithGoogleCloud(String spokenText, bool isSource) async {
    if (spokenText.trim().isEmpty) return;

    isTranslating.value = true;
    printDataLog(key: "Translation Process", value: "Starting translation process");
    
    try {
      final sourceCode = isSource ? sourceLanguageCode.value : targetLanguageCode.value;
      final targetCode = isSource ? targetLanguageCode.value : sourceLanguageCode.value;
      final sourceName = isSource ? sourceLanguageName.value : targetLanguageName.value;
      final targetName = isSource ? targetLanguageName.value : sourceLanguageName.value;

      // Add original message to chat with recording duration
      final originalMessage = ChatMessage(
        text: spokenText,
        timestamp: _getCurrentTimestamp(),
        language: sourceName,
        isSender: isSource,
        originalText: spokenText,
        recordingDuration: _recordingSeconds,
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
        await speakTranslation(translatedText, targetCode);

        // Show success feedback with confidence score
        /*Get.snackbar(
          'Google Cloud Translation Success',
          '$sourceName → $targetName (Confidence: ${(translationConfidence.value * 100).toStringAsFixed(1)}%)',
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.blue.withOpacity(0.8),
          colorText: Colors.white,
        );*/
      } else {
        // Show error message in chat
        final errorMessage = ChatMessage(
          text: '❌ Translation failed. Please try again.',
          timestamp: _getCurrentTimestamp(),
          language: targetName,
          isSender: !isSource,
          originalText: spokenText,
        );
        messages.add(errorMessage);
      }

    } catch (e) {
      _showError('Translation failed: ${e.toString()}');
      printDataLog(key: "Translation Process Error", value: e.toString());
    } finally {
      isTranslating.value = false;
      printDataLog(key: "Translation Process", value: "Translation process completed, isTranslating: ${isTranslating.value}");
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
        await speakTranslation(translatedText, targetLanguageCode.value);

        /*// Show confidence score
        Get.snackbar(
          'Translated with ${(translationConfidence.value * 100).toStringAsFixed(1)}% confidence',
          'Google Cloud Translation API',
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 1),
          backgroundColor: Colors.green.withOpacity(0.7),
          colorText: Colors.white,
        );*/
      }

    } catch (e) {
      _showError('Translation failed: ${e.toString()}');
    } finally {
      isTranslating.value = false;
    }
  }

  Future<void> speakTranslation(String text, String languageCode) async {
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

  Future<void> _stopListening() async {
    printDataLog(key: "Stop Listening", value: "Starting stop listening process, current recognizedText: '${recognizedText.value}'");
    try {
      // First, stop speech recognition to prevent any further result updates
      _speechToText.stop();
      
      // Clear recognized text immediately to prevent any further display
      printDataLog(key: "Stop Listening", value: "Clearing recognizedText: '${recognizedText.value}'");
      recognizedText.value = '';
      printDataLog(key: "Stop Listening", value: "After clearing recognizedText: '${recognizedText.value}'");
      
      _stopRecordingTimer();

      if (_recordingSeconds > 0) {
        // Deduct the recorded time via API
        await accumulateUsedSeconds(_recordingSeconds);
      }

      if (!isSpeaking.value) {
        isVoiceActive.value = false;
        _stopCumulativeTimer();
      }

      isListeningSource.value = false;
      isListeningTarget.value = false;
      _recordingSeconds = 0;
      
      // Ensure all loading flags are reset
      isTranslating.value = false;
      isDeductingTime.value = false;
      
      printDataLog(key: "Stop Listening", value: "Flags reset - isTranslating: ${isTranslating.value}, isDeductingTime: ${isDeductingTime.value}, recognizedText: '${recognizedText.value}'");
       
       // Save timer data when stopping listening
       _saveTimerData();
       printDataLog(key: "Stop Listening", value: "Completed stop listening process");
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

  void _showNoMinutesDialog() {
    _isDialogOpen = true;
    Get.dialog(
      AlertDialog(
        content: SizedBox(
          height: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16,),
              CustomImageView(
                width: 100,
                imagePath: ImageConstant.imgLogo,
              ),
              const SizedBox(height: 25,),
              const Text(
                'oops... you do you have talktime',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 25,),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CustomImageView(
                    width: 40,
                    imagePath: ImageConstant.imMicrop,
                  ),
                  const SizedBox(width: 16,),
                  CustomImageView(
                    width: 40,
                    imagePath: ImageConstant.imClose,
                  ),
                  const SizedBox(width: 16,),
                  CustomImageView(
                    width: 40,
                    imagePath: ImageConstant.imMicrop,
                  ),
                ],
              ),
              const SizedBox(height: 16,),
              ElevatedButton(
                onPressed:() {
                  // Close the dialog first
                  Get.back();
                  _isDialogOpen = false;
                  
                  // Navigate to the add minutes screen (payment gateway)
                  Get.toNamed(AppRoutes.payment);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black, // Make background transparent
                  foregroundColor: Colors.white,
                  shadowColor: Colors.transparent, // Remove default shadow
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0, // Remove elevation to avoid double shadow
                ),
                child: const Text(
                  'Buy Talk Time',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 10,),
              const Text("Our" ,style: TextStyle(color: Colors.black,fontSize: 16),),
              const SizedBox(height: 10,),
              ElevatedButton(
                onPressed:() {
                  _addFreeMinutes();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey, // Make background transparent
                  foregroundColor: Colors.white,
                  shadowColor: Colors.transparent, // Remove default shadow
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0, // Remove elevation to avoid double shadow
                ),
                child: const Text(
                  'Get 5 mins free',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 16,),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    ).then((_) {
      _isDialogOpen = false;
    });
  }


// open in show counter method ib image upload
//   void _showNoCounterDialog() {
//     _isDialogOpen = true;
//     Get.dialog(
//       AlertDialog(
//         content: SizedBox(
//           height: 400,
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const SizedBox(height: 16,),
//               CustomImageView(
//                 width: 100,
//                 imagePath: ImageConstant.imgLogo,
//               ),
//               const SizedBox(height: 25,),
//               const Text(
//                 'oops... you do you have counter',
//                 style: TextStyle(fontSize: 16),
//               ),
//               const SizedBox(height: 25,),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   CustomImageView(
//                     width: 40,
//                     imagePath: ImageConstant.imMicrop,
//                   ),
//                   const SizedBox(width: 16,),
//                   CustomImageView(
//                     width: 40,
//                     imagePath: ImageConstant.imClose,
//                   ),
//                   const SizedBox(width: 16,),
//                   CustomImageView(
//                     width: 40,
//                     imagePath: ImageConstant.imMicrop,
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16,),
//               ElevatedButton(
//                 onPressed:() {
//                   // Close the dialog first
//                   Get.back();
//                   _isDialogOpen = false;
//
//                   // Navigate to the add minutes screen (payment gateway)
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.black, // Make background transparent
//                   foregroundColor: Colors.white,
//                   shadowColor: Colors.transparent, // Remove default shadow
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   elevation: 0, // Remove elevation to avoid double shadow
//                 ),
//                 child: const Text(
//                   'Buy counter',
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 10,),
//               const Text("Our" ,style: TextStyle(color: Colors.black,fontSize: 16),),
//               const SizedBox(height: 10,),
//               ElevatedButton(
//                 onPressed:() {
//                   // add free counter
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.grey, // Make background transparent
//                   foregroundColor: Colors.white,
//                   shadowColor: Colors.transparent, // Remove default shadow
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   elevation: 0, // Remove elevation to avoid double shadow
//                 ),
//                 child: const Text(
//                   'Get 5 free counter',
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 16,),
//             ],
//           ),
//         ),
//       ),
//       barrierDismissible: false,
//     ).then((_) {
//       _isDialogOpen = false;
//     });
//   }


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
      
      // Save timer data when force stopping
      _saveTimerData();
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
                      '100+ Languages',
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
  @override
  void refresh() {
    messages.clear();
    //_loadWelcomeMessage();
    Get.snackbar('Refreshed', 'Chat cleared Translation ready');
  }

  void moveToScanScreen(){
    _drawerCustomController.selectedIndex.value = 1;
  }

  void moveTOAddMinutes(){
    _drawerCustomController.selectedIndex.value = 2;
  }

  void showNoMinutesDialog() {
    _showNoMinutesDialog();
  }

  /// Enhanced copy conversation method
  Future<void> copyConversation() async {
    if (messages.isEmpty) {
      Get.snackbar(
        'No Conversation',
        'Nothing to copy. Start scanning images first!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    try {
      final formattedConversation = _formatConversationForSharing();
      await Clipboard.setData(ClipboardData(text: formattedConversation));

      Get.snackbar(
        'Copied Successfully! 📋',
        'Full conversation copied to clipboard with ${messages.length} messages',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        mainButton: TextButton(
          onPressed: () => shareConversation(),
          child: const Text('Share Now', style: TextStyle(color: Colors.white)),
        ),
      );
    } catch (e) {
      _showError('Failed to copy conversation: ${e.toString()}');
    }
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
      
      // Save timer data when closing controller
      _saveTimerData();
    } catch (e) {
      printDataLog(key: "OnClose Error", value: e.toString());
    }
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  void loadUserdata() async {
    var userID  = await prefs.getString(uuid);
    
    // First, try to get time from the new API
    try {
      final timeData = await _apiController.getTotalTime(userId: int.parse(userID!));
      if (timeData != null && timeData['status'] == true) {
        // Parse the time string "HH:MM:SS" to get remaining minutes
        // The API returns remaining time in HH:MM:SS format
        final timeString = timeData['data']['total_time'] ?? '00:00:00';
        final timeParts = timeString.split(':');
        int hours = int.tryParse(timeParts[0]) ?? 0;
        int minutes = int.tryParse(timeParts[1]) ?? 0;
        int seconds = int.tryParse(timeParts[2]) ?? 0;
        
        // Convert to total remaining minutes
        final remainingTimeInMinutes = hours * 60 + minutes;
        
        // Update remaining minutes from API
        remainingMinutes.value = remainingTimeInMinutes;
        
        // Store the original time string from API for display purposes
        remainingTimeFromApi.value = timeString;
        
        // Calculate used time based on remaining vs total
        // If we have previous total minutes, we can calculate used time
        final previousTotal = totalMinutes.value;
        if (previousTotal > 0 && remainingTimeInMinutes <= previousTotal) {
          // Calculate used minutes
          final usedMinutes = previousTotal - remainingTimeInMinutes;
          usedTime.value = formatTime(usedMinutes * 60); // Convert minutes to seconds format for display
        } else {
          // If we don't have previous total, use remaining time as total for now
          totalMinutes.value = remainingTimeInMinutes;
          usedTime.value = '00:00'; // No time used yet
        }
        
        print("Updated timer data from API - totalMinutes: ${totalMinutes.value}, remainingMinutes: ${remainingMinutes.value}, remainingTimeFromApi: ${remainingTimeFromApi.value}, usedTime: ${usedTime.value}");
      } else {
        // Fallback to Firebase if API fails
        _loadFromFirebase(userID);
      }
    } catch (e) {
      print("Error fetching time from API: $e");
      // Fallback to Firebase if API fails
      _loadFromFirebase(userID!);
    }
    
    // Save updated timer data after loading user data
    _saveTimerData();
  }
  
  /// Fallback method to load data from Firebase
  void _loadFromFirebase(String userID) async {
    authService.getUser(userID).then((userData) {
      // Update timer values from Firebase
      final firebaseRemainingMinutes = userData!.remainingMinutes;
      
      // Update remaining minutes from Firebase
      remainingMinutes.value = firebaseRemainingMinutes;
      
      // Convert remaining minutes to HH:MM:SS format for display consistency
      final hours = firebaseRemainingMinutes ~/ 60;
      final minutes = firebaseRemainingMinutes % 60;
      remainingTimeFromApi.value = '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:00';
      
      // Calculate used time based on remaining vs total
      // If we have previous total minutes, we can calculate used time
      final previousTotal = totalMinutes.value;
      if (previousTotal > 0 && firebaseRemainingMinutes <= previousTotal) {
        // Calculate used minutes
        final usedMinutes = previousTotal - firebaseRemainingMinutes;
        usedTime.value = formatTime(usedMinutes * 60); // Convert minutes to seconds format for display
      } else {
        // If we don't have previous total, use remaining time as total for now
        totalMinutes.value = firebaseRemainingMinutes;
        usedTime.value = '00:00'; // No time used yet
      }
      
      print("Updated timer data from Firebase - totalMinutes: ${totalMinutes.value}, remainingMinutes: ${remainingMinutes.value}, remainingTimeFromApi: ${remainingTimeFromApi.value}, usedTime: ${usedTime.value}");
    });
  }

  /// Share conversation to social media apps
  Future<void> shareConversation() async {
    try {
      if (messages.isEmpty) {
        Get.snackbar(
          'No Conversation',
          'Nothing to share. Start a conversation first!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return;
      }

      // Format conversation for sharing
      final formattedConversation = _formatConversationForSharing();

      // Show sharing options dialog
      _showSharingOptionsDialog(formattedConversation);

    } catch (e) {
      _showError('Failed to share conversation: ${e.toString()}');
    }
  }

  void reviewScreen(){
    Get.toNamed(AppRoutes.feedbackScreen);
  }


  /// Format conversation messages for sharing
  String _formatConversationForSharing() {
    final StringBuffer buffer = StringBuffer();

    // Add header
    buffer.writeln('📸 TalkUp Voice Conversation');
    buffer.writeln('🌐 Powered by TalkUp');
    buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    buffer.writeln();

    // Add conversation stats
    buffer.writeln('📊 CONVERSATION STATS:');
    buffer.writeln('• Total Voice: ${totalTranslations.value}');
    buffer.writeln('• Languages: ${sourceLanguageName.value} → ${targetLanguageName.value}');
    if (translationConfidence.value > 0) {
      buffer.writeln('• Avg Confidence: ${(translationConfidence.value * 100).toStringAsFixed(1)}%');
    }
    buffer.writeln('• VOICE Time: ${usedTime.value}');
    buffer.writeln();
    buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    buffer.writeln();

    // Add messages
    for (int i = 0; i < messages.length; i++) {
      final message = messages[i];

      if (message.messageType == MessageType.welcome) {
        continue; // Skip welcome message
      }

      // Add message number
      buffer.writeln('📄 VOICE ${i + 1}:');
      buffer.writeln();

      if (message.isSender) {
        // Original scanned text
        buffer.writeln('🔍 ORIGINAL TEXT (${message.language}):');
        buffer.writeln('"${message.text}"');
        buffer.writeln();
      } else {
        // Translated text
        buffer.writeln('🌐 TRANSLATION (${message.language}):');
        buffer.writeln('"${message.text}"');

        if (message.translationConfidence != null && message.translationConfidence! > 0) {
          buffer.writeln();
          buffer.writeln('✅ Confidence: ${(message.translationConfidence! * 100).toStringAsFixed(1)}%');
        }

        if (message.detectedLanguage != null && message.detectedLanguage!.isNotEmpty) {
          buffer.writeln('🔍 Detected: ${message.detectedLanguage}');
        }

        buffer.writeln();
        buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        buffer.writeln();
      }
    }

    // Add footer
    buffer.writeln('🚀 Created with TalkUp - AI Voice Translation App');
    buffer.writeln('📱 Download now for instant image & voice translation!');

    return buffer.toString();
  }

  /// Show sharing options dialog
  void _showSharingOptionsDialog(String conversationText) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.blue.shade50, Colors.green.shade50],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.share, color: Colors.blue.shade600, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Share Conversation',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade800,
                          ),
                        ),
                        Text(
                          'Choose how to share your scan results',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Sharing Options
              Column(
                children: [
                  // Share Full Conversation
                  _buildShareOption(
                    icon: Icons.chat_bubble_outline,
                    title: 'Full Conversation',
                    subtitle: 'Share complete scan history with translations',
                    color: Colors.blue.shade600,
                    onTap: () {
                      Get.back();
                      _shareText(conversationText, 'TalkUp Image Scanner Conversation');
                    },
                  ),
                  const SizedBox(height: 12),
                  // Share Latest Scan Only
                  _buildShareOption(
                    icon: Icons.camera_alt,
                    title: 'Latest Scan Only',
                    subtitle: 'Share just the most recent scan result',
                    color: Colors.green.shade600,
                    onTap: () {
                      Get.back();
                      _shareLatestScan();
                    },
                  ),
                  const SizedBox(height: 12),
                  // Share Summary Only
                  _buildShareOption(
                    icon: Icons.summarize,
                    title: 'Share Summary',
                    subtitle: 'Share stats and key information only',
                    color: Colors.purple.shade600,
                    onTap: () {
                      Get.back();
                      _shareSummary();
                    },
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Cancel button
              TextButton(
                onPressed: () => Get.back(),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  /// Build share option widget
  Widget _buildShareOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.grey.shade400, size: 16),
          ],
        ),
      ),
    );
  }

  /// Share text using platform share sheet
  Future<void> _shareText(String text, String subject) async {
    try {
      final result = await Share.share(
        text,
        subject: subject,
      );

      if (result.status == ShareResultStatus.success) {
        Get.snackbar(
          'Shared Successfully! 🎉',
          'Your conversation has been shared',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green.withOpacity(0.8),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      } else if (result.status == ShareResultStatus.dismissed) {
        Get.snackbar(
          'Share Cancelled',
          'You cancelled the sharing process',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.grey.withOpacity(0.8),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      _showError('Failed to share: ${e.toString()}');
    }
  }

  /// Share only the latest scan result
  Future<void> _shareLatestScan() async {
    if (messages.length < 2) {
      Get.snackbar('No Scan Results', 'No scan results to share');
      return;
    }

    // Find the latest original and translated messages
    ChatMessage? latestOriginal;
    ChatMessage? latestTranslated;

    for (int i = messages.length - 1; i >= 0; i--) {
      final message = messages[i];
      if (message.messageType != MessageType.welcome) {
        if (message.isSender && latestOriginal == null) {
          latestOriginal = message;
        } else if (!message.isSender && latestTranslated == null) {
          latestTranslated = message;
        }

        if (latestOriginal != null && latestTranslated != null) break;
      }
    }

    if (latestOriginal == null) {
      Get.snackbar('No Voice Results', 'No Voice results to share');
      return;
    }

    final StringBuffer buffer = StringBuffer();
    buffer.writeln('📸 TalkUp Voice Result');
    buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    buffer.writeln();

    buffer.writeln('🔍 Voice TEXT (${latestOriginal.language}):');
    buffer.writeln('"${latestOriginal.text}"');
    buffer.writeln();

    if (latestTranslated != null) {
      buffer.writeln('🌐 TRANSLATION (${latestTranslated.language}):');
      buffer.writeln('"${latestTranslated.text}"');

      if (latestTranslated.translationConfidence != null && latestTranslated.translationConfidence! > 0) {
        buffer.writeln();
        buffer.writeln('✅ Confidence: ${(latestTranslated.translationConfidence! * 100).toStringAsFixed(1)}%');
      }
    }

    buffer.writeln();
    buffer.writeln('🚀 Powered by TalkUp - AI Translation App');

    await _shareText(buffer.toString(), 'TalkUp Voice Result');
  }

  /// Copy conversation to clipboard
  Future<void> _copyToClipboard(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      Get.snackbar(
        'Copied to Clipboard! 📋',
        'Conversation text has been copied',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.blue.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      _showError('Failed to copy to clipboard: ${e.toString()}');
    }
  }

  /// Share conversation summary
  Future<void> _shareSummary() async {
    final StringBuffer buffer = StringBuffer();

    buffer.writeln('📸 TalkUp Voice Summary');
    buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    buffer.writeln();

    buffer.writeln('📊 SCAN SESSION RESULTS:');
    buffer.writeln('• Total Voice: ${totalTranslations.value}');
    buffer.writeln('• Languages: ${sourceLanguageName.value} → ${targetLanguageName.value}');
    buffer.writeln('• Session Time: ${usedTime.value}');
    buffer.writeln('• Remaining Time: $formattedRemainingTime');

    if (translationConfidence.value > 0) {
      buffer.writeln('• Average Accuracy: ${(translationConfidence.value * 100).toStringAsFixed(1)}%');
    }

    if (detectedLanguage.value.isNotEmpty && detectedLanguage.value != sourceLanguageCode.value) {
      buffer.writeln('• Auto-detected Language: ${detectedLanguage.value}');
    }

    buffer.writeln();
    buffer.writeln('🌟 FEATURES USED:');
    buffer.writeln('• ✅ Image Text Recognition (Google ML Kit)');
    buffer.writeln('• ✅ AI Translation');
    buffer.writeln('• ✅ Multi-language Support');
    buffer.writeln('• ✅ Real-time Processing');

    buffer.writeln();
    buffer.writeln('🚀 Experience the power of AI translation!');
    buffer.writeln('📱 Download TalkUp for instant image & voice translation');

    await _shareText(buffer.toString(), 'TalkUp Voice Session Summary');
  }

  /// Load timer data from local storage
  /// Returns true if local data was found and loaded, false otherwise
  Future<bool> _loadTimerData() async {
    try {
      // Load saved timer values from shared preferences
      final prefs = await SharedPreferences.getInstance();
      
      bool hasLocalData = false;
      
      // Load used time (string format)
      final savedUsedTime = prefs.getString(PREF_USED_TIME);
      if (savedUsedTime != null) {
        usedTime.value = savedUsedTime;
        print("Loaded usedTime from local storage: $savedUsedTime");
        hasLocalData = true;
      }
      
      // Load cumulative seconds (int)
      final savedCumulativeSeconds = prefs.getInt(PREF_CUMULATIVE_SECONDS);
      if (savedCumulativeSeconds != null) {
        _cumulativeUsedSeconds = savedCumulativeSeconds;
        print("Loaded _cumulativeUsedSeconds from local storage: $_cumulativeUsedSeconds");
        hasLocalData = true;
      }
      
      // Load total minutes (int)
      final savedTotalMinutes = prefs.getInt(PREF_TOTAL_MINUTES);
      if (savedTotalMinutes != null) {
        totalMinutes.value = savedTotalMinutes;
        print("Loaded totalMinutes from local storage: $savedTotalMinutes");
        hasLocalData = true;
      }
      
      // Load remaining minutes (int)
      final savedRemainingMinutes = prefs.getInt(PREF_REMAINING_MINUTES);
      if (savedRemainingMinutes != null) {
        remainingMinutes.value = savedRemainingMinutes;
        print("Loaded remainingMinutes from local storage: $savedRemainingMinutes");
        hasLocalData = true;
      }
      
      print("Loaded timer data from local storage - usedTime: ${usedTime.value}, remainingMinutes: ${remainingMinutes.value}, hasLocalData: $hasLocalData");
      return hasLocalData;
    } catch (e) {
      printDataLog(key: "Load Timer Data Error", value: e.toString());
      return false;
    }
  }
  /// Save timer data to local storage
  Future<void> _saveTimerData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Save all timer-related values
      await prefs.setString(PREF_USED_TIME, usedTime.value);
      await prefs.setInt(PREF_CUMULATIVE_SECONDS, _cumulativeUsedSeconds);
      await prefs.setInt(PREF_TOTAL_MINUTES, totalMinutes.value);
      await prefs.setInt(PREF_REMAINING_MINUTES, remainingMinutes.value);
      
      print("Saved timer data to local storage - usedTime: ${usedTime.value}, remainingMinutes: ${remainingMinutes.value}");
    } catch (e) {
      printDataLog(key: "Save Timer Data Error", value: e.toString());
    }
  }
  /// Clear timer data from local storage
  Future<void> clearTimerData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      await prefs.remove(PREF_USED_TIME);
      await prefs.remove(PREF_CUMULATIVE_SECONDS);
      await prefs.remove(PREF_TOTAL_MINUTES);
      await prefs.remove(PREF_REMAINING_MINUTES);
      
      print("Cleared timer data from local storage");
    } catch (e) {
      printDataLog(key: "Clear Timer Data Error", value: e.toString());
    }
  }
}
