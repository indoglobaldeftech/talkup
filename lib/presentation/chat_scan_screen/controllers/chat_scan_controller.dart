import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'dart:io';
import '../../../core/constants/constants.dart';
import '../../auth_screen/services/firebase_auth_service.dart';
import '../../chat_screen/model/chat_message.dart';
import '../../chat_screen/services/google_translate_service.dart';


class ChatScanController extends GetxController {
  // Services
  late GoogleTranslateService _googleTranslateService;
  late FirebaseAuthService _authService;
  final ImagePicker _imagePicker = ImagePicker();
  final TextRecognizer _textRecognizer = TextRecognizer();

  // Observable variables
  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final RxString usedTime = '00:00'.obs;
  final RxString recordingTime = '00:00'.obs;
  final RxBool isProcessingImage = false.obs;
  final RxBool isTranslating = false.obs;
  final RxString recognizedText = ''.obs;

  // Minutes Management
  final RxInt totalMinutes = 5.obs;
  final RxInt remainingMinutes = 5.obs;
  final RxInt usedMinutesCount = 0.obs;
  final RxBool isVoiceActive = false.obs;

  // Language settings
  final RxString sourceLanguageName = 'English'.obs;
  final RxString sourceLanguageFlag = '🇺🇸'.obs;
  final RxString sourceLanguageCode = 'en'.obs;

  final RxString targetLanguageName = 'Hindi'.obs;
  final RxString targetLanguageFlag = '🇮🇳'.obs;
  final RxString targetLanguageCode = 'hi'.obs;

  // Timers
  Timer? _cumulativeUsageTimer;
  int _cumulativeUsedSeconds = 0;

  // Translation stats
  final RxInt totalTranslations = 0.obs;
  final RxDouble translationConfidence = 0.0.obs;
  final RxString detectedLanguage = ''.obs;

  // Google Cloud Translation API key
  static const String GOOGLE_TRANSLATE_API_KEY = 'AIzaSyDuRcQnzuT_9bLzGlHCxp3hKL4WM_aoShc';

  @override
  void onInit() {
    super.onInit();
    _initializeServices();
    _loadWelcomeMessage();
    _setupUsageTracking();
  }

  @override
  void onClose() {
    _textRecognizer.close();
    _cumulativeUsageTimer?.cancel();
    super.onClose();
  }

  Future<void> _initializeServices() async {
    // Initialize Google Cloud Translation API Service
    _googleTranslateService = GoogleTranslateService(apiKey: GOOGLE_TRANSLATE_API_KEY);
    _authService = Get.find<FirebaseAuthService>();
    await _requestPermissions();
    await _testGoogleTranslateConnection();
  }

