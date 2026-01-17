import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/constants.dart';
import '../controllers/voice_setting_controller.dart';

class VoiceSettingScreen extends GetView<VoiceSettingController> {
  const VoiceSettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize controller if not already registered
    if (!Get.isRegistered<VoiceSettingController>()) {
      Get.put<VoiceSettingController>(VoiceSettingController());
    }
    
    return GetBuilder<VoiceSettingController>(
      builder: (controller) {
        return SafeArea(
          child: Scaffold(
            backgroundColor: Colors.grey.shade50,
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildVoiceTestSection(controller),
                  const SizedBox(height: 20),
                  _buildVoiceSelectionSection(controller),
                  const SizedBox(height: 20),
                  _buildTextDisplaySection(controller),
                  const SizedBox(height: 20),
                  _buildLanguageSection(controller),
                  const SizedBox(height: 20),
                  _buildVoiceControlsSection(controller),
                  const SizedBox(height: 20),
                  _buildSettingsSection(controller),
                  const SizedBox(height: 20),
                  _buildActionButtons(controller),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Build voice test section
  Widget _buildVoiceTestSection(VoiceSettingController controller) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade50, Colors.blue.shade100],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade600,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.mic, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Voice Recognition Test',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade800,
                      ),
                    ),
                    Text(
                      'Test your microphone and voice recognition',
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

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: Obx(() => ElevatedButton.icon(
                  onPressed: controller.isListening.value
                      ? controller.stopListening
                      : controller.startListening,
                  icon: Icon(
                    controller.isListening.value ? Icons.mic_off : Icons.mic,
                    color: Colors.white,
                  ),
                  label: Text(
                    controller.isListening.value ? 'Stop Listening' : 'Start Listening',
                    style: const TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: controller.isListening.value
                        ? Colors.red.shade600
                        : Colors.blue.shade600,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                )),
              ),
              const SizedBox(width: 12),
              Obx(() => ElevatedButton.icon(
                onPressed: controller.isSpeaking.value
                    ? controller.stopSpeaking
                    : controller.testVoice,
                icon: Icon(
                  controller.isSpeaking.value ? Icons.volume_off : Icons.volume_up,
                  color: Colors.white,
                ),
                label: Text(
                  controller.isSpeaking.value ? 'Stop' : 'Test Voice',
                  style: const TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: controller.isSpeaking.value
                      ? Colors.red.shade600
                      : Colors.green.shade600,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              )),
            ],
          ),

          const SizedBox(height: 12),

          // Confidence indicator
          Obx(() => controller.confidence.value > 0
              ? Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.analytics, color: Colors.blue.shade600, size: 16),
                const SizedBox(width: 8),
                Text(
                  'Confidence: ${(controller.confidence.value * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          )
              : const SizedBox.shrink()),
        ],
      ),
    );
  }

  /// Build voice selection section
  Widget _buildVoiceSelectionSection(VoiceSettingController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.record_voice_over, color: Colors.purple.shade600, size: 20),
              const SizedBox(width: 8),
              Text(
                'Voice Selection',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Voice Type Selection
          Row(
            children: controller.voiceCategories.map((category) {
              return Expanded(
                child: Obx(() => GestureDetector(
                  onTap: () => controller.setVoiceType(category['type']),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: controller.selectedVoiceType.value == category['type']
                          ? category['color'].withOpacity(0.1)
                          : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: controller.selectedVoiceType.value == category['type']
                            ? category['color']
                            : Colors.grey.shade300,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          category['icon'],
                          color: controller.selectedVoiceType.value == category['type']
                              ? category['color']
                              : Colors.grey.shade600,
                          size: 28,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          category['name'],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: controller.selectedVoiceType.value == category['type']
                                ? category['color']
                                : Colors.grey.shade600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )),
              );
            }).toList(),
          ),

          const SizedBox(height: 16),

          // Selected Voice Info
          Obx(() => Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.person, color: Colors.blue.shade600, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Voice',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        controller.selectedVoiceName.value,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => _showVoiceSelectionDialog(controller),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade600,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'Change',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )),

          const SizedBox(height: 12),

          // Voice Preview Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => controller.previewVoice(
                controller.selectedVoice,
                'Hello! This is how I sound. Do you like this voice?',
              ),
              icon: const Icon(Icons.play_arrow, color: Colors.white),
              label: const Text('Preview Voice', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade600,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build text display section
  Widget _buildTextDisplaySection(VoiceSettingController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recognition & Translation',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 16),

          // Recognized text
          Obx(() => Container(
            width: double.infinity,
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
                    Text(
                      supportedLanguages[controller.sourceLanguage.value]?['flag'] ?? '🎤',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Recognized (${controller.sourceLanguageName.value})',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  controller.recognizedText.value.isEmpty
                      ? 'Press microphone to start speaking...'
                      : controller.recognizedText.value,
                  style: TextStyle(
                    fontSize: 14,
                    color: controller.recognizedText.value.isEmpty
                        ? Colors.grey.shade500
                        : Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          )),

          const SizedBox(height: 12),

          // Translation status
          Obx(() => controller.isTranslating.value
              ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.orange.shade600,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Translating with Google Translator...',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.orange.shade700,
                  ),
                ),
              ],
            ),
          )
              : const SizedBox.shrink()),

          const SizedBox(height: 12),

          // Translated text
          Obx(() => Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      supportedLanguages[controller.targetLanguage.value]?['flag'] ?? '🌍',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Translated (${controller.targetLanguageName.value})',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    if (controller.translatedText.value.isNotEmpty)
                      GestureDetector(
                        onTap: controller.speakTranslation,
                        child: Icon(
                          Icons.volume_up,
                          color: Colors.green.shade600,
                          size: 20,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  controller.translatedText.value.isEmpty
                      ? 'Translation will appear here...'
                      : controller.translatedText.value,
                  style: TextStyle(
                    fontSize: 14,
                    color: controller.translatedText.value.isEmpty
                        ? Colors.grey.shade500
                        : Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  /// Build language selection section
  Widget _buildLanguageSection(VoiceSettingController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.language, color: Colors.blue.shade600, size: 20),
              const SizedBox(width: 8),
              Text(
                'Languages',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              // Source Language
              Expanded(
                child: GestureDetector(
                  onTap: () => _showLanguagePicker(controller, isSource: true),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Column(
                      children: [
                        Obx(() => Text(
                      supportedLanguages[controller.sourceLanguage.value]?['flag'] ?? '🎤',
                          style: const TextStyle(fontSize: 24),
                        )),
                        const SizedBox(height: 4),
                        Obx(() => Text(
                          controller.sourceLanguageName.value,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        )),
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
                ),
              ),

              // Swap Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GestureDetector(
                  onTap: controller.swapLanguages,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.swap_horiz,
                      color: Colors.orange.shade600,
                      size: 20,
                    ),
                  ),
                ),
              ),

              // Target Language
              Expanded(
                child: GestureDetector(
                  onTap: () => _showLanguagePicker(controller, isSource: false),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Column(
                      children: [
                        Obx(() => Text(
                         supportedLanguages[controller.targetLanguage.value]?['flag'] ?? '🌍',
                          style: const TextStyle(fontSize: 24),
                        )),
                        const SizedBox(height: 4),
                        Obx(() => Text(
                          controller.targetLanguageName.value,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        )),
                        Text(
                          'Target',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade600,
                          ),
                        ),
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

  /// Build voice controls section
  Widget _buildVoiceControlsSection(VoiceSettingController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tune, color: Colors.blue.shade600, size: 20),
              const SizedBox(width: 8),
              Text(
                'Voice Controls',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Speech Rate
          Obx(() => _buildSlider(
            'Speech Rate',
            controller.speechRate.value,
            0.1,
            1.0,
                (value) => controller.updateSpeechRate(value),
            Icons.speed,
          )),

          const SizedBox(height: 12),

          // Pitch
          Obx(() => _buildSlider(
            'Pitch',
            controller.pitch.value,
            0.5,
            2.0,
                (value) => controller.updatePitch(value),
            Icons.graphic_eq,
          )),

          const SizedBox(height: 12),

          // Volume
          Obx(() => _buildSlider(
            'Volume',
            controller.volume.value,
            0.0,
            1.0,
                (value) => controller.updateVolume(value),
            Icons.volume_up,
          )),
        ],
      ),
    );
  }

  /// Build slider widget
  Widget _buildSlider(
      String label,
      double value,
      double min,
      double max,
      Function(double) onChanged,
      IconData icon,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey.shade600),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Text(
              value.toStringAsFixed(2),
              style: TextStyle(
                fontSize: 12,
                color: Colors.blue.shade600,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        SliderTheme(
          data: SliderTheme.of(Get.context!).copyWith(
            activeTrackColor: Colors.blue.shade600,
            inactiveTrackColor: Colors.grey.shade300,
            thumbColor: Colors.blue.shade600,
            overlayColor: Colors.blue.shade100,
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: 20,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  /// Build settings section
  Widget _buildSettingsSection(VoiceSettingController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.settings, color: Colors.blue.shade600, size: 20),
              const SizedBox(width: 8),
              Text(
                'Auto Settings',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Auto Translate
          Obx(() => SwitchListTile(
            title: const Text('Auto Translate'),
            subtitle: const Text('Automatically translate recognized speech'),
            value: controller.autoTranslate.value,
            onChanged: (value) => controller.toggleAutoTranslate(),
            activeThumbColor: Colors.blue.shade600,
            contentPadding: EdgeInsets.zero,
          )),

          // Auto Speak
          Obx(() => SwitchListTile(
            title: const Text('Auto Speak'),
            subtitle: const Text('Automatically speak translated text'),
            value: controller.autoSpeak.value,
            onChanged: (value) => controller.toggleAutoSpeak(),
            activeThumbColor: Colors.green.shade600,
            contentPadding: EdgeInsets.zero,
          )),
        ],
      ),
    );
  }

  /// Build action buttons
  Widget _buildActionButtons(VoiceSettingController controller) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: controller.translateText,
            icon: const Icon(Icons.translate, color: Colors.white),
            label: const Text('Translate Now', style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade600,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: controller.clearTexts,
            icon: const Icon(Icons.clear, color: Colors.white),
            label: const Text('Clear All', style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  /// Show voice selection dialog
  void _showVoiceSelectionDialog(VoiceSettingController controller) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(20),
          constraints: BoxConstraints(maxHeight: Get.height * 0.8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.purple.shade50, Colors.blue.shade50],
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
                      color: Colors.purple.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.record_voice_over, color: Colors.purple.shade600, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Select Voice',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple.shade800,
                          ),
                        ),
                        Obx(() => Text(
                          'Choose from ${controller.selectedVoiceType.value} voices',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        )),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Voice List
              Flexible(
                child: Obx(() {
                  final voices = controller.getVoicesByType(controller.selectedVoiceType.value);

                  return ListView.builder(
                    shrinkWrap: true,
                    itemCount: voices.length,
                    itemBuilder: (context, index) {
                      final voice = voices[index];
                      final isSelected = controller.selectedVoice['name'] == voice['name'];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.purple.shade100
                                  : Colors.grey.shade100,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _getVoiceIcon(controller.selectedVoiceType.value),
                              color: isSelected
                                  ? Colors.purple.shade600
                                  : Colors.grey.shade600,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            voice['name']?.toString() ?? 'Unknown Voice',
                            style: TextStyle(
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? Colors.purple.shade800 : Colors.grey.shade800,
                            ),
                          ),
                          subtitle: Text(
                            voice['locale']?.toString() ?? 'Unknown Locale',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Preview button
                              IconButton(
                                icon: Icon(
                                  Icons.play_arrow,
                                  color: Colors.green.shade600,
                                ),
                                onPressed: () => controller.previewVoice(voice),
                              ),
                              // Selection indicator
                              if (isSelected)
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.purple.shade600,
                                  size: 24,
                                ),
                            ],
                          ),
                          tileColor: isSelected
                              ? Colors.purple.withOpacity(0.1)
                              : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(
                              color: isSelected
                                  ? Colors.purple.shade300
                                  : Colors.grey.shade300,
                            ),
                          ),
                          onTap: () {
                            controller.setVoice(voice);
                            Get.back();
                          },
                        ),
                      );
                    },
                  );
                }),
              ),

              const SizedBox(height: 16),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Get.back(),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Test current voice
                        controller.previewVoice(
                          controller.selectedVoice,
                          'This is your selected voice!',
                        );
                        Get.back();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple.shade600,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text(
                        'Test & Save',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  /// Show language picker
  void _showLanguagePicker(VoiceSettingController controller, {required bool isSource}) {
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
              child: Row(
                children: [
                  Icon(Icons.language, color: Colors.blue.shade600, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    isSource ? 'Select Source Language' : 'Select Target Language',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade800,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: supportedLanguages.length,
                itemBuilder: (context, index) {
                  final langCode = supportedLanguages.keys.elementAt(index);
                  final langData =supportedLanguages[langCode]!;
                  final isSelected = isSource
                      ? controller.sourceLanguage.value == langCode
                      : controller.targetLanguage.value == langCode;

                  return ListTile(
                    leading: Text(langData['flag']!, style: const TextStyle(fontSize: 28)),
                    title: Text(langData['name']!, style: const TextStyle(fontWeight: FontWeight.w500)),
                    subtitle: Text(langCode.toUpperCase()),
                    trailing: isSelected
                        ? Icon(Icons.check_circle, color: Colors.blue.shade600)
                        : null,
                    tileColor: isSelected ? Colors.blue.withOpacity(0.1) : null,
                    onTap: () {
                      if (isSource) {
                        controller.setSourceLanguage(langCode);
                      } else {
                        controller.setTargetLanguage(langCode);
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

  /// Get icon for voice type
  IconData _getVoiceIcon(String voiceType) {
    switch (voiceType) {
      case 'male':
        return Icons.man;
      case 'child':
        return Icons.child_care;
      default:
        return Icons.woman;
    }
  }
}
