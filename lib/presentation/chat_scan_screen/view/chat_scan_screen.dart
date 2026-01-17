import 'package:talkup/app_export.dart';
import 'package:talkup/widgets/custom_image_view.dart';
import '../../../widgets/chat_bubble.dart';
import '../controllers/chat_scan_controller.dart';

class ChatScanScreen extends GetWidget<ChatScanController> {
  const ChatScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildUsageHeader(),
        _buildChatArea(),
        //_buildBottomControlPanel(),
        _buildNewBottomControl()
      ],
    );
  }

  Widget _buildUsageHeader() {
    return Container(
      height: 45,
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 5),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Action icons
          const SizedBox(width: 10),
          Row(
            children: [
              CustomImageView(
                width: 25,
                height: 25,
                imagePath: ImageConstant.imScanner,
              ),
              const SizedBox(
                width: 10,
              ),
              Obx(() => Text(
                controller.formattedRemainingTime,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              )),
              // const Icon(Icons.add)
              const SizedBox(width: 12),
              Obx(() {
                bool isCounterZero = controller.remainingMinutes.value <= 0;
                return GestureDetector(
                  onTap: isCounterZero ? () {
                    controller.showNoCounterDialog();
                  } : null, // Disable tap when counter > 0
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isCounterZero ? const Color(0xFF01B0F1) : const Color(0xFFC5D9F2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      '+ Add counter',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
          const Spacer(),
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
                icon: Image.asset(
                  ImageConstant.imMore,
                  height: 18,
                  width: 18,
                ),
                offset: const Offset(0, 40),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.0),
                  side: const BorderSide(color: Colors.black12),
                ),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 1,
                    child: Row(
                      children: [
                        Icon(Icons.image_search, color: Colors.black),
                        SizedBox(width: 5),
                        Text('Talk Now'),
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
                        Icon(Icons.chat_bubble_outline, color: Colors.black),
                        SizedBox(width: 5),
                        Text('New Chat'),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) {
                  switch (value) {
                    case 1:
                      controller.moveToScanScreen(0);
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
                      controller.clearChat();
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

  Widget _buildActionIcon(String imagePath, VoidCallback onTap,
      {double height = 24}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
        ),
        child: CustomImageView(
          imagePath: imagePath,
          height: height,
          color: blueColorDark,
        ),
      ),
    );
  }

  Widget _buildChatArea() {
    return Expanded(
      child: Container(
        color: Colors.grey.shade200,
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Obx(() => ListView.builder(
          reverse: true, // Show latest messages at bottom
          padding: const EdgeInsets.symmetric(horizontal: 8),
          itemCount: controller.messages.length,
          itemBuilder: (context, index) {
            final message =
            controller.messages[controller.messages.length - 1 - index];
            return ChatBubble(
              message: message.text,
              timestamp: message.timestamp,
              language: message.language,
              isSender: message.isSender,
              isTranslated: message.isTranslated,
            );
          },
        )),
      ),
    );
  }

  Widget _buildBottomControlPanel() {
    return Container(
      padding: const EdgeInsets.only(left: 10, right: 10, bottom: 10, top: 10),
      color: Colors.white,
      child: Column(
        children: [
          // Scanner Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Left Scanner (Camera)
              Obx(() => GestureDetector(
                onTap: controller.isProcessingImage.value ||
                        controller.formattedRemainingTime.isEmpty ||
                        int.tryParse(controller.formattedRemainingTime) == 0
                    ? () {
                        if (!controller.isProcessingImage.value &&
                            (controller.formattedRemainingTime.isEmpty ||
                                int.tryParse(controller.formattedRemainingTime) == 0)) {
                          controller.showNoCounterDialog();
                        }
                      }
                    : () => controller.showImagePickerBottomSheet(),
                child: Container(
                  width: 60,
                  height: 60,
                  margin: const EdgeInsets.only(left: 20),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: controller.isProcessingImage.value
                        ? Colors.grey.shade300
                        : (controller.formattedRemainingTime.isEmpty ||
                                int.tryParse(controller.formattedRemainingTime) == 0)
                            ? Colors.grey.shade300
                            : const Color(0xffd4e4ff),
                    shape: BoxShape.circle,
                  ),
                  child: controller.isProcessingImage.value
                      ? const CircularProgressIndicator(strokeWidth: 2)
                      : (controller.formattedRemainingTime.isEmpty ||
                              int.tryParse(controller.formattedRemainingTime) == 0)
                          ? CustomImageView(
                      imagePath: ImageConstant.imScanner,
                      color: Colors.grey.shade500,
                    )
                          : CustomImageView(
                      imagePath: ImageConstant.imScanner,
                    ),
                ),
              )),

              // Timer Display
              const Spacer(),
              Column(
                children: [
                  CustomImageView(
                    imagePath: ImageConstant.imWatch,
                    height: 24,
                  ),
                  const SizedBox(height: 5),
                  Obx(() => Text(
                    controller.recordingTime.value.isEmpty
                        ? '00:00'
                        : controller.recordingTime.value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  )),
                ],
              ),
              const Spacer(),

              // Right Scanner (Gallery)
              Obx(() => GestureDetector(
                onTap: controller.isProcessingImage.value ||
                        controller.formattedRemainingTime.isEmpty ||
                        int.tryParse(controller.formattedRemainingTime) == 0
                    ? () {
                        if (!controller.isProcessingImage.value &&
                            (controller.formattedRemainingTime.isEmpty ||
                                int.tryParse(controller.formattedRemainingTime) == 0)) {
                          controller.showNoCounterDialog();
                        }
                      }
                    : () => controller.showImagePickerBottomSheet(),
                child: Container(
                  width: 60,
                  height: 60,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: controller.isProcessingImage.value
                        ? Colors.grey.shade300
                        : (controller.formattedRemainingTime.isEmpty ||
                                int.tryParse(controller.formattedRemainingTime) == 0)
                            ? Colors.grey.shade300
                            : Colors.red.shade400,
                    shape: BoxShape.circle,
                  ),
                  child: controller.isProcessingImage.value
                      ? const CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white)
                      : (controller.formattedRemainingTime.isEmpty ||
                              int.tryParse(controller.formattedRemainingTime) == 0)
                          ? CustomImageView(
                      imagePath: ImageConstant.imScanner,
                      color: Colors.grey.shade500,
                    )
                          : CustomImageView(
                      imagePath: ImageConstant.imScanner,
                      color: Colors.white,
                    ),
                ),
              )),
            ],
          ),

          const SizedBox(height: 16),

          // Processing Status
          Obx(() => controller.isTranslating.value
              ? Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.blue.shade600,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Translating with Google Cloud API...',
                  style: TextStyle(
                    color: Colors.blue.shade700,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          )
              : const SizedBox.shrink()),

          const SizedBox(height: 16),

          // Language Selection with Enhanced UI
          Container(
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
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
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

                      controller.sourceLanguageCode.value = controller.targetLanguageCode.value;
                      controller.sourceLanguageName.value = controller.targetLanguageName.value;
                      controller.sourceLanguageFlag.value = controller.targetLanguageFlag.value;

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
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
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
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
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
          ),
        ],
      ),
    );
  }

  _buildNewBottomControl() {
    return Container(
      padding: const EdgeInsets.only(left: 10, right: 10, bottom: 50, top: 10),
      color: Colors.white,
      child: Column(
        children: [
          // Scanner Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Left Scanner (Camera)
              Obx(() => GestureDetector(
                onTap: controller.isProcessingImage.value ||
                        controller.formattedRemainingTime.isEmpty ||
                        int.tryParse(controller.formattedRemainingTime) == 0
                    ? () {
                        if (!controller.isProcessingImage.value &&
                            (controller.formattedRemainingTime.isEmpty ||
                                int.tryParse(controller.formattedRemainingTime) == 0)) {
                          controller.showNoCounterDialog();
                        }
                      }
                    : () => controller.showImagePickerBottomSheet(),
                child: Container(
                  width: 60,
                  height: 60,
                  margin: const EdgeInsets.only(left: 20),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: controller.isProcessingImage.value
                        ? Colors.grey.shade300
                        : (controller.formattedRemainingTime.isEmpty ||
                                int.tryParse(controller.formattedRemainingTime) == 0)
                            ? Colors.grey.shade300
                            : const Color(0xffd4e4ff),
                    shape: BoxShape.circle,
                  ),
                  child: controller.isProcessingImage.value
                      ? const CircularProgressIndicator(strokeWidth: 2)
                      : (controller.formattedRemainingTime.isEmpty ||
                              int.tryParse(controller.formattedRemainingTime) == 0)
                          ? CustomImageView(
                      imagePath: ImageConstant.imScanner,
                      color: Colors.grey.shade500,
                    )
                          : CustomImageView(
                      imagePath: ImageConstant.imScanner,
                    ),
                ),
              )),
              // Timer Display
              const SizedBox(
                width: 40,
              ),
              const Spacer(),
              const Icon(Icons.arrow_forward),
              const Spacer(),
              // Right Scanner (Gallery)
              SizedBox(
                width: 150,
                child: Row(
                  children: [
                    // Source Language
                    Expanded(
                      child: GestureDetector(
                        onTap: () => controller.selectSourceLanguage(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Obx(() => SizedBox(
                                width: 40,
                                height: 40,
                                child: Center(
                                  child: Text(
                                    controller.sourceLanguageFlag.value,
                                    style: const TextStyle(fontSize: 26),
                                  ),
                                ),
                              )),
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
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Processing Status
          Obx(() => controller.isTranslating.value
              ? Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.blue.shade600,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Translating with Google Cloud API...',
                  style: TextStyle(
                    color: Colors.blue.shade700,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          )
              : const SizedBox.shrink()),

          const SizedBox(height: 16),

          // Language Selection with Enhanced UI
        ],
      ),
    );
  }
}
