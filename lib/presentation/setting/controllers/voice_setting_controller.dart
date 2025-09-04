// lib/controllers/voice_setting_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:translator/translator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/constants.dart';

class VoiceSettingController extends GetxController {
  // Services
  late stt.SpeechToText _speechToText;
  late FlutterTts _flutterTts;
  final GoogleTranslator _translator = GoogleTranslator();

  // Observable variables
  final RxBool isListening = false.obs;
  final RxBool isSpeaking = false.obs;
  final RxBool isTranslating = false.obs;
  final RxString recognizedText = ''.obs;
  final RxString translatedText = ''.obs;
  final RxDouble confidence = 0.0.obs;

  // Language settings
  final RxString sourceLanguage = 'en'.obs;
  final RxString targetLanguage = 'hi'.obs;
  final RxString sourceLanguageName = 'English'.obs;
  final RxString targetLanguageName = 'Hindi'.obs;

  // Voice Management
  final RxList<Map<String, dynamic>> availableVoices = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> maleVoices = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> femaleVoices = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> childVoices = <Map<String, dynamic>>[].obs;

  final RxString selectedVoiceType = 'female'.obs; // male, female, child
  final RxMap<String, dynamic> selectedVoice = <String, dynamic>{}.obs;
  final RxString selectedVoiceName = 'Default Female'.obs;

  // Voice settings
  final RxDouble speechRate = 0.5.obs;
  final RxDouble pitch = 1.0.obs;
  final RxDouble volume = 1.0.obs;
  final RxBool autoTranslate = true.obs;
  final RxBool autoSpeak = true.obs;

  // Available locales
  final RxList<stt.LocaleName> availableLocales = <stt.LocaleName>[].obs;

  // Voice categories
  final List<Map<String, dynamic>> voiceCategories = [
    {
      'type': 'female',
      'name': 'Female Voice',
      'icon': Icons.woman,
      'color': Colors.pink,
      'description': 'Natural female voice'
    },
    {
      'type': 'male',
      'name': 'Male Voice',
      'icon': Icons.man,
      'color': Colors.blue,
      'description': 'Deep male voice'
    },
    {
      'type': 'child',
      'name': 'Child Voice',
      'icon': Icons.child_care,
      'color': Colors.orange,
      'description': 'Young child voice'
    },
  ];


  @override
  void onInit() {
    super.onInit();
    initializeServices();
  }

  @override
  void onClose() {
    _speechToText.stop();
    _flutterTts.stop();
    super.onClose();
  }

