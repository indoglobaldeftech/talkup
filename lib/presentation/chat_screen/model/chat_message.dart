class ChatMessage {
  final String text;
  final String timestamp;
  final String language;
  final bool isSender;
  final String? originalText;

  ChatMessage({
    required this.text,
    required this.timestamp,
    required this.language,
    required this.isSender,
    this.originalText,
  });
}
