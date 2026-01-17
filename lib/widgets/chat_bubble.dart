import 'package:flutter/material.dart';

class ChatBubble extends StatelessWidget {
  final String message;
  final String timestamp;
  final String language;
  final bool isSender;
  final VoidCallback? onReplay;
  final bool isTranslated;
  final int? recordingDuration; // New parameter for recording duration

  const ChatBubble({
    super.key,
    required this.message,
    required this.timestamp,
    required this.language,
    required this.isSender,
    this.onReplay,
    this.isTranslated = false,
    this.recordingDuration,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isSender ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSender ? Colors.green.shade100 : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: isSender ? const Radius.circular(20) : Radius.zero,
            bottomRight: isSender ? Radius.zero : const Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset:  Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left side: time and duration in format "1:24 am ( 2 sec. )"
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Show time only (HH:MM AM/PM) without date in lowercase
                    Text(
                      _formatTimeOnly(timestamp).toLowerCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: isSender ? Colors.green.shade600 : Colors.grey.shade600,
                      ),
                    ),
                    // Show recording duration in parentheses with "sec." format
                    if (recordingDuration != null && recordingDuration! > 0)
                      Text(
                        ' ( ${recordingDuration} sec )',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: isSender ? Colors.green.shade600 : Colors.grey.shade600,
                        ),
                      ),
                  ],
                ),
                // Right side: speaker icon
                if (onReplay != null)
                  GestureDetector(
                    onTap: onReplay,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.volume_up,
                        size: 16,
                        color: isSender ? Colors.green.shade600 : Colors.blue.shade600,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to extract only time from timestamp
  String _formatTimeOnly(String fullTimestamp) {
    // Assuming timestamp format is "HH:MM AM/PM · DD MMM YYYY"
    // We only want to show "HH:MM AM/PM"
    final parts = fullTimestamp.split(' · ');
    return parts.isNotEmpty ? parts[0] : fullTimestamp;
  }
}