// lib/controllers/chat_scan_controller.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:async';
import 'dart:io';

import '../../../app_export.dart';
import '../../../api_service/api_controller.dart';
import '../../../core/constants/constants.dart';
import '../../../core/utils/pref_utils.dart';
import '../../../widgets/custom_image_view.dart';
import '../../auth_screen/services/firebase_auth_service.dart';
import '../../chat_screen/model/chat_message.dart';
import '../../chat_screen/services/google_translate_service.dart';
import '../../dashboard_screen/controllers/drawer_controller.dart';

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

  final DrawerCustomController _drawerCustomController = Get.find<DrawerCustomController>();
  final ApiController _apiController = Get.find<ApiController>();
  final PrefUtils prefs = Get.find<PrefUtils>();

  @override
  void onInit() {
    super.onInit();
    _initializeServices();
    _loadWelcomeMessage();
    // Set up usage tracking first with initial values
    _setupUsageTracking();
    // Load the counter from API when the screen initializes
    getTotalCounter();
  }

  @override
  void onClose() {
    _textRecognizer.close();
    _cumulativeUsageTimer?.cancel();
    super.onClose();
  }

  Future<void> _initializeServices() async {
    try {
      // Initialize Google Cloud Translation API Service
      _googleTranslateService = GoogleTranslateService(apiKey: GOOGLE_TRANSLATE_API_KEY);
      _authService = Get.find<FirebaseAuthService>();

      await _requestPermissions();
      await _testGoogleTranslateConnection();
    } catch (e) {
      print('❌ Error initializing services: $e');
      _showError('Failed to initialize services: ${e.toString()}');
    }
  }

  Future<void> _requestPermissions() async {
    try {
      final cameraStatus = await Permission.camera.request();
      final storageStatus = await Permission.storage.request();
      if (cameraStatus != PermissionStatus.granted && storageStatus != PermissionStatus.granted) {
        Get.snackbar(
          'Permission Required',
          'Camera and Storage permission is required for image scanning',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade200,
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
        // Only update remaining minutes if this is for time-based usage, not scan counter
        // For scan counter, we should not modify remainingMinutes based on time
        // This timer is for voice usage tracking, but we shouldn't affect scan counter here
      }
    });
  }

  /// Test Google Cloud Translation API connection
  Future<void> _testGoogleTranslateConnection() async {
    try {
      print('🔄 Testing Google Translate API connection...');

      final response = await _googleTranslateService.translateText(
        text: 'Hello Scanner',
        targetLanguage: 'es',
        sourceLanguage: 'en',
      );
      print('✅ Google Translate API Test: ${response.translatedText}');
     /* Get.snackbar(
        'Google Cloud Translation API',
        'Image Scanner ready! API connected successfully.',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
      );*/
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

  /// FIXED: Scan image from camera
  Future<void> scanImageFromCamera() async {
    try {
      print('📸 Starting camera scan...');
      isProcessingImage.value = true;
      isVoiceActive.value = true;

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,  // Slightly better quality
        maxWidth: 1024,    // Limit size for better performance
        maxHeight: 1024,
      );

      if (image != null) {
        print('📸 Image captured: ${image.path}');
        await _processImageFile(File(image.path));
      } else {
        print('❌ No image captured');
        _showError('No image captured from camera');
      }
    } catch (e) {
      print('❌ Camera error: $e');
      _showError('Camera error: ${e.toString()}');
    } finally {
      isProcessingImage.value = false;
      isVoiceActive.value = false;
    }
  }

  /// FIXED: Scan image from gallery
  Future<void> scanImageFromGallery() async {


    try {
      print('📸 Starting gallery scan...');
      isProcessingImage.value = true;
      isVoiceActive.value = true;

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,  // Slightly better quality
        maxWidth: 1024,    // Limit size for better performance
        maxHeight: 1024,
      );

      if (image != null) {
        print('📸 Image selected from gallery: ${image.path}');
        await _processImageFile(File(image.path));
      } else {
        print('❌ No image selected');
        _showError('No image selected from gallery');
      }
    } catch (e) {
      print('❌ Gallery error: $e');
      _showError('Gallery error: ${e.toString()}');
    } finally {
      isProcessingImage.value = false;
      isVoiceActive.value = false;
    }
  }

  /// FIXED: Process image file and extract text
  Future<void> _processImageFile(File imageFile) async {
    try {
      print('📸 Processing image for text recognition...');
      print('📸 Image path: ${imageFile.path}');
      print('📸 Image exists: ${await imageFile.exists()}');

      // Verify image file exists
      if (!await imageFile.exists()) {
        _showError('Image file not found');
        return;
      }

      // Create InputImage from file
      final inputImage = InputImage.fromFile(imageFile);
      print('📸 InputImage created successfully');

      // Show processing feedback
      /*Get.snackbar(
        'Processing Image',
        'Extracting text from image...',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.orange.withOpacity(0.8),
        colorText: Colors.white,
      );*/

      // Recognize text from image
      final RecognizedText recognizedTextResult = await _textRecognizer.processImage(inputImage);

      String extractedText = recognizedTextResult.text.trim();
      print('📄 Extracted text length: ${extractedText.length}');
      print('📄 Extracted text: $extractedText');

      if (extractedText.isEmpty) {
        _showError('No text found in the image. Please try with an image containing clear text.');
        return;
      }

      // Store recognized text
      recognizedText.value = extractedText;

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
      print('📄 Added original message to chat');

      // Translate the extracted text
      await _translateExtractedText(extractedText);

    } catch (e) {
      print('❌ Error processing image: $e');
      _showError('Failed to process image: ${e.toString()}');
    }
  }

  /// FIXED: Translate extracted text using Google Cloud Translation API
  Future<void> _translateExtractedText(String extractedText) async {
    if (extractedText.trim().isEmpty) {
      _showError('No text to translate');
      return;
    }

    print('🔄 Starting translation...');
    print('🔄 Source: ${sourceLanguageCode.value} (${sourceLanguageName.value})');
    print('🔄 Target: ${targetLanguageCode.value} (${targetLanguageName.value})');
    print('🔄 Text to translate: ${extractedText.substring(0, extractedText.length > 100 ? 100 : extractedText.length)}...');

    isTranslating.value = true;

    try {
      // Show translation progress
      final response = await _googleTranslateService.translateText(
        text: extractedText,
        sourceLanguage: sourceLanguageCode.value,
        targetLanguage: targetLanguageCode.value,
      );

      print('✅ Translation response received');
      print('✅ Translated text: ${response.translatedText}');
      print('✅ Confidence: ${response.confidence}');
      print('✅ Detected language: ${response.detectedSourceLanguage}');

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

        // Small delay for better UX
        await Future.delayed(const Duration(milliseconds: 500));
        messages.add(translatedMessage);

        // Call counter_minus.php API to reduce the counter after successful scan
        await callCounterMinus();

        // Show success feedback with confidence score
        Get.snackbar(
          'Translation Complete! ✅',
          '${sourceLanguageName.value} → ${targetLanguageName.value}\nConfidence: ${(translationConfidence.value * 100).toStringAsFixed(1)}%',
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 4),
          backgroundColor: Colors.green.withOpacity(0.9),
          colorText: Colors.white,
        );
      } else {
        print('❌ Empty translation response');

        // Show error message in chat
        final errorMessage = ChatMessage(
          text: '❌ Translation failed. The Google Cloud API returned an empty response. Please try again.',
          timestamp: _getCurrentTimestamp(),
          language: targetLanguageName.value,
          isSender: false,
          originalText: extractedText,
          messageType: MessageType.error,
        );
        messages.add(errorMessage);

        _showError('Translation returned empty result');
        
        // Even if translation failed, we still reduce the counter for the successful image scan
        await callCounterMinus();
      }

    } catch (e) {
      print('❌ Translation Error: $e');

      // Show error message in chat
      final errorMessage = ChatMessage(
        text: '❌ Google Cloud Translation failed: ${e.toString()}\nPlease check your internet connection and API key.',
        timestamp: _getCurrentTimestamp(),
        language: targetLanguageName.value,
        isSender: false,
        originalText: extractedText,
        messageType: MessageType.error,
      );
      messages.add(errorMessage);

      _showError('Google Cloud Translation failed: ${e.toString()}');
      
      // Even if translation failed completely, we still reduce the counter for the successful image scan
      await callCounterMinus();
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
      duration: const Duration(seconds: 4),
    );
  }

  /// Action methods
  @override
  void refresh() {
    messages.clear();
    _loadWelcomeMessage();
    Get.snackbar('Refreshed', 'Chat cleared and Image Scanner ready');
  }

  void moveToScanScreen(int index){
    _drawerCustomController.selectedIndex.value = index;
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
    Get.snackbar('Cleared', 'Scanner chat history cleared');
  }




  void moveTOAddMinutes(){
    _drawerCustomController.selectedIndex.value = 2;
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

  /// Format conversation messages for sharing
  String _formatConversationForSharing() {
    final StringBuffer buffer = StringBuffer();

    // Add header
    buffer.writeln('📸 TalkUp Image Scanner Conversation');
    buffer.writeln('🌐 Powered by Google Cloud Translation API');
    buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    buffer.writeln();

    // Add conversation stats
    buffer.writeln('📊 CONVERSATION STATS:');
    buffer.writeln('• Total Scans: ${totalTranslations.value}');
    buffer.writeln('• Languages: ${sourceLanguageName.value} → ${targetLanguageName.value}');
    if (translationConfidence.value > 0) {
      buffer.writeln('• Avg Confidence: ${(translationConfidence.value * 100).toStringAsFixed(1)}%');
    }
    buffer.writeln('• Scan Time: ${usedTime.value}');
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
      buffer.writeln('📄 SCAN ${i + 1}:');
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
      Get.snackbar('No Scan Results', 'No scan results to share');
      return;
    }

    final StringBuffer buffer = StringBuffer();
    buffer.writeln('📸 TalkUp Image Scanner Result');
    buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    buffer.writeln();

    buffer.writeln('🔍 SCANNED TEXT (${latestOriginal.language}):');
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

    await _shareText(buffer.toString(), 'TalkUp Image Scanner Result');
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

    buffer.writeln('📸 TalkUp Image Scanner Summary');
    buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    buffer.writeln();

    buffer.writeln('📊 SCAN SESSION RESULTS:');
    buffer.writeln('• Total Scans: ${totalTranslations.value}');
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
    buffer.writeln('• ✅ AI Translation (Google Cloud API)');
    buffer.writeln('• ✅ Multi-language Support');
    buffer.writeln('• ✅ Real-time Processing');

    buffer.writeln();
    buffer.writeln('🚀 Experience the power of AI translation!');
    buffer.writeln('📱 Download TalkUp for instant image & voice translation');

    await _shareText(buffer.toString(), 'TalkUp Scanner Session Summary');
  }

  /// Quick share method for single button
  Future<void> quickShare() async {
    if (messages.isEmpty) {
      Get.snackbar('No Content to Share', 'Scan some images first!');
      return;
    }

    final conversationText = _formatConversationForSharing();
    await _shareText(conversationText, 'TalkUp Image Scanner Conversation');
  }


  String get formattedRemainingTime {
    // For scan counter, just return the raw count
    final counter = remainingMinutes.value;
    return '${counter}';
  }

  /// Get total counter from API
  Future<void> getTotalCounter() async {
    try {
      // Get user ID from shared preferences
      String? userIdString = await prefs.getString('user_id');
      
      if (userIdString != null && userIdString.isNotEmpty) {
        int userId = int.parse(userIdString);
        
        // Call the API to get total counter
        if (kDebugMode) {
          print('REQUEST: Calling get_total_counter.php API for user ID: $userId');
          print('REQUEST BODY: {"user_id": $userId}');
        }
        
        final response = await _apiController.getTotalCounter(userId: userId);
        
        if (kDebugMode) {
          print('RESPONSE: get_total_counter.php API response for user ID $userId: $response');
        }
        
        if (response != null) {
          // Extract the counter value from the response
          // The API response might have different structures, so we'll check multiple possibilities
          int counterValue = 0;
          
          if (response['status'] == true && response['data'] != null) {
            // Standard response format
            counterValue = response['data']['counter']?.toInt() ?? 
                          response['data']['total_counter']?.toInt() ?? 
                          response['data']['minutes']?.toInt() ?? 0;
          } else if (response['counter'] != null) {
            // Direct counter in response
            counterValue = response['counter']?.toInt() ?? 0;
          } else if (response['total_counter'] != null) {
            // Direct total_counter in response
            counterValue = response['total_counter']?.toInt() ?? 0;
          } else {
            // Try to get counter value directly if it's a simple response
            counterValue = response['counter']?.toInt() ?? 0;
          }
          
          // Update the counter display
          _updateCounterDisplay(counterValue);
        } else {
          print('❌ Error getting counter: ${response != null ? response['message'] : 'Unknown error'}');
        }
      } else {
        print('❌ User ID not found in preferences');
      }
    } catch (e) {
      print('❌ Error in getTotalCounter: $e');
    }
  }

  /// Update the counter display
  void _updateCounterDisplay(int counterValue) {
    // Update the counter text in the UI
    // The API returns the counter value, which we'll use as minutes for display
    totalMinutes.value = counterValue;
    remainingMinutes.value = counterValue;
  }
  
  /// Call counter_minus.php API to reduce the counter after image scan
  Future<void> callCounterMinus() async {
    try {
      // Get user ID from shared preferences
      String? userIdString = await prefs.getString('user_id');
      
      if (userIdString != null && userIdString.isNotEmpty) {
        int userId = int.parse(userIdString);
        
        // Get the current counter value and reduce by 1 for the API call
        int currentCounter = remainingMinutes.value;
        int counterToReduce = 1; // Always reduce by 1 for each action
        
        if (kDebugMode) {
          print('REQUEST: Calling counter_minus.php API for user ID: $userId, counter: $counterToReduce');
          print('REQUEST BODY: {"user_id": $userId, "counter": $counterToReduce}');
        }
        
        // Call the counter minus API to reduce by 1
        final response = await _apiController.counterMinus(userId: userId, counter: counterToReduce);
        
        if (kDebugMode) {
          print('RESPONSE: counter_minus.php API response: $response');
        }
        
        if (response != null) {
          // Handle the response - if it has a new counter value, update the display
          int newCounterValue = 0;
          
          if (response['status'] == true && response['data'] != null) {
            // Standard response format - get the updated counter value from the response
            newCounterValue = response['data']['counter']?.toInt() ?? 
                              response['data']['total_counter']?.toInt() ?? 
                              response['data']['minutes']?.toInt() ?? currentCounter - 1;
          } else if (response['counter'] != null) {
            // Direct counter in response
            newCounterValue = response['counter']?.toInt() ?? currentCounter - 1;
          } else if (response['total_counter'] != null) {
            // Direct total_counter in response
            newCounterValue = response['total_counter']?.toInt() ?? currentCounter - 1;
          } else {
            // If no counter in response, just reduce by 1 from current value
            newCounterValue = currentCounter - 1;
          }
          
          // Update the counter display with the new value
          _updateCounterDisplay(newCounterValue);
          
          if (kDebugMode) {
            print('Counter updated to: $newCounterValue');
          }
        } else {
          print('❌ Error calling counter_minus API: ${response != null ? response['message'] : 'Unknown error'}');
          // Even if API call fails, we reduce the local counter by 1
          int newCounterValue = currentCounter - 1;
          _updateCounterDisplay(newCounterValue);
          if (kDebugMode) {
            print('Local counter updated to: $newCounterValue after API failure');
          }
        }
      } else {
        print('❌ User ID not found in preferences');
      }
    } catch (e) {
      print('❌ Error in callCounterMinus: $e');
    }
  }

  // Add a flag to track if dialog is open
  bool _isDialogOpen = false;

  // Method to show no counter dialog
  void showNoCounterDialog() {
    if (_isDialogOpen) return; // Prevent multiple dialogs
    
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
                'oops... you do you have counter',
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

                  // Navigate to the counter payment screen (payment gateway)
                  Get.toNamed('/counter_payment');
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
                  'Buy counter',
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
                  'Get 12 free counter',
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

  /// Add free minutes to the user's account
  Future<void> _addFreeMinutes() async {
    try {
      Get.back(); // Close the dialog
      _isDialogOpen = false;
      
      String? userId = await prefs.getString('user_id');
      if (userId == null || userId.isEmpty) {
        _showError('User not authenticated');
        return;
      }

      var response = await _apiController.addFreeCounter(userId: userId, counter: "12");

      if (response != null && response['status'] == true) {
        // Refresh the counter by calling getTotalCounter
        await getTotalCounter();
        
        Get.snackbar(
          'Success',
          '12 free counters added!',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        _showError('Failed to add free counters: ${response != null ? response['message'] : 'Unknown error'}');
      }
    } catch (e) {
      _showError('Error adding free counters: ${e.toString()}');
    }
  }
}
