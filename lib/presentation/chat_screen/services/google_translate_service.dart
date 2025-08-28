import 'dart:convert';
import 'package:http/http.dart' as http;

class GoogleTranslateService {
  static const String _baseUrl = 'https://translation.googleapis.com/language/translate/v2';
  static const String _detectUrl = 'https://translation.googleapis.com/language/translate/v2/detect';
  static const String _languagesUrl = 'https://translation.googleapis.com/language/translate/v2/languages';

  final String apiKey;

  GoogleTranslateService({required this.apiKey});

  /// Translate text using Google Cloud Translation API
  Future<GoogleTranslateResponse> translateText({
    required String text,
    required String targetLanguage,
    String? sourceLanguage,
    String format = 'text',
    String model = 'nmt', // Neural Machine Translation
  }) async {
    try {
      final Map<String, dynamic> requestBody = {
        'q': text,
        'target': targetLanguage,
        'format': format,
        'model': model,
      };

      if (sourceLanguage != null && sourceLanguage.isNotEmpty && sourceLanguage != 'auto') {
        requestBody['source'] = sourceLanguage;
      }

      final response = await http.post(
        Uri.parse('$_baseUrl?key=$apiKey'),
        headers: {
          'Content-Type': 'application/json; charset=utf-8',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        if (data['data'] != null && data['data']['translations'] != null) {
          final translations = data['data']['translations'] as List;
          if (translations.isNotEmpty) {
            final translation = translations[0];

            return GoogleTranslateResponse(
              translatedText: translation['translatedText'] ?? '',
              detectedSourceLanguage: translation['detectedSourceLanguage'],
              originalText: text,
              targetLanguage: targetLanguage,
              confidence: translation['confidence']?.toDouble(),
            );
          }
        }

        throw GoogleTranslateException('No translation data received');
      } else {
        final errorData = jsonDecode(response.body);
        throw GoogleTranslateException(
          'Translation failed: ${errorData['error']['message'] ?? response.reasonPhrase}',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is GoogleTranslateException) rethrow;
      throw GoogleTranslateException('Network error: ${e.toString()}');
    }
  }

  /// Detect language of given text
  Future<GoogleLanguageDetection> detectLanguage(String text) async {
    try {
      final response = await http.post(
        Uri.parse('$_detectUrl?key=$apiKey'),
        headers: {
          'Content-Type': 'application/json; charset=utf-8',
        },
        body: jsonEncode({'q': text}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        if (data['data'] != null && data['data']['detections'] != null) {
          final detections = data['data']['detections'] as List;
          if (detections.isNotEmpty && detections[0] is List && detections[0].isNotEmpty) {
            final detection = detections[0][0];

            return GoogleLanguageDetection(
              language: detection['language'] ?? 'unknown',
              confidence: detection['confidence']?.toDouble() ?? 0.0,
              isReliable: detection['isReliable'] ?? false,
            );
          }
        }

        throw GoogleTranslateException('No language detection data received');
      } else {
        final errorData = jsonDecode(response.body);
        throw GoogleTranslateException(
          'Language detection failed: ${errorData['error']['message'] ?? response.reasonPhrase}',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is GoogleTranslateException) rethrow;
      throw GoogleTranslateException('Network error: ${e.toString()}');
    }
  }

  /// Get list of supported languages
  Future<List<GoogleSupportedLanguage>> getSupportedLanguages([String? targetLanguage]) async {
    try {
      String url = '$_languagesUrl?key=$apiKey';
      if (targetLanguage != null) {
        url += '&target=$targetLanguage';
      }

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        if (data['data'] != null && data['data']['languages'] != null) {
          final languages = data['data']['languages'] as List;

          return languages.map((lang) => GoogleSupportedLanguage(
            language: lang['language'] ?? '',
            name: lang['name'] ?? lang['language'] ?? '',
          )).toList();
        }

        throw GoogleTranslateException('No supported languages data received');
      } else {
        final errorData = jsonDecode(response.body);
        throw GoogleTranslateException(
          'Get supported languages failed: ${errorData['error']['message'] ?? response.reasonPhrase}',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is GoogleTranslateException) rethrow;
      throw GoogleTranslateException('Network error: ${e.toString()}');
    }
  }

  /// Batch translate multiple texts
  Future<List<GoogleTranslateResponse>> translateBatch({
    required List<String> texts,
    required String targetLanguage,
    String? sourceLanguage,
    String format = 'text',
    String model = 'nmt',
  }) async {
    try {
      final Map<String, dynamic> requestBody = {
        'q': texts,
        'target': targetLanguage,
        'format': format,
        'model': model,
      };

      if (sourceLanguage != null && sourceLanguage.isNotEmpty && sourceLanguage != 'auto') {
        requestBody['source'] = sourceLanguage;
      }

      final response = await http.post(
        Uri.parse('$_baseUrl?key=$apiKey'),
        headers: {
          'Content-Type': 'application/json; charset=utf-8',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        if (data['data'] != null && data['data']['translations'] != null) {
          final translations = data['data']['translations'] as List;

          return translations.asMap().entries.map((entry) {
            final index = entry.key;
            final translation = entry.value;

            return GoogleTranslateResponse(
              translatedText: translation['translatedText'] ?? '',
              detectedSourceLanguage: translation['detectedSourceLanguage'],
              originalText: index < texts.length ? texts[index] : '',
              targetLanguage: targetLanguage,
              confidence: translation['confidence']?.toDouble(),
            );
          }).toList();
        }

        throw GoogleTranslateException('No translation data received');
      } else {
        final errorData = jsonDecode(response.body);
        throw GoogleTranslateException(
          'Batch translation failed: ${errorData['error']['message'] ?? response.reasonPhrase}',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is GoogleTranslateException) rethrow;
      throw GoogleTranslateException('Network error: ${e.toString()}');
    }
  }
}

/// Google Translate API Response Model
class GoogleTranslateResponse {
  final String translatedText;
  final String? detectedSourceLanguage;
  final String originalText;
  final String targetLanguage;
  final double? confidence;

  GoogleTranslateResponse({
    required this.translatedText,
    this.detectedSourceLanguage,
    required this.originalText,
    required this.targetLanguage,
    this.confidence,
  });

  @override
  String toString() {
    return 'GoogleTranslateResponse(translatedText: $translatedText, detectedSourceLanguage: $detectedSourceLanguage, confidence: $confidence)';
  }
}

/// Language Detection Response Model
class GoogleLanguageDetection {
  final String language;
  final double confidence;
  final bool isReliable;

  GoogleLanguageDetection({
    required this.language,
    required this.confidence,
    required this.isReliable,
  });

  @override
  String toString() {
    return 'GoogleLanguageDetection(language: $language, confidence: $confidence, isReliable: $isReliable)';
  }
}

/// Supported Language Model
class GoogleSupportedLanguage {
  final String language;
  final String name;

  GoogleSupportedLanguage({
    required this.language,
    required this.name,
  });

  @override
  String toString() {
    return 'GoogleSupportedLanguage(language: $language, name: $name)';
  }
}

/// Google Translate API Exception
class GoogleTranslateException implements Exception {
  final String message;
  final int? statusCode;

  GoogleTranslateException(this.message, {this.statusCode});

  @override
  String toString() {
    return 'GoogleTranslateException: $message${statusCode != null ? ' (Status: $statusCode)' : ''}';
  }
}
