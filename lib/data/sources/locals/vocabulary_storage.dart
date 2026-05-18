import 'dart:convert';

import 'package:ielts_learning/models/enums/vocabulary_type.dart';
import 'package:ielts_learning/models/vocabulary_model.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class VocabularyStorage {
  Future<void> saveVocabularies(List<VocabularyModel> vocabularies);
  Future<List<VocabularyModel>?> getVocabularies();
  Future<void> saveVocabulary(VocabularyModel vocabulary);
  Future<VocabularyModel?> getVocabularyById(String id);
  Future<void> updateStatusVocabulary(String id, VocabularyStatusEnum status);
  Future<void> removeVocabulary(String id);
  Future<void> clearVocabularies();
}

@LazySingleton(as: VocabularyStorage)
class VocabularyStorageImpl implements VocabularyStorage {
  final SharedPreferences _sharedPreferences;

  static const String _vocabulariesKey = 'cached_vocabularies';
  static const String _vocabulariesTimestampKey =
      'cached_vocabularies_timestamp';
  static const int _cacheExpirationHours = 24;

  VocabularyStorageImpl(this._sharedPreferences);

  @override
  Future<void> saveVocabularies(List<VocabularyModel> vocabularies) async {
    final vocabListJson = vocabularies.map((v) => v.toJson()).toList();
    await _sharedPreferences.setString(
      _vocabulariesKey,
      jsonEncode(vocabListJson),
    );

    // Lưu timestamp
    await _sharedPreferences.setInt(
      _vocabulariesTimestampKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  @override
  Future<List<VocabularyModel>?> getVocabularies() async {
    final vocabJson = _sharedPreferences.getString(_vocabulariesKey);
    final timestamp = _sharedPreferences.getInt(_vocabulariesTimestampKey);

    if (vocabJson == null || timestamp == null) {
      return null;
    }

    // Kiểm tra cache expiration
    final savedTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    final difference = now.difference(savedTime);

    if (difference.inHours > _cacheExpirationHours) {
      await clearVocabularies();
      return null;
    }

    final List<dynamic> vocabList = jsonDecode(vocabJson);
    return vocabList
        .map((json) => VocabularyModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveVocabulary(VocabularyModel vocabulary) async {
    final vocabularies = await getVocabularies() ?? [];

    // Tìm và update hoặc thêm mới
    final index = vocabularies.indexWhere((v) => v.id == vocabulary.id);
    if (index != -1) {
      vocabularies[index] = vocabulary;
    } else {
      vocabularies.add(vocabulary);
    }

    await saveVocabularies(vocabularies);
  }

  @override
  Future<VocabularyModel?> getVocabularyById(String id) async {
    final vocabularies = await getVocabularies();
    if (vocabularies == null) return null;

    try {
      return vocabularies.firstWhere((v) => v.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> updateStatusVocabulary(
    String id,
    VocabularyStatusEnum status,
  ) async {
    final vocabularies = await getVocabularies();
    if (vocabularies == null) return;

    final vocabulary = vocabularies.firstWhere((v) => v.id == id);
    final updatedVocabulary = vocabulary.copyWith(status: status);
    await saveVocabulary(updatedVocabulary);
  }

  @override
  Future<void> removeVocabulary(String id) async {
    final vocabularies = await getVocabularies();
    if (vocabularies == null) return;

    vocabularies.removeWhere((v) => v.id == id);
    await saveVocabularies(vocabularies);
  }

  @override
  Future<void> clearVocabularies() async {
    await _sharedPreferences.remove(_vocabulariesKey);
    await _sharedPreferences.remove(_vocabulariesTimestampKey);
  }
}
