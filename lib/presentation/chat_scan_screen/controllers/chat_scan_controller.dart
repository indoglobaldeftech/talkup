import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';

import '../model/chat_scan_message.dart';

class ChatScanController extends GetxController {
  // Observable variables
  final RxList<ChatScanMessage> messages = <ChatScanMessage>[].obs;
  final RxString usedTime = '00:07'.obs;
  final RxString recordingTime = '00:15'.obs;
  final RxBool isListeningSource = false.obs;
  final RxBool isListeningTarget = false.obs;

  // Language settings
  final RxString sourceLanguageName = 'English'.obs;
  final RxString sourceLanguageFlag = '🇺🇸'.obs;
  final RxString sourceLanguageCode = 'en'.obs;

  final RxString targetLanguageName = 'Hindi'.obs;
  final RxString targetLanguageFlag = '🇮🇳'.obs;
  final RxString targetLanguageCode = 'hi'.obs;

  // Timer
  Timer? _recordingTimer;
  int _recordingSeconds = 0;

  @override
  void onInit() {
    super.onInit();
    _loadSampleMessages();
  }



  void _loadSampleMessages() {
    messages.addAll([
      ChatScanMessage(
        text: 'Hey! How are you?',
        timestamp: '10:15 AM · 15 Aug 2025',
        language: 'English',
        isSender: false,
      ),
      ChatScanMessage(
        text: "I'm good! You?",
        timestamp: '10:16 AM · 15 Aug 2025',
        language: 'Hindi',
        isSender: true,
      ),
      ChatScanMessage(
        text: 'All good here. Happy Independence Day!',
        timestamp: '10:17 AM · 15 Aug 2025',
        language: 'English',
        isSender: false,
      ),
      ChatScanMessage(
        text: 'Thanks! Same to you 🇮🇳',
        timestamp: '10:18 AM · 15 Aug 2025',
        language: 'Hindi',
        isSender: true,
      ),
    ]);
  }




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
    recordingTime.value = '00:15';
  }
  String _getCurrentTimestamp() {
    final now = DateTime.now();
    final hour = now.hour > 12 ? now.hour - 12 : now.hour;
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

  void selectSourceLanguage() {
    // Show language picker dialog
    _showLanguagePicker(isSource: true);
  }

  void selectTargetLanguage() {
    // Show language picker dialog
    _showLanguagePicker(isSource: false);
  }

  void _showLanguagePicker({required bool isSource}) {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              child: Text(
                isSource ? 'Select Source Language' : 'Select Target Language',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: ListView(
                children: _getLanguageOptions(isSource),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  List<Widget> _getLanguageOptions(bool isSource) {
    final languages = [
      {'name': 'English', 'code': 'en', 'flag': '🇺🇸'},
      {'name': 'Hindi', 'code': 'hi', 'flag': '🇮🇳'},
      {'name': 'Spanish', 'code': 'es', 'flag': '🇪🇸'},
      {'name': 'French', 'code': 'fr', 'flag': '🇫🇷'},
      {'name': 'German', 'code': 'de', 'flag': '🇩🇪'},
      {'name': 'Chinese', 'code': 'zh', 'flag': '🇨🇳'},
      {'name': 'Japanese', 'code': 'ja', 'flag': '🇯🇵'},
      {'name': 'Korean', 'code': 'ko', 'flag': '🇰🇷'},
    ];

    return languages.map((lang) {
      return ListTile(
        leading: Text(lang['flag']!, style: const TextStyle(fontSize: 24)),
        title: Text(lang['name']!),
        onTap: () {
          if (isSource) {
            sourceLanguageName.value = lang['name']!;
            sourceLanguageFlag.value = lang['flag']!;
            sourceLanguageCode.value = lang['code']!;
          } else {
            targetLanguageName.value = lang['name']!;
            targetLanguageFlag.value = lang['flag']!;
            targetLanguageCode.value = lang['code']!;
          }
          Get.back();
        },
      );
    }).toList();
  }

  void openNotifications() {
    Get.toNamed('/notifications');
  }

  void refresh() {
    // Implement refresh functionality
  }

  void copyConversation() {
    // Implement copy functionality
  }

  void clearChat() {
    messages.clear();
  }

  @override
  void onClose() {
    _recordingTimer?.cancel();
    super.onClose();
  }
}
