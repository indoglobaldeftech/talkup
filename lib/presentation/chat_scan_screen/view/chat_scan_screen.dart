import 'package:talkup/app_export.dart';
import 'package:talkup/widgets/custom_image_view.dart';
import '../../../widgets/chat_bubble.dart';
import '../controllers/chat_scan_controller.dart';

class ChatScanScreen extends GetWidget<ChatScanController> {
  const ChatScanScreen({Key? key}) : super(key: key);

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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const Icon(Icons.camera_alt, size: 20, color: blueColorDark),
          const SizedBox(width: 8),
          Obx(() => Text(
            '${controller.usedTime.value} used',
            style: const TextStyle(
              fontSize: 16,
              color: blueColorDark,
            ),
          )),
          const SizedBox(width: 30),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () => controller.copyConversation(),
                child: CustomImageView(
                  imagePath: ImageConstant.imShare,
                  height: 24,
                  color: blueColorDark,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => controller.copyConversation(),
                child: CustomImageView(
                  imagePath: ImageConstant.imCopy,
                  height: 24,
                  color: blueColorDark,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => controller.clearChat(),
                child: CustomImageView(
                  imagePath: ImageConstant.imDelete,
                  height: 24,
                  color: blueColorDark,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => controller.refresh(),
                child: CustomImageView(
                  imagePath: ImageConstant.imSan,
                  height: 17,
                  color: blueColorDark,
                ),
              ),
            ],
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => Get.toNamed('/payment'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: blackColor, width: 1)
              ),
              child: Row(
                children: [
                  CustomImageView(
                    imagePath: ImageConstant.imAddMinutes,
                    color: blackColor,
                    height: 15,
                  ),
                  const SizedBox(width: 8),
                  Obx(() => Text(
                    '${controller.remainingMinutes.value}m',
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                  )),
                ],
              ),
            ),
          ),
        ],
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
            final message = controller.messages[controller.messages.length - 1 - index];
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
      padding: const EdgeInsets.only(left: 10, right: 10, bottom: 50, top: 10),
      color: Colors.white,
      child: Column(
        children: [
          // Scanner Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Left Scanner (Camera)
              Obx(() => GestureDetector(
                onTap: controller.isProcessingImage.value
                    ? null
                    : () => controller.scanImageFromCamera(),
                child: Container(
                  width: 60,
                  height: 60,
                  margin: const EdgeInsets.only(left: 20),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: controller.isProcessingImage.value
                        ? Colors.grey.shade300
                        : const Color(0xffd4e4ff),
                    shape: BoxShape.circle,
                  ),
                  child: controller.isProcessingImage.value
                      ? const CircularProgressIndicator(strokeWidth: 2)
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
                onTap: controller.isProcessingImage.value
                    ? null
                    : () => controller.scanImageFromGallery(),
                child: Container(
                  width: 60,
                  height: 60,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: controller.isProcessingImage.value
                        ? Colors.grey.shade300
                        : Colors.red.shade400,
                    shape: BoxShape.circle,
                  ),
                  child: controller.isProcessingImage.value
                      ? const CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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

          // Language Selection
          Row(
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
                        const SizedBox(width: 4),
                        Obx(() => Flexible(
                          child: Text(
                            controller.sourceLanguageName.value,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        )),
                      ],
                    ),
                  ),
                ),
              ),

              // Switch languages button
              GestureDetector(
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
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    Icons.swap_horiz,
                    color: Colors.blue.shade600,
                    size: 24,
                  ),
                ),
              ),

              // Target Language
              Expanded(
                child: GestureDetector(
                  onTap: () => controller.selectTargetLanguage(),
                  child: Container(
                    padding: const EdgeInsets.only(right: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Obx(() => Flexible(
                          child: Text(
                            controller.targetLanguageName.value,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                          ),
                        )),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_drop_down_outlined),
                        Obx(() => Text(
                          controller.targetLanguageFlag.value,
                          style: const TextStyle(fontSize: 16),
                        )),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
