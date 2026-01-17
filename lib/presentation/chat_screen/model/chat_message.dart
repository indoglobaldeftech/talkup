// lib/models/chat_message.dart
import '../../../app_export.dart';

class ChatMessage {
  final String id;                          // Unique message ID
  final String text;                        // Message text
  final String timestamp;                   // Message timestamp
  final String language;                    // Message language
  final bool isSender;                      // Is sender or receiver
  final String? originalText;               // Original text before translation
  final bool isTranslated;                  // Is this message translated
  final String? detectedLanguage;           // Auto-detected source language
  final double? translationConfidence;      // Translation confidence score (0.0-1.0)
  final String? translationMethod;          // Translation method (Google Cloud, etc.)
  final String? translationError;           // Translation error message if any
  final int? recordingDuration;             // Recording duration in seconds
  final Map<String, dynamic>? metadata;     // Additional metadata
  final DateTime createdAt;                 // Creation timestamp
  final MessageType messageType;            // Message type enum
  final TranslationStatus translationStatus; // Translation status enum

  ChatMessage({
    String? id,
    required this.text,
    required this.timestamp,
    required this.language,
    required this.isSender,
    this.originalText,
    this.isTranslated = false,
    this.detectedLanguage,
    this.translationConfidence,
    this.translationMethod,
    this.translationError,
    this.recordingDuration,
    this.metadata,
    DateTime? createdAt,
    this.messageType = MessageType.text,
    this.translationStatus = TranslationStatus.none,
  }) : id = id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        createdAt = createdAt ?? DateTime.now();

  // Copy with method for immutable updates
  ChatMessage copyWith({
    String? id,
    String? text,
    String? timestamp,
    String? language,
    bool? isSender,
    String? originalText,
    bool? isTranslated,
    String? detectedLanguage,
    double? translationConfidence,
    String? translationMethod,
    String? translationError,
    int? recordingDuration,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    MessageType? messageType,
    TranslationStatus? translationStatus,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      language: language ?? this.language,
      isSender: isSender ?? this.isSender,
      originalText: originalText ?? this.originalText,
      isTranslated: isTranslated ?? this.isTranslated,
      detectedLanguage: detectedLanguage ?? this.detectedLanguage,
      translationConfidence: translationConfidence ?? this.translationConfidence,
      translationMethod: translationMethod ?? this.translationMethod,
      translationError: translationError ?? this.translationError,
      recordingDuration: recordingDuration ?? this.recordingDuration,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      messageType: messageType ?? this.messageType,
      translationStatus: translationStatus ?? this.translationStatus,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'timestamp': timestamp,
      'language': language,
      'isSender': isSender,
      'originalText': originalText,
      'isTranslated': isTranslated,
      'detectedLanguage': detectedLanguage,
      'translationConfidence': translationConfidence,
      'translationMethod': translationMethod,
      'translationError': translationError,
      'recordingDuration': recordingDuration,
      'metadata': metadata,
      'createdAt': createdAt.toIso8601String(),
      'messageType': messageType.name,
      'translationStatus': translationStatus.name,
    };
  }