  /// Initialize speech and TTS services
  Future<void> initializeServices() async {
    try {
      // Initialize Speech-to-Text
      _speechToText = stt.SpeechToText();
      await _requestPermissions();

      // Initialize Text-to-Speech
      _flutterTts = FlutterTts();
      await _configureTts();

      // Load settings first
      await _loadSettings();

      // Get available locales and voices
      await _getAvailableLocales();
      await _loadAvailableVoices();

      Get.snackbar(
        'Voice Services Ready',
        'Speech recognition and text-to-speech initialized successfully',
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      print('❌ Initialization Error: $e');
      Get.snackbar(
        'Initialization Error',
        'Failed to initialize voice services: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Request microphone permissions
  Future<void> _requestPermissions() async {
    final microphoneStatus = await Permission.microphone.request();
    if (microphoneStatus != PermissionStatus.granted) {
      Get.snackbar(
        'Permission Required',
        'Microphone permission is required for voice recognition',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Configure Text-to-Speech
  Future<void> _configureTts() async {
    try {
      await _flutterTts.setLanguage(targetLanguage.value);
      await _flutterTts.setSpeechRate(speechRate.value);
      await _flutterTts.setPitch(pitch.value);
      await _flutterTts.setVolume(volume.value);

      _flutterTts.setStartHandler(() {
        isSpeaking.value = true;
      });

      _flutterTts.setCompletionHandler(() {
        isSpeaking.value = false;
      });

      _flutterTts.setErrorHandler((msg) {
        isSpeaking.value = false;
        print('❌ TTS Error: $msg');
        Get.snackbar('TTS Error', msg, backgroundColor: Colors.red, colorText: Colors.white);
      });
    } catch (e) {
      print('❌ TTS Configuration Error: $e');
    }
  }

  /// Get available speech recognition locales
  Future<void> _getAvailableLocales() async {
    try {
      final locales = await _speechToText.locales();
      availableLocales.assignAll(locales);
      print('📍 Available locales: ${locales.length}');
    } catch (e) {
      print('❌ Error getting locales: $e');
    }
  }

  /// FIXED: Load and categorize available voices with better error handling
  Future<void> _loadAvailableVoices() async {
    try {
      print('📢 Loading available voices...');

      final voices = await _flutterTts.getVoices;
      print('📢 Raw voices received: ${voices.length}');

      availableVoices.clear();
      maleVoices.clear();
      femaleVoices.clear();
      childVoices.clear();

      if (voices.isEmpty) {
        print('⚠️ No voices returned from system');
        _addDefaultVoices();
        await _setInitialVoice();
        return;
      }

      for (var voice in voices) {
        try {
          if (voice is Map<String, dynamic>) {
            // Print voice details for debugging (first few only)
            if (availableVoices.length < 3) {
              print('📢 Voice details: $voice');
            }

            // Get locale/language for filtering
            String? locale = voice['locale']?.toString() ?? voice['language']?.toString();

            if (locale != null && locale.toLowerCase().startsWith('en')) {
              // Ensure we have required fields
              if (_isValidVoice(voice)) {
                availableVoices.add(Map<String, dynamic>.from(voice));

                // Categorize voices
                final voiceName = voice['name']?.toString().toLowerCase() ?? '';
                final gender = voice['gender']?.toString().toLowerCase() ?? '';

                if (_isMaleVoice(voiceName, gender)) {
                  maleVoices.add(Map<String, dynamic>.from(voice));
                } else if (_isChildVoice(voiceName, gender)) {
                  childVoices.add(Map<String, dynamic>.from(voice));
                } else {
                  femaleVoices.add(Map<String, dynamic>.from(voice));
                }
              } else {
                print('⚠️ Voice missing required fields: ${voice['name']}');
              }
            }
          }
        } catch (e) {
          print('❌ Error processing voice: ${voice['name']}, Error: $e');
          continue;
        }
      }

      print('📢 Categorized voices:');
      print('  Male: ${maleVoices.length}');
      print('  Female: ${femaleVoices.length}');
      print('  Child: ${childVoices.length}');

      // Add default voices if categories are empty
      _addDefaultVoices();

      // Set initial voice
      await _setInitialVoice();

    } catch (e) {
      print('❌ Error loading voices: $e');
      _addDefaultVoices();
      await _setInitialVoice();
    }
  }

  /// Validate if voice is usable
  bool _isValidVoice(Map<String, dynamic> voice) {
    if (voice.isEmpty) return false;

    // Must have either name or identifier
    if (voice['name'] == null && voice['identifier'] == null) return false;

    // Must have locale or language
    if (voice['locale'] == null && voice['language'] == null) return false;

    return true;
  }

  /// Check if voice is male based on name and gender
  bool _isMaleVoice(String voiceName, String gender) {
    final maleKeywords = ['male', 'man', 'boy', 'masculine', 'deep'];
    final maleNames = ['alex', 'daniel', 'david', 'fred', 'jorge', 'tom', 'mark', 'james', 'robert'];

    if (gender.contains('male') && !gender.contains('female')) return true;

    return maleKeywords.any((keyword) => voiceName.contains(keyword)) ||
        maleNames.any((name) => voiceName.contains(name));
  }

  /// Check if voice is child based on name
  bool _isChildVoice(String voiceName, String gender) {
    final childKeywords = ['child', 'kid', 'young', 'junior', 'little'];
    return childKeywords.any((keyword) => voiceName.contains(keyword));
  }

  /// Enhanced add default voices
  void _addDefaultVoices() {
    // Add default male voices
    if (maleVoices.isEmpty) {
      maleVoices.addAll([
        {
          'name': 'Default Male',
          'locale': 'en-US',
          'gender': 'male',
          'isDefault': true
        },
        {
          'name': 'Alternative Male',
          'locale': 'en-GB',
          'gender': 'male',
          'isDefault': true
        }
      ]);
    }

    // Add default female voices
    if (femaleVoices.isEmpty) {
      femaleVoices.addAll([
        {
          'name': 'Default Female',
          'locale': 'en-US',
          'gender': 'female',
          'isDefault': true
        },
        {
          'name': 'Alternative Female',
          'locale': 'en-GB',
          'gender': 'female',
          'isDefault': true
        }
      ]);
    }

    // Add default child voices
    if (childVoices.isEmpty) {
      childVoices.addAll([
        {
          'name': 'Default Child',
          'locale': 'en-US',
          'gender': 'neutral',
          'isDefault': true
        }
      ]);
    }

    print('✅ Added default voices to empty categories');
  }

  /// Set initial voice based on preference
  Future<void> _setInitialVoice() async {
    final voiceType = selectedVoiceType.value;
    List<Map<String, dynamic>> voiceList;

    switch (voiceType) {
      case 'male':
        voiceList = maleVoices;
        break;
      case 'child':
        voiceList = childVoices;
        break;
      default:
        voiceList = femaleVoices;
    }

    if (voiceList.isNotEmpty) {
      await setVoice(voiceList.first);
    } else {
      // Ultimate fallback
      selectedVoice.value = {
        'name': 'System Default',
        'locale': 'en-US',
        'isDefault': true
      };
      selectedVoiceName.value = 'System Default';
    }
  }

  /// Set voice type (male, female, child)
  Future<void> setVoiceType(String type) async {
    selectedVoiceType.value = type;

    List<Map<String, dynamic>> voiceList;
    switch (type) {
      case 'male':
        voiceList = maleVoices;
        break;
      case 'child':
        voiceList = childVoices;
        break;
      default:
        voiceList = femaleVoices;
    }

    if (voiceList.isNotEmpty) {
      await setVoice(voiceList.first);
    }

    await _saveSettings();
  }

  /// FIXED: Set specific voice with proper error handling
  Future<void> setVoice(Map<String, dynamic> voice) async {
    try {
      // Validate voice parameter
      if (voice.isEmpty || voice['name'] == null) {
        print('❌ Invalid voice parameter: $voice');
        _showError('Invalid voice selected');
        return;
      }

      selectedVoice.value = voice;
      selectedVoiceName.value = voice['name']?.toString() ?? 'Unknown Voice';

      // Don't set default voices through TTS
      if (voice['isDefault'] == true) {
        print('✅ Using default voice: ${selectedVoiceName.value}');
        Get.snackbar(
          'Voice Changed',
          'Selected ${selectedVoiceName.value}',
          backgroundColor: Colors.green.withOpacity(0.8),
          colorText: Colors.white,
          duration: const Duration(seconds: 1),
        );
        await _saveSettings();
        return;
      }

      // Create properly formatted voice map for flutter_tts
      Map<String, String> voiceMap = {};

      // Handle different voice structures from different platforms
      if (voice['name'] != null) {
        voiceMap['name'] = voice['name'].toString();
      }

      if (voice['locale'] != null) {
        voiceMap['locale'] = voice['locale'].toString();
      } else if (voice['language'] != null) {
        // Some platforms use 'language' instead of 'locale'
        voiceMap['locale'] = voice['language'].toString();
      }

      // iOS specific handling
      if (voice['identifier'] != null) {
        voiceMap['identifier'] = voice['identifier'].toString();
      }

      // Validate that we have minimum required fields
      if (voiceMap['name'] == null && voiceMap['identifier'] == null) {
        print('❌ Voice missing required fields: $voice');
        _showError('Voice format not supported');
        return;
      }

      print('🎵 Setting voice: $voiceMap');

      // Attempt to set the voice
      await _flutterTts.setVoice(voiceMap);

      print('✅ Voice set successfully: ${selectedVoiceName.value}');

      Get.snackbar(
        'Voice Changed',
        'Selected ${selectedVoiceName.value}',
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 1),
      );

      // Save the selection
      await _saveSettings();

    } catch (e) {
      print('❌ Error setting voice: $e');
      _showError('Failed to set voice: ${e.toString()}');

      // Fallback to a default system voice
      await _setFallbackVoice();
    }
  }

  /// FIXED: Set fallback voice when primary selection fails
  Future<void> _setFallbackVoice() async {
    try {
      print('🔄 Setting fallback voice...');

      // Try to find any available voice
      if (availableVoices.isNotEmpty) {
        for (var voice in availableVoices) {
          try {
            if (_isValidVoice(voice)) {
              await setVoice(voice);
              return;
            }
          } catch (e) {
            print('⚠️ Fallback voice failed: ${voice['name']}, trying next...');
            continue;
          }
        }
      }

      // If all else fails, use a basic default
      selectedVoice.value = {
        'name': 'System Default',
        'locale': 'en-US',
        'isDefault': true
      };
      selectedVoiceName.value = 'System Default';

      print('✅ Using system default voice');

    } catch (e) {
      print('❌ Error setting fallback voice: $e');
    }
  }

  /// Start voice recognition
  Future<void> startListening() async {
    if (isListening.value) {
      await stopListening();
      return;
    }

    try {
      final available = await _speechToText.initialize(
        onStatus: (status) => print('Speech status: $status'),
        onError: (error) {
          isListening.value = false;
          Get.snackbar('Speech Error', error.errorMsg, backgroundColor: Colors.red, colorText: Colors.white);
        },
      );

      if (available) {
        isListening.value = true;
        recognizedText.value = '';
        confidence.value = 0.0;

        await _speechToText.listen(
          onResult: (result) {
            recognizedText.value = result.recognizedWords;
            confidence.value = result.confidence;

            if (result.finalResult && autoTranslate.value && recognizedText.value.isNotEmpty) {
              translateText();
            }
          },
          listenFor: const Duration(seconds: 10),
          pauseFor: const Duration(seconds: 3),
          partialResults: true,
          localeId: _getLocaleId(sourceLanguage.value),
        );
      } else {
        Get.snackbar('Speech Recognition', 'Speech recognition not available', backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      isListening.value = false;
      Get.snackbar('Error', 'Failed to start listening: ${e.toString()}', backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  /// Stop voice recognition
  Future<void> stopListening() async {
    if (isListening.value) {
      await _speechToText.stop();
      isListening.value = false;
    }
  }

  /// Translate recognized text using Google Translator
  Future<void> translateText() async {
    if (recognizedText.value.trim().isEmpty) {
      Get.snackbar('No Text', 'No text to translate', backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    isTranslating.value = true;

    try {
      final translation = await _translator.translate(
        recognizedText.value,
        from: sourceLanguage.value,
        to: targetLanguage.value,
      );

      translatedText.value = translation.text;

      if (autoSpeak.value && translatedText.value.isNotEmpty) {
        await speakTranslation();
      }

      Get.snackbar(
        'Translation Complete',
        '${sourceLanguageName.value} → ${targetLanguageName.value}',
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Translation Error',
        'Failed to translate: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isTranslating.value = false;
    }
  }

  /// FIXED: Enhanced speak translation with proper voice setting
  Future<void> speakTranslation() async {
    if (translatedText.value.trim().isEmpty) {
      Get.snackbar('No Translation', 'No translated text to speak', backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    try {
      // Ensure current voice is set
      if (selectedVoice.isNotEmpty && selectedVoice['isDefault'] != true) {
        await setVoice(selectedVoice);
      }

      await _flutterTts.setLanguage(targetLanguage.value);
      await _flutterTts.setSpeechRate(speechRate.value);
      await _flutterTts.setPitch(pitch.value);
      await _flutterTts.setVolume(volume.value);

      await _flutterTts.speak(translatedText.value);
    } catch (e) {
      print('❌ Error speaking: $e');
      _showError('Failed to speak: ${e.toString()}');
    }
  }

  /// Stop speaking
  Future<void> stopSpeaking() async {
    await _flutterTts.stop();
    isSpeaking.value = false;
  }

  /// FIXED: Test voice with current settings
  Future<void> testVoice() async {
    try {
      final testText = _getTestText(selectedVoiceType.value);

      // Ensure current voice is properly set
      if (selectedVoice.isNotEmpty && selectedVoice['isDefault'] != true) {
        await setVoice(selectedVoice);
      }

      await _flutterTts.speak(testText);

      Get.snackbar(
        'Voice Test',
        'Testing ${selectedVoiceName.value}',
        backgroundColor: Colors.blue.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      print('❌ Error testing voice: $e');
      _showError('Failed to test voice: ${e.toString()}');
    }
  }

  /// FIXED: Preview voice with better error handling
  Future<void> previewVoice(Map<String, dynamic> voice, [String? customText]) async {
    try {
      print('🎵 Previewing voice: ${voice['name']}');

      // Don't try to set default voices for preview
      if (voice['isDefault'] != true) {
        // Create properly formatted voice map
        Map<String, String> voiceMap = {};

        if (voice['name'] != null) {
          voiceMap['name'] = voice['name'].toString();
        }

        if (voice['locale'] != null) {
          voiceMap['locale'] = voice['locale'].toString();
        } else if (voice['language'] != null) {
          voiceMap['locale'] = voice['language'].toString();
        }

        if (voice['identifier'] != null) {
          voiceMap['identifier'] = voice['identifier'].toString();
        }

        // Temporarily set voice for preview
        await _flutterTts.setVoice(voiceMap);
      }

      final sampleText = customText ?? _getVoiceSampleText(selectedVoiceType.value);
      await _flutterTts.speak(sampleText);

      // Show preview feedback
      Get.snackbar(
        'Voice Preview',
        'Playing: ${voice['name']}',
        backgroundColor: Colors.blue.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      print('❌ Error previewing voice: $e');
      _showError('Failed to preview voice: ${e.toString()}');
    }
  }

  /// Get sample text for voice type
  String _getVoiceSampleText(String voiceType) {
    switch (voiceType) {
      case 'male':
        return 'Hello! This is a male voice speaking. How do I sound?';
      case 'child':
        return 'Hi there! This is a young voice. I sound fun, right?';
      default:
        return 'Hello! This is a female voice speaking. How do I sound?';
    }
  }

  /// Get test text for language
  String _getTestText(String voiceType) {
    switch (voiceType) {
      case 'male':
        return 'Hello! This is a male voice test.';
      case 'child':
        return 'Hi! This is a child voice test.';
      default:
        return 'Hello! This is a female voice test.';
    }
  }

  /// Get voices by type
  List<Map<String, dynamic>> getVoicesByType(String type) {
    switch (type) {
      case 'male':
        return maleVoices;
      case 'child':
        return childVoices;
      default:
        return femaleVoices;
    }
  }

  /// Get locale ID for speech recognition
  String? _getLocaleId(String langCode) {
    final locale = availableLocales.firstWhereOrNull(
          (locale) => locale.localeId.toLowerCase().startsWith(langCode.toLowerCase()),
    );
    return locale?.localeId;
  }

  /// Set source language
  void setSourceLanguage(String langCode) {
    sourceLanguage.value = langCode;
    sourceLanguageName.value = supportedLanguages[langCode]?['name'] ?? langCode;
    _saveSettings();
  }

  /// Set target language
  void setTargetLanguage(String langCode) {
    targetLanguage.value = langCode;
    targetLanguageName.value = supportedLanguages[langCode]?['name'] ?? langCode;
    _configureTts();
    _saveSettings();
  }

  /// Swap languages
  void swapLanguages() {
    final tempCode = sourceLanguage.value;
    final tempName = sourceLanguageName.value;

    setSourceLanguage(targetLanguage.value);
    setTargetLanguage(tempCode);

    // Swap texts
    final tempText = recognizedText.value;
    recognizedText.value = translatedText.value;
    translatedText.value = tempText;
  }

  /// Update speech rate
  void updateSpeechRate(double rate) {
    speechRate.value = rate;
    _flutterTts.setSpeechRate(rate);
    _saveSettings();
  }

  /// Update pitch
  void updatePitch(double newPitch) {
    pitch.value = newPitch;
    _flutterTts.setPitch(newPitch);
    _saveSettings();
  }

  /// Update volume
  void updateVolume(double newVolume) {
    volume.value = newVolume;
    _flutterTts.setVolume(newVolume);
    _saveSettings();
  }

  /// Toggle auto translate
  void toggleAutoTranslate() {
    autoTranslate.value = !autoTranslate.value;
    _saveSettings();
  }

  /// Toggle auto speak
  void toggleAutoSpeak() {
    autoSpeak.value = !autoSpeak.value;
    _saveSettings();
  }

  /// Clear all texts
  void clearTexts() {
    recognizedText.value = '';
    translatedText.value = '';
    confidence.value = 0.0;
  }

  /// Load saved settings
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      sourceLanguage.value = prefs.getString('voice_source_language') ?? 'en';
      targetLanguage.value = prefs.getString('voice_target_language') ?? 'hi';
      speechRate.value = prefs.getDouble('voice_speech_rate') ?? 0.5;
      pitch.value = prefs.getDouble('voice_pitch') ?? 1.0;
      volume.value = prefs.getDouble('voice_volume') ?? 1.0;
      autoTranslate.value = prefs.getBool('voice_auto_translate') ?? true;
      autoSpeak.value = prefs.getBool('voice_auto_speak') ?? true;

      // Load voice preferences
      selectedVoiceType.value = prefs.getString('voice_type') ?? 'female';
      selectedVoiceName.value = prefs.getString('voice_name') ?? 'Default Female';

      // Update language names
      sourceLanguageName.value = supportedLanguages[sourceLanguage.value]?['name'] ?? sourceLanguage.value;
      targetLanguageName.value = supportedLanguages[targetLanguage.value]?['name'] ?? targetLanguage.value;
    } catch (e) {
      print('Error loading settings: $e');
    }
  }

  /// Save settings
  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('voice_source_language', sourceLanguage.value);
      await prefs.setString('voice_target_language', targetLanguage.value);
      await prefs.setDouble('voice_speech_rate', speechRate.value);
      await prefs.setDouble('voice_pitch', pitch.value);
      await prefs.setDouble('voice_volume', volume.value);
      await prefs.setBool('voice_auto_translate', autoTranslate.value);
      await prefs.setBool('voice_auto_speak', autoSpeak.value);

      // Save voice preferences
      await prefs.setString('voice_type', selectedVoiceType.value);
      await prefs.setString('voice_name', selectedVoiceName.value);
    } catch (e) {
      print('Error saving settings: $e');
    }
  }

  /// Show error
  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }
}
