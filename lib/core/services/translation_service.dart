import 'package:dio/dio.dart';
import 'package:ielts_learning/data/repositories/setting_repository.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

abstract interface class TranslationService {
  Future<String> translate(String text, String targetLanguage);
  Future<void> savePreferredLanguage(String? language);
  String? getPreferredLanguage();
}

@LazySingleton(as: TranslationService)
class TranslationServiceImpl implements TranslationService {
  late final Dio _dio;
  final Logger _logger;
  final SettingRepository _settingRepository;
  
  // Cache để tránh gọi API nhiều lần cho cùng một text
  final Map<String, String> _translationCache = {};
  
  // Mapping ngôn ngữ sang code
  static const Map<String, String> _languageCodes = {
    'Vietnamese': 'vi',
    'Spanish': 'es',
    'French': 'fr',
    'German': 'de',
    'Japanese': 'ja',
    'Korean': 'ko',
    'Chinese': 'zh',
    'Italian': 'it',
    'Portuguese': 'pt',
    'Russian': 'ru',
  };

  TranslationServiceImpl(this._logger, this._settingRepository) : _dio = Dio(BaseOptions(responseType: ResponseType.json));

  @override
  Future<String> translate(String text, String targetLanguage) async {
    if (text.trim().isEmpty) {
      return text;
    }

    // Kiểm tra cache
    final cacheKey = '${targetLanguage}_$text';
    if (_translationCache.containsKey(cacheKey)) {
      return _translationCache[cacheKey]!;
    }

    try {
      final targetLangCode = _languageCodes[targetLanguage] ?? 'vi';
      
      // Sử dụng Google Translate API miễn phí (thông qua endpoint công khai)
      final response = await _dio.get(
        'https://translate.googleapis.com/translate_a/single',
        queryParameters: {
          'client': 'gtx',
          'sl': 'en', // Source language: English
          'tl': targetLangCode, // Target language
          'dt': 't',
          'q': text,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        // Parse response từ Google Translate API
        final translatedText = _parseTranslationResponse(response.data);
        
        // Cache kết quả
        _translationCache[cacheKey] = translatedText;
        
        return translatedText;
      } else {
        _logger.w('Translation API returned non-200 status: ${response.statusCode}');
        return text; // Return original text if translation fails
      }
    } catch (e) {
      _logger.e('Error translating text: $e');
      return text; // Return original text on error
    }
  }

  String _parseTranslationResponse(dynamic responseData) {
    try {
      if (responseData is List && responseData.isNotEmpty) {
        final firstItem = responseData[0];
        if (firstItem is List && firstItem.isNotEmpty) {
          final translationItem = firstItem[0];
          if (translationItem is List && translationItem.isNotEmpty) {
            final translatedText = translationItem[0];
            if (translatedText is String) {
              return translatedText;
            }
          }
        }
      }
      return '';
    } catch (e) {
      _logger.e('Error parsing translation response: $e');
      return '';
    }
  }

  // Clear cache khi cần
  void clearCache() {
    _translationCache.clear();
  }

  @override
  Future<void> savePreferredLanguage(String? language) async {
    await _settingRepository.savePreferredTranslationLanguage(language);
  }

  @override
  String? getPreferredLanguage() {
    return _settingRepository.getPreferredTranslationLanguage();
  }
}