  // Create from JSON
  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'],
      text: json['text'],
      timestamp: json['timestamp'],
      language: json['language'],
      isSender: json['isSender'],
      originalText: json['originalText'],
      isTranslated: json['isTranslated'] ?? false,
      detectedLanguage: json['detectedLanguage'],
      translationConfidence: json['translationConfidence']?.toDouble(),
      translationMethod: json['translationMethod'],
      translationError: json['translationError'],
      recordingDuration: json['recordingDuration'] as int?,
      metadata: json['metadata'] != null
          ? Map<String, dynamic>.from(json['metadata'])
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      messageType: MessageType.values.firstWhere(
            (e) => e.name == json['messageType'],
        orElse: () => MessageType.text,
      ),
      translationStatus: TranslationStatus.values.firstWhere(
            (e) => e.name == json['translationStatus'],
        orElse: () => TranslationStatus.none,
      ),
    );
  }

  // Create a Google Cloud translated message
  factory ChatMessage.createTranslated({
    required String originalText,
    required String translatedText,
    required String sourceLanguage,
    required String targetLanguage,
    required bool isSender,
    String? detectedLanguage,
    double? confidence,
    String? error,
  }) {
    return ChatMessage(
      text: translatedText,
      timestamp: _getCurrentTimestamp(),
      language: targetLanguage,
      isSender: isSender,
      originalText: originalText,
      isTranslated: true,
      detectedLanguage: detectedLanguage,
      translationConfidence: confidence,
      translationMethod: 'Google Cloud Translation API',
      translationError: error,
      messageType: MessageType.translated,
      translationStatus: error != null
          ? TranslationStatus.failed
          : TranslationStatus.completed,
      metadata: {
        'sourceLanguage': sourceLanguage,
        'targetLanguage': targetLanguage,
        'translatedAt': DateTime.now().toIso8601String(),
        'apiVersion': 'v2',
      },
    );
  }

  // Create a voice message
  factory ChatMessage.createVoiceMessage({
    required String recognizedText,
    required String language,
    required bool isSender,
    required int recordingDuration,
    double? speechConfidence,
  }) {
    return ChatMessage(
      text: recognizedText,
      timestamp: _getCurrentTimestamp(),
      language: language,
      isSender: isSender,
      recordingDuration: recordingDuration,
      messageType: MessageType.voice,
      metadata: {
        'speechConfidence': speechConfidence,
        'recordedAt': DateTime.now().toIso8601String(),
      },
    );
  }

  // Create an error message
  factory ChatMessage.createError({
    required String errorMessage,
    required String language,
    String? originalText,
  }) {
    return ChatMessage(
      text: errorMessage,
      timestamp: _getCurrentTimestamp(),
      language: language,
      isSender: false,
      originalText: originalText,
      messageType: MessageType.error,
      translationStatus: TranslationStatus.failed,
      translationError: errorMessage,
    );
  }

  // Getters for UI convenience
  bool get hasTranslationError => translationError != null && translationError!.isNotEmpty;

  bool get isHighConfidenceTranslation =>
      translationConfidence != null && translationConfidence! >= 0.8;

  bool get isLowConfidenceTranslation =>
      translationConfidence != null && translationConfidence! < 0.5;

  String get confidencePercentage =>
      translationConfidence != null
          ? '${(translationConfidence! * 100).toStringAsFixed(1)}%'
          : 'N/A';

  bool get isGoogleTranslated =>
      translationMethod != null &&
          translationMethod!.contains('Google');

  bool get hasMetadata => metadata != null && metadata!.isNotEmpty;

  String get displayLanguage => detectedLanguage ?? language;

  // Get confidence color for UI
  Color get confidenceColor {
    if (translationConfidence == null) return Colors.grey;
    if (translationConfidence! >= 0.8) return Colors.green;
    if (translationConfidence! >= 0.6) return Colors.orange;
    return Colors.red;
  }

  // Generate timestamp
  static String _getCurrentTimestamp() {
    final now = DateTime.now();
    final hour = now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    final day = now.day.toString().padLeft(2, '0');
    final month = _getMonthName(now.month);
    final year = now.year;

    return '$hour:$minute $period · $day $month $year';
  }

  static String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  @override
  String toString() {
    return 'ChatMessage(id: $id, text: $text, language: $language, '
        'isTranslated: $isTranslated, confidence: $translationConfidence, '
        'method: $translationMethod, status: $translationStatus)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatMessage && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// Message Type Enum
enum MessageType {
  text,           // Regular text message
  voice,          // Voice/speech message
  translated,     // Translated message
  system,         // System message
  error,          // Error message
  welcome,        // Welcome message
}

// Translation Status Enum
enum TranslationStatus {
  none,           // No translation
  pending,        // Translation in progress
  completed,      // Translation completed successfully
  failed,         // Translation failed
  retrying,       // Retrying translation
}

// Extension for MessageType
extension MessageTypeExtension on MessageType {
  String get displayName {
    switch (this) {
      case MessageType.text:
        return 'Text';
      case MessageType.voice:
        return 'Voice';
      case MessageType.translated:
        return 'Translated';
      case MessageType.system:
        return 'System';
      case MessageType.error:
        return 'Error';
      case MessageType.welcome:
        return 'Welcome';
    }
  }

  IconData get icon {
    switch (this) {
      case MessageType.text:
        return Icons.message;
      case MessageType.voice:
        return Icons.mic;
      case MessageType.translated:
        return Icons.translate;
      case MessageType.system:
        return Icons.info;
      case MessageType.error:
        return Icons.error;
      case MessageType.welcome:
        return Icons.waving_hand;
    }
  }
}

// Extension for TranslationStatus
extension TranslationStatusExtension on TranslationStatus {
  String get displayName {
    switch (this) {
      case TranslationStatus.none:
        return 'No Translation';
      case TranslationStatus.pending:
        return 'Translating...';
      case TranslationStatus.completed:
        return 'Translated';
      case TranslationStatus.failed:
        return 'Translation Failed';
      case TranslationStatus.retrying:
        return 'Retrying...';
    }
  }

  Color get color {
    switch (this) {
      case TranslationStatus.none:
        return Colors.grey;
      case TranslationStatus.pending:
        return Colors.blue;
      case TranslationStatus.completed:
        return Colors.green;
      case TranslationStatus.failed:
        return Colors.red;
      case TranslationStatus.retrying:
        return Colors.orange;
    }
  }
}
