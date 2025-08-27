// lib/models/chat_message.dart
class ChatMessage {
  final String text;
  final String timestamp;
  final String language;
  final bool isSender;
  final String? originalText;
  final bool isTranslated;

  ChatMessage({
    required this.text,
    required this.timestamp,
    required this.language,
    required this.isSender,
    this.originalText,
    this.isTranslated = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'timestamp': timestamp,
      'language': language,
      'isSender': isSender,
      'originalText': originalText,
      'isTranslated': isTranslated,
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      text: json['text'],
      timestamp: json['timestamp'],
      language: json['language'],
      isSender: json['isSender'],
      originalText: json['originalText'],
      isTranslated: json['isTranslated'] ?? false,
    );
  }
}