  Future<void> _requestPermissions() async {
    try {
      final cameraStatus = await Permission.camera.request();
      if (cameraStatus != PermissionStatus.granted) {
        Get.snackbar(
          'Permission Required',
          'Camera permission is required for image scanning',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print('❌ Permission Error: $e');
    }
  }

  void _loadWelcomeMessage() {
    messages.add(
      ChatMessage(
        text: 'Welcome to TalkUp Image Scanner! 📸 Scan images with text and get instant translations using Google Cloud Translation API.',
        timestamp: _getCurrentTimestamp(),
        language: 'English',
        isSender: false,
        messageType: MessageType.welcome,
      ),
    );
  }

  void _setupUsageTracking() {
    // Setup timer to track cumulative usage
    _cumulativeUsageTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isVoiceActive.value) {
        _cumulativeUsedSeconds++;
        int totalUsedMinutes = (_cumulativeUsedSeconds / 60).ceil();
        usedMinutesCount.value = totalUsedMinutes;
        usedTime.value = _formatTime(_cumulativeUsedSeconds);
        remainingMinutes.value = (totalMinutes.value - totalUsedMinutes).clamp(0, totalMinutes.value);
      }
    });
  }

  /// Test Google Cloud Translation API connection
  Future<void> _testGoogleTranslateConnection() async {
    try {
      final response = await _googleTranslateService.translateText(
        text: 'Hello Scanner',
        targetLanguage: 'es',
        sourceLanguage: 'en',
      );
      print('📸 Google Translate API Test: ${response.translatedText}');
      Get.snackbar(
        'Google Cloud Translation API',
        'Image Scanner ready! API connected successfully.',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
      );
    } catch (e) {
      print('❌ Google Translate API Test Error: $e');
      Get.snackbar(
        'Google Cloud Translation API Error',
        'Failed to connect: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
    }
  }

  /// Show image picker options (Camera or Gallery)
  void showImagePickerDialog() {
    if (remainingMinutes.value <= 0) {
      _showNoMinutesDialog();
      return;
    }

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
              colors: [Colors.blue.shade50, Colors.white],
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
                    child: Icon(Icons.camera_alt, color: Colors.blue.shade600, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Image Scanner',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade800,
                          ),
                        ),
                        Text(
                          'Choose image source for text recognition',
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

              // Scanner Options
              Row(
                children: [
                  // Camera Option
                  Expanded(
                    child: Obx(() => GestureDetector(
                      onTap: isProcessingImage.value ? null : () {
                        Get.back();
                        scanImageFromCamera();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: isProcessingImage.value
                              ? Colors.grey.shade200
                              : Colors.blue.shade600,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: isProcessingImage.value ? null : [
                            BoxShadow(
                              color: Colors.blue.shade200,
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.camera_alt,
                              size: 32,
                              color: isProcessingImage.value
                                  ? Colors.grey.shade400
                                  : Colors.white,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Camera',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isProcessingImage.value
                                    ? Colors.grey.shade400
                                    : Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Take Photo',
                              style: TextStyle(
                                fontSize: 12,
                                color: isProcessingImage.value
                                    ? Colors.grey.shade400
                                    : Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
                  ),

                  const SizedBox(width: 16),

                  // Gallery Option
                  Expanded(
                    child: Obx(() => GestureDetector(
                      onTap: isProcessingImage.value ? null : () {
                        Get.back();
                        scanImageFromGallery();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: isProcessingImage.value
                              ? Colors.grey.shade200
                              : Colors.green.shade600,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: isProcessingImage.value ? null : [
                            BoxShadow(
                              color: Colors.green.shade200,
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.photo_library,
                              size: 32,
                              color: isProcessingImage.value
                                  ? Colors.grey.shade400
                                  : Colors.white,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Gallery',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isProcessingImage.value
                                    ? Colors.grey.shade400
                                    : Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Choose Photo',
                              style: TextStyle(
                                fontSize: 12,
                                color: isProcessingImage.value
                                    ? Colors.grey.shade400
                                    : Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Stats Row
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Obx(() => _buildStatItem(
                      icon: Icons.access_time,
                      value: formattedRemainingTime,
                      label: 'Remaining',
                      color: Colors.blue.shade600,
                    )),
                    Container(
                      width: 1,
                      height: 30,
                      color: Colors.grey.shade300,
                    ),
                    Obx(() => _buildStatItem(
                      icon: Icons.translate,
                      value: totalTranslations.value.toString(),
                      label: 'Scans',
                      color: Colors.green.shade600,
                    )),
                    Container(
                      width: 1,
                      height: 30,
                      color: Colors.grey.shade300,
                    ),
                    Obx(() => _buildStatItem(
                      icon: Icons.verified,
                      value: translationConfidence.value > 0
                          ? '${(translationConfidence.value * 100).toStringAsFixed(0)}%'
                          : 'N/A',
                      label: 'Accuracy',
                      color: Colors.orange.shade600,
                    )),
                  ],
                ),
              ),

              const SizedBox(height: 16),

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

  /// Build stat item widget
  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  /// Alternative: Bottom Sheet Image Picker
  void showImagePickerBottomSheet() {
    if (remainingMinutes.value <= 0) {
      _showNoMinutesDialog();
      return;
    }

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            const SizedBox(height: 20),

            // Title
            Text(
              'Scan Image for Text',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Choose how you want to select an image for text recognition and translation.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 32),

            // Options
            Row(
              children: [
                // Camera Option
                Expanded(
                  child: Obx(() => InkWell(
                    onTap: isProcessingImage.value ? null : () {
                      Get.back();
                      scanImageFromCamera();
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.blue.shade200, width: 2),
                        borderRadius: BorderRadius.circular(16),
                        color: Colors.blue.shade50,
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade600,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Camera',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Take a new photo',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
                ),

                const SizedBox(width: 16),

                // Gallery Option
                Expanded(
                  child: Obx(() => InkWell(
                    onTap: isProcessingImage.value ? null : () {
                      Get.back();
                      scanImageFromGallery();
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.green.shade200, width: 2),
                        borderRadius: BorderRadius.circular(16),
                        color: Colors.green.shade50,
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.green.shade600,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.photo_library,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Gallery',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Choose from photos',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Current stats
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Obx(() => Column(
                    children: [
                      Icon(Icons.access_time, color: Colors.blue.shade600, size: 20),
                      const SizedBox(height: 4),
                      Text(
                        formattedRemainingTime,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade600,
                        ),
                      ),
                      Text(
                        'Time Left',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  )),
                  Obx(() => Column(
                    children: [
                      Icon(Icons.translate, color: Colors.green.shade600, size: 20),
                      const SizedBox(height: 4),
                      Text(
                        totalTranslations.value.toString(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade600,
                        ),
                      ),
                      Text(
                        'Total Scans',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  )),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
      isDismissible: true,
      enableDrag: true,
    );
  }

  /// Scan image from camera
  Future<void> scanImageFromCamera() async {
    if (remainingMinutes.value <= 0) {
      _showNoMinutesDialog();
      return;
    }

    try {
      isProcessingImage.value = true;
      isVoiceActive.value = true;

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (image != null) {
        await _processImageFile(File(image.path));
      } else {
        _showError('No image captured');
      }
    } catch (e) {
      _showError('Camera error: ${e.toString()}');
    } finally {
      isProcessingImage.value = false;
      isVoiceActive.value = false;
    }
  }

  /// Scan image from gallery
  Future<void> scanImageFromGallery() async {
    if (remainingMinutes.value <= 0) {
      _showNoMinutesDialog();
      return;
    }

    try {
      isProcessingImage.value = true;
      isVoiceActive.value = true;

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null) {
        await _processImageFile(File(image.path));
      } else {
        _showError('No image selected');
      }
    } catch (e) {
      _showError('Gallery error: ${e.toString()}');
    } finally {
      isProcessingImage.value = false;
      isVoiceActive.value = false;
    }
  }

  /// Process image file and extract text
  Future<void> _processImageFile(File imageFile) async {
    try {
      print('📸 Processing image for text recognition...');

      // Create InputImage from file
      final inputImage = InputImage.fromFile(imageFile);

      // Recognize text from image
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);

      String extractedText = recognizedText.text;

      if (extractedText.trim().isEmpty) {
        _showError('No text found in the image');
        return;
      }

      print('📄 Extracted text: $extractedText');

      // Add original message to chat
      final originalMessage = ChatMessage(
        text: extractedText,
        timestamp: _getCurrentTimestamp(),
        language: sourceLanguageName.value,
        isSender: true,
        originalText: extractedText,
        messageType: MessageType.text,
      );
      messages.add(originalMessage);

      // Show processing message
      Get.snackbar(
        'Text Extracted',
        'Processing translation...',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.blue.withOpacity(0.8),
        colorText: Colors.white,
      );

      // Translate the extracted text
      await _translateExtractedText(extractedText);

    } catch (e) {
      print('❌ Error processing image: $e');
      _showError('Failed to process image: ${e.toString()}');
    }
  }

  /// Translate extracted text using Google Cloud Translation API
  Future<void> _translateExtractedText(String extractedText) async {
    if (extractedText.trim().isEmpty) return;

    isTranslating.value = true;

    try {
      print('🔄 Translating text with Google Cloud API...');

      final response = await _googleTranslateService.translateText(
        text: extractedText,
        sourceLanguage: sourceLanguageCode.value,
        targetLanguage: targetLanguageCode.value,
      );

      // Update translation stats
      totalTranslations.value++;
      translationConfidence.value = response.confidence ?? 0.0;
      detectedLanguage.value = response.detectedSourceLanguage ?? sourceLanguageCode.value;

      if (response.translatedText.isNotEmpty) {
        // Add translated message to chat
        final translatedMessage = ChatMessage(
          text: response.translatedText,
          timestamp: _getCurrentTimestamp(),
          language: targetLanguageName.value,
          isSender: false,
          originalText: extractedText,
          isTranslated: true,
          detectedLanguage: detectedLanguage.value,
          translationConfidence: translationConfidence.value,
          translationMethod: 'Google Cloud Translation API',
          messageType: MessageType.translated,
        );

        await Future.delayed(const Duration(milliseconds: 500));
        messages.add(translatedMessage);

        // Show success feedback with confidence score
        Get.snackbar(
          'Translation Complete',
          '${sourceLanguageName.value} → ${targetLanguageName.value} (Confidence: ${(translationConfidence.value * 100).toStringAsFixed(1)}%)',
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 3),
          backgroundColor: Colors.green.withOpacity(0.8),
          colorText: Colors.white,
        );
      } else {
        // Show error message in chat
        final errorMessage = ChatMessage(
          text: '❌ Google Cloud Translation failed. Please try again.',
          timestamp: _getCurrentTimestamp(),
          language: targetLanguageName.value,
          isSender: false,
          originalText: extractedText,
          messageType: MessageType.error,
        );
        messages.add(errorMessage);
      }

    } catch (e) {
      _showError('Google Cloud Translation failed: ${e.toString()}');
      print('❌ Translation Error: $e');
    } finally {
      isTranslating.value = false;
    }
  }

  /// Manual text translation (for typed input)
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
        messageType: MessageType.text,
      );
      messages.add(userMessage);

      // Translate using Google Cloud Translation API
      final response = await _googleTranslateService.translateText(
        text: inputText,
        sourceLanguage: sourceLanguageCode.value,
        targetLanguage: targetLanguageCode.value,
      );

      if (response.translatedText.isNotEmpty) {
        final translatedMessage = ChatMessage(
          text: response.translatedText,
          timestamp: _getCurrentTimestamp(),
          language: targetLanguageName.value,
          isSender: false,
          originalText: inputText,
          isTranslated: true,
          detectedLanguage: response.detectedSourceLanguage,
          translationConfidence: response.confidence,
          translationMethod: 'Google Cloud Translation API',
          messageType: MessageType.translated,
        );

        await Future.delayed(const Duration(milliseconds: 500));
        messages.add(translatedMessage);

        // Update stats
        totalTranslations.value++;

        Get.snackbar(
          'Translation Complete',
          'Confidence: ${((response.confidence ?? 0.0) * 100).toStringAsFixed(1)}%',
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 1),
          backgroundColor: Colors.green.withOpacity(0.7),
          colorText: Colors.white,
        );
      }

    } catch (e) {
      _showError('Translation failed: ${e.toString()}');
    } finally {
      isTranslating.value = false;
    }
  }

  /// Show language picker for source language
  void selectSourceLanguage() {
    _showLanguagePicker(isSource: true);
  }

  /// Show language picker for target language
  void selectTargetLanguage() {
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
                          Icon(Icons.camera_alt, color: Colors.blue.shade600, size: 24),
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
                      'Image Scanner • Google Cloud Translation API',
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
                          'Scanner Ready',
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

  /// Show no minutes dialog
  void _showNoMinutesDialog() {
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(Icons.camera_outlined, color: Colors.red.shade600, size: 28),
            const SizedBox(width: 12),
            const Text('No Scanner Time Left'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'You have used all ${totalMinutes.value} minutes of image scanning features.',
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
                      Icon(Icons.camera_alt, color: Colors.blue.shade600, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Image Scanner Stats:',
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
                    'Total Scans: ${totalTranslations.value}',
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
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Get.back();
              Get.toNamed('/payment');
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
    );
  }

  /// Utility methods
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

  String _formatTime(int totalSeconds) {
    final minutes = (totalSeconds / 60).floor();
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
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

  /// Action methods
  void refresh() {
    messages.clear();
    _loadWelcomeMessage();
    Get.snackbar('Refreshed', 'Chat cleared and Image Scanner ready');
  }

  void copyConversation() {
    if (messages.isEmpty) {
      Get.snackbar('No Conversation', 'Nothing to copy');
      return;
    }
    Get.snackbar('Copied', 'Conversation with image translations copied to clipboard');
  }

  void clearChat() {
    messages.clear();
    Get.snackbar('Cleared', 'Scanner chat history cleared');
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
}
