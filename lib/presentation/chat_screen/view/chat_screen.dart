import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:talkup/app_export.dart';
import 'package:talkup/widgets/custom_image_view.dart';
import '../../../core/constants/image_constant.dart';
import '../../../widgets/chat_bubble.dart';
import '../controllers/chat_controller.dart';

class ChatScreen extends GetWidget<ChatController> {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildUsageHeader(),
          _buildChatArea(),
          _buildBottomControlPanel(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.menu, color:blueColorDark ,size: 28,),
        onPressed: () => Scaffold.of(Get.context!).openDrawer(),
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomImageView(
            width: 100,
            imagePath: ImageConstant.imgLogo,
          ),
        ],
      ),
      actions: [
        Stack(
          children: [
            IconButton(
              icon:  const Icon(Icons.notifications_none, color: blueColorDark,size: 28,),
              onPressed: () => controller.openNotifications(),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(10),
                ),
                constraints: const BoxConstraints(
                  minWidth: 16,
                  minHeight: 16,
                ),
                child: const Text(
                  '1',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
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
              ),
              const SizedBox(width: 8,),
              CustomImageView(
                imagePath: ImageConstant.imCopy,
                height: 24,
              ),
              const SizedBox(width: 8,),
              CustomImageView(
                imagePath: ImageConstant.imDelete,
                height: 24,
              ),
              const SizedBox(width: 8,),
              CustomImageView(
                imagePath: ImageConstant.imSan,
                height: 17,
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: blackColor,width: 1)
            ),
            child:  Row(
              children: [
                CustomImageView(
                  imagePath: ImageConstant.imAddMinutes,
                  color: blackColor,
                  height: 15,
                ),
                const SizedBox(width: 8,),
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
      padding: const EdgeInsets.only(left: 10,right: 10,top: 8,bottom: 50),
      color: Colors.white,
      child: Column(
        children: [
          // Microphone Controls
          Row(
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
              Spacer(),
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
              Spacer(),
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
          ),
          // Language Selection
          Row(
            children: [
              // Source Language
              Expanded(
                child: GestureDetector(
                  onTap: () => controller.selectSourceLanguage(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Obx(() => Text(
                              controller.sourceLanguageFlag.value,
                              style: const TextStyle(fontSize: 20),
                            )),
                        const SizedBox(width: 8),
                        Obx(() => Text(
                              controller.sourceLanguageName.value,
                              style: const TextStyle(
                                fontSize: 16,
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
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Obx(() => Text(
                              controller.targetLanguageFlag.value,
                              style: const TextStyle(fontSize: 20),
                            )),
                        const SizedBox(width: 8),
                        Obx(() => Text(
                              controller.targetLanguageName.value,
                              style: const TextStyle(
                                fontSize: 16,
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

  Widget _buildBottomNavigation() {
    return Container(
      height: 60,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey, width: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.grey),
            onPressed: () => Get.back(),
          ),
          IconButton(
            icon: const Icon(Icons.circle, color: Colors.grey, size: 12),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.grey),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
