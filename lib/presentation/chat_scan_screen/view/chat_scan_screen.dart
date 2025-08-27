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
          const Icon(Icons.access_time, size: 20, color: blueColorDark),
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
              CustomImageView(
                imagePath: ImageConstant.imShare,
                height: 24,
                color: blueColorDark,
              ),
              const SizedBox(
                width: 8,
              ),
              CustomImageView(
                imagePath: ImageConstant.imCopy,
                height: 24,
                color: blueColorDark,
              ),
              const SizedBox(
                width: 8,
              ),
              CustomImageView(
                imagePath: ImageConstant.imDelete,
                height: 24,
                color: blueColorDark,
              ),
              const SizedBox(
                width: 8,
              ),
              CustomImageView(
                imagePath: ImageConstant.imSan,
                height: 17,
                color: blueColorDark,
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: blackColor, width: 1)),
            child: Row(
              children: [
                CustomImageView(
                  imagePath: ImageConstant.imAddMinutes,
                  color: blackColor,
                  height: 15,
                ),
                const SizedBox(
                  width: 8,
                ),
                const Text(
                  'Minutes',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                  ),
                ),
              ],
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
          // Microphone Controls
          /* Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Left Microphone (Source Language)
              GestureDetector(
                onTap: () => {
                  //controller.startListening(isSource: false)
                },
                child: Center(
                  child: CustomImageView(
                    imagePath: ImageConstant.imMicOne,
                    height: 100,
                  ),
                ),
              ),
              // Timer Display
              const Spacer(),
              Column(
                children: [
                  CustomImageView(
                    imagePath: ImageConstant.imWatch,
                    height: 24,
                  ),
                  const SizedBox(height: 5,),
                  Obx(() => Text(
                        controller.recordingTime.value,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      )),
                ],
              ),
              const Spacer(),
              // Right Microphone (Target Language)
              GestureDetector(
                onTap: () => {
                  //controller.startListening(isSource: false)
                },
                child: Center(
                  child: CustomImageView(
                    imagePath: ImageConstant.imMicTwo,
                    height: 100,
                  ),
                ),
              )
            ],
          ),*/
          // Microphone Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Left Microphone (Source Language)
              GestureDetector(
                onTap: () => {
                  //controller.startListening(isSource: true)
                },
                child: Container(
                  width: 60,
                  height: 60,
                  margin: const EdgeInsets.only(left: 20),
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Color(0xffd4e4ff),
                    shape: BoxShape.circle,
                  ),
                  child: CustomImageView(
                    imagePath: ImageConstant.imScanner,
                  ),
                ),
              ),
              // Timer Display
              const Spacer(),
              Column(
                children: [
                  CustomImageView(
                    imagePath: ImageConstant.imWatch,
                    height: 24,
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Obx(() => Text(
                        controller.recordingTime.value,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      )),
                ],
              ),
              const Spacer(),
              // Right Microphone (Target Language)
              GestureDetector(
                onTap: () => {
                  //controller.startListening(isSource: false)
                },
                child: Container(
                  width: 60,
                  height: 60,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: Colors.red.shade400,
                    shape: BoxShape.circle,
                  ),
                  child: CustomImageView(
                    imagePath: ImageConstant.imScanner,
                  ),
                ),
              ),
            ],
          ),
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
                        const Icon(Icons.arrow_drop_down_outlined),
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
          ),
        ],
      ),
    );
  }
}
