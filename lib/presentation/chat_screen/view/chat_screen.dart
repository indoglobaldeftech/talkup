// lib/screens/chat_screen.dart
import 'package:talkup/app_export.dart';
import 'package:talkup/widgets/custom_image_view.dart';
import '../../../widgets/chat_bubble.dart';
import '../controllers/chat_controller.dart';

class ChatScreen extends GetWidget<ChatController> {
  const ChatScreen({super.key});

  static final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildUsageHeader(),
        _buildChatArea(),
        _buildBottomControlPanel(),
      ],
    );
  }

  Widget _buildUsageHeader() {
    return Container(
      height: 45,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Time section
          Row(
            children: [
              const Icon(Icons.access_time, size: 20, color: blueColorDark),
              const SizedBox(width: 8),
              Obx(() => Text(
                    '${_formatApiTimeForDisplay(controller.remainingMinutes.value)} ',
                    style: const TextStyle(
                      fontSize: 16,
                      color: blueColorDark,
                    ),
                  )),
              Obx(() => _buildAddTalkTimeButton(
                    _isTimeZero()
                        ? () => controller.moveTOAddMinutes()
                        : null,
                    _isTimeZero(),
                  )),
            ],
          ),
          // Action icons
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildActionIcon(
                ImageConstant.imStar,
                () => controller.shareConversation(),
              ),
              _buildActionIcon(
                ImageConstant.imshare_new,
                () => controller.shareConversation(),
              ),
              // Replace _buildActionIcon for three dot with PopupMenuButton directly
              PopupMenuButton<int>(
                color: whiteColor,
                icon: Image.asset(
                  ImageConstant.imMore,
                  height: 18,
                ),
                offset: const Offset(0, 40),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.0),
                  side: const BorderSide(color: Colors.black12),
                ),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 1,
                    child: Row(
                      children: [
                        Icon(Icons.image_search, color: Colors.black),
                        SizedBox(width: 5),
                        Text('Scan Image'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 2,
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, color: Colors.black),
                        SizedBox(width: 5),
                        Text('Clear Chat'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 3,
                    child: Row(
                      children: [
                        Icon(Icons.copy, color: Colors.black),
                        SizedBox(width: 5),
                        Text('Copy Chat'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 4,
                    child: Row(
                      children: [
                        Icon(Icons.share_sharp, color: Colors.black),
                        SizedBox(width: 5),
                        Text('Share'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 5,
                    child: Row(
                      children: [
                        Icon(Icons.reviews_outlined, color: Colors.black),
                        SizedBox(width: 5),
                        Text('Review'),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) {
                  switch (value) {
                    case 1:
                      controller.moveToScanScreen();
                      // Add your scan image logic here
                      break;
                    case 2:
                      controller.clearChat();
                      // Add your clear chat logic here
                      break;
                    case 3:
                      controller.copyConversation();
                      // Add your copy chat logic here
                      break;
                    case 4:
                      controller.shareConversation();
                      // Add your new chat logic here
                      break;
                    case 5:
                      controller.reviewScreen();
                      // Add your new chat logic here
                      break;
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

/*  Widget _buildUsageHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 12),
      color: Colors.white,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isSmallScreen = constraints.maxWidth < 400;
          return Wrap(
            spacing: isSmallScreen ? 8 : 16,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Time section
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.access_time, size: 20, color: blueColorDark),
                  const SizedBox(width: 8),
                  Obx(() => Text(
                    '${controller.usedTime.value} ',
                    style: const TextStyle(
                      fontSize: 16,
                      color: blueColorDark,
                    ),
                  )),
                ],
              ),
              _buildActionIcon(
                ImageConstant.imAddPlus,
                    () => controller.moveTOAddMinutes(),
                height: 18
              ),

              _buildActionIcon(
                  ImageConstant.imStar,
                      () => {
                  },
                  height: 18
              ),
              // Action icons
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildActionIcon(
                    ImageConstant.imStar,
                        () => controller.shareConversation(),
                  ),
                  _buildActionIcon(
                    ImageConstant.imShare,
                        () => controller.shareConversation(),
                  ),
                  _buildActionIcon(
                    ImageConstant.imCopy,
                        () => controller.copyConversation(),
                  ),
                  _buildActionIcon(
                    ImageConstant.imDelete,
                        () => controller.clearChat(),
                  ),
                  _buildActionIcon(
                    ImageConstant.imSan,
                        () => controller.moveToScanScreen(),
                    height: 17,
                  ),
                ],
              ),

              // Minutes button
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: blackColor, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomImageView(
                      imagePath: ImageConstant.imAddMinutes,
                      color: blackColor,
                      height: 15,
                    ),
                    const SizedBox(width: 6),
                    Obx(() => Text(
                      '${controller.remainingMinutes.value} Min.',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.grey,
                      ),
                    )),

                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }*/

  Widget _buildActionIcon(String imagePath, VoidCallback? onTap,
      {double height = 24, bool isEnabled = true}) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
        ),
        child: CustomImageView(
          imagePath: imagePath,
          height: height,
          color: isEnabled ? blueColorDark : Colors.grey,
        ),
      ),
    );
  }

  Widget _buildAddTalkTimeButton(VoidCallback? onTap, bool isEnabled) {
    return GestureDetector(
      onTap: isEnabled ? () => controller.showNoMinutesDialog() : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isEnabled ? const Color(0xFF01B0F1) : const Color(0xFFC5D9F2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add, color: Colors.white, size: 16),
            SizedBox(width: 4),
            Text(
              'Add talk time',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatApiTimeForDisplay(int minutes) {
    // Use the stored API time string to get the MM:SS format
    // The controller stores the original API time string in HH:MM:SS format
    String timeString = controller.remainingTimeFromApi.value;
    List<String> parts = timeString.split(':');
    if (parts.length >= 3) {
      // Return MM:SS format
      return "${parts[1]}:${parts[2]}";
    }
    // Fallback to minutes if format is invalid
    return "${minutes.toString().padLeft(2, '0')}:00";
  }

  bool _isTimeZero() {
    // Check if the remaining time from API is zero (00:00:00)
    String timeString = controller.remainingTimeFromApi.value;
    List<String> parts = timeString.split(':');
    if (parts.length >= 3) {
      int hours = int.tryParse(parts[0]) ?? 0;
      int minutes = int.tryParse(parts[1]) ?? 0;
      int seconds = int.tryParse(parts[2]) ?? 0;
      return hours == 0 && minutes == 0 && seconds == 0;
    }
    // Fallback to checking remaining minutes if format is invalid
    return controller.remainingMinutes.value <= 0;
  }

  /*Widget _buildChatArea() {
    return Expanded(
      child: Container(
        color: Colors.grey.shade200,
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Obx(() {
          if (controller.messages.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.chat_bubble_outline,
                    size: 80,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Start a conversation',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap a microphone to begin translating',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemCount: controller.messages.length,
            itemBuilder: (context, index) {
              final message = controller.messages[index];
              return ChatBubble(
                message: message.text,
                timestamp: message.timestamp,
                language: message.language,
                isSender: message.isSender,
              );
            },
          );
        }),
      ),
    );
  }*/

  Widget _buildChatArea() {
    return Expanded(
      child: Container(
        color: Colors.grey.shade200,
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Obx(() {
          // Auto-scroll to bottom when messages update
          if (controller.messages.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _scrollToBottom();
            });
          }

          if (controller.messages.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomImageView(
                    width: 30,
                    imagePath: ImageConstant.imStartMic,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Start Talking',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemCount: controller.messages.length,
            itemBuilder: (context, index) {
              final message = controller.messages[index];
              return ChatBubble(
                message: message.text,
                timestamp: message.timestamp,
                language: message.language,
                isSender: message.isSender,
                onReplay: () => controller.speakTranslation(
                    message.text,
                    message.isSender
                        ? controller.sourceLanguageCode.value
                        : controller.targetLanguageCode.value),
                isTranslated: message.isTranslated,
                recordingDuration: message.recordingDuration,
              );
            },
          );
        }),
      ),
    );
  }

  // Method to scroll to bottom of chat
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  Widget _buildBottomControlPanel() {
    return Container(
      padding: const EdgeInsets.only(left: 10, right: 10, bottom: 50, top: 1),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Recognition status
          _buildRecognitionStatus(),

          SizedBox(height: 16),

          // Microphone Controls
          _buildMicrophoneControls(),

          const SizedBox(height: 20),

          // Language Selection
          newLanguageUi(),
        ],
      ),
    );
  }

  Widget _buildRecognitionStatus() {
    return Obx(() {
      if (controller.isDeductingTime.value) {
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(Colors.blue.shade600),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Processing time deduction...',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.blue.shade700,
                  ),
                ),
              ),
            ],
          ),
        );
      }
      
      if (controller.isTranslating.value) {
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            // color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
            // border: Border.all(color: Colors.blue.shade200),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(Colors.blue.shade600),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Translating...',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.blue.shade700,
                      ),
                    ),
                    if (controller.recognizedText.value.isNotEmpty)
                      Text(
                        controller.recognizedText.value,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue.shade600,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      }

      if (controller.recognizedText.value.isNotEmpty) {
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.green.shade200),
          ),
          child: Row(
            children: [
              Icon(Icons.mic, color: Colors.green.shade600, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  controller.recognizedText.value,
                  style: TextStyle(
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return const SizedBox.shrink();
    });
  }

  // Update your ChatScreen microphone controls
  Widget _buildMicrophoneControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Left Microphone (Source Language) - TOGGLE BUTTON
        Obx(() => GestureDetector(
              onTap: () => controller.toggleVoiceRecording(isSource: true),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 70,
                height: 70,
                margin: const EdgeInsets.only(left: 20),
                decoration: BoxDecoration(
                  color: controller.isListeningSource.value
                      ? Colors.red.shade400
                      : const Color(0xffd4e4ff),
                  shape: BoxShape.circle,
                  boxShadow: controller.isListeningSource.value
                      ? [
                          BoxShadow(
                            color: Colors.red.withOpacity(0.3),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      controller.isListeningSource.value
                          ? Icons.stop
                          : Icons.mic_none_outlined,
                      size: 30,
                      color: controller.isListeningSource.value
                          ? Colors.white
                          : blackColor,
                    ),
                    if (controller.isListeningSource.value)
                      Positioned(
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'TAP STOP',
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              color: Colors.red.shade400,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            )),
        // Timer Display
        const Spacer(),
/*
       Column(
          children: [
            ElevatedButton(
              onPressed: () {
                controller.showNoMinutesDialog();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF01B0F1), // #01B0F1
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                elevation: 0,
              ),
              child: const Text(
                "+ Talk Time",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center, // center horizontally
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Obx(() => Text(
                    "${controller.recordingTime.value} mnts",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "No translation time available \nAdd talk time",
                    textAlign: TextAlign.center,     // ensure center text
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF585858),   // <-- New color
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
*/

        /*Column(
            children: [
              CustomImageView(
                imagePath: ImageConstant.imWatch,
                height: 24,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Obx(() => Text(
                  controller.recordingTime.value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                )),
              ),
            ],
          ),*/
        const Spacer(),
        // Right Microphone (Target Language) - TOGGLE BUTTON
        Obx(() => GestureDetector(
              onTap: () => controller.toggleVoiceRecording(isSource: false),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 70,
                height: 70,
                margin: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: controller.isListeningTarget.value
                      ? Colors.red.shade400
                      : Colors.red.shade400,
                  shape: BoxShape.circle,
                  boxShadow: controller.isListeningTarget.value
                      ? [
                          BoxShadow(
                            color: Colors.red.withOpacity(0.3),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      controller.isListeningTarget.value
                          ? Icons.stop
                          : Icons.mic,
                      size: 30,
                      color: Colors.white,
                    ),
                    if (controller.isListeningTarget.value)
                      Positioned(
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'TAP STOP',
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              color: Colors.red.shade400,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget newLanguageUi() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          // Source Language
          Expanded(
            child: GestureDetector(
              onTap: () => controller.selectSourceLanguage(),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Obx(() => Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.blue.shade200, width: 2),
                          ),
                          child: Center(
                            child: Text(
                              controller.sourceLanguageFlag.value,
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        )),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(() => Text(
                                controller.sourceLanguageName.value,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                                overflow: TextOverflow.ellipsis,
                              )),
                          const SizedBox(height: 2),
                          Text(
                            'Source',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.keyboard_arrow_down,
                        color: Colors.blue.shade400, size: 20),
                  ],
                ),
              ),
            ),
          ),

          // Language Swap Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: GestureDetector(
              onTap: () {
                // Swap languages
                String tempCode = controller.sourceLanguageCode.value;
                String tempName = controller.sourceLanguageName.value;
                String tempFlag = controller.sourceLanguageFlag.value;

                controller.sourceLanguageCode.value =
                    controller.targetLanguageCode.value;
                controller.sourceLanguageName.value =
                    controller.targetLanguageName.value;
                controller.sourceLanguageFlag.value =
                    controller.targetLanguageFlag.value;

                controller.targetLanguageCode.value = tempCode;
                controller.targetLanguageName.value = tempName;
                controller.targetLanguageFlag.value = tempFlag;

                // Show feedback
                Get.snackbar(
                  'Languages Swapped',
                  '${controller.sourceLanguageName.value} ↔ ${controller.targetLanguageName.value}',
                  snackPosition: SnackPosition.TOP,
                  duration: const Duration(seconds: 1),
                  backgroundColor: Colors.blue.withOpacity(0.8),
                  colorText: Colors.white,
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.shade600,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.swap_horiz,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ),

          // Target Language
          Expanded(
            child: GestureDetector(
              onTap: () => controller.selectTargetLanguage(),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(Icons.keyboard_arrow_down,
                        color: Colors.green.shade400, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Obx(() => Text(
                                controller.targetLanguageName.value,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.right,
                              )),
                          const SizedBox(height: 2),
                          Text(
                            'Target',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Obx(() => Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.green.shade200, width: 2),
                          ),
                          child: Center(
                            child: Text(
                              controller.targetLanguageFlag.value,
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        )),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSelection() {
    return Row(
      children: [
        // Source Language
        Expanded(
          child: GestureDetector(
            onTap: () => controller.selectSourceLanguage(),
            child: Container(
              padding: const EdgeInsets.only(left: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Obx(() => Text(
                        controller.sourceLanguageFlag.value,
                        style: const TextStyle(fontSize: 16),
                      )),
                  const Icon(Icons.arrow_drop_down_outlined),
                  Obx(() => Text(
                        controller.sourceLanguageName.value,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      )),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 20),
        // Target Language
        Expanded(
          child: GestureDetector(
            onTap: () => controller.selectTargetLanguage(),
            child: Container(
              padding: const EdgeInsets.only(right: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Obx(() => Text(
                        controller.targetLanguageFlag.value,
                        style: const TextStyle(fontSize: 16),
                      )),
                  Icon(Icons.arrow_drop_down_outlined),
                  Obx(() => Text(
                        controller.targetLanguageName.value,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      )),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
