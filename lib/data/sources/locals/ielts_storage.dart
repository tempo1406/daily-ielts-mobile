import 'dart:convert';

import 'package:ielts_learning/models/enums/ielts_test_type.dart';
import 'package:ielts_learning/models/ielts_exam_model.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class IeltsExamStorage {
  List<ExamIelts>? getAllIeltsExam();

  Future<void> setAllIeltsExam(List<ExamIelts> ieltsExam);

  List<ExamIelts>? getAllIeltsExamByType(IeltsTestType type);

  Future<void> clearAllIeltsExam();
}

@LazySingleton(as: IeltsExamStorage)
class IeltsExamStorageImpl implements IeltsExamStorage {
  final SharedPreferences _sharedPreferences;

  IeltsExamStorageImpl(this._sharedPreferences);

  @override
  List<ExamIelts>? getAllIeltsExam() {
    final allIeltsExam = _sharedPreferences.getString("all_ielts_exam");
    return allIeltsExam != null
        ? (jsonDecode(allIeltsExam) as List)
            .map((e) => ExamIelts.fromJson(e))
            .toList()
        : null;
  }

  @override
  Future<void> setAllIeltsExam(List<ExamIelts> ieltsExam) async {
    await _sharedPreferences.setString(
      "all_ielts_exam",
      jsonEncode(ieltsExam.map((e) => e.toJson()).toList()),
    );
  }

  @override
  List<ExamIelts>? getAllIeltsExamByType(IeltsTestType type) {
    final allIeltsExam = _sharedPreferences.getString("all_ielts_exam");
    if (allIeltsExam != null) {
      final exams =
          (jsonDecode(allIeltsExam) as List)
              .map((e) => ExamIelts.fromJson(e))
              .toList();
      return exams.where((exam) => exam.type == type).toList();
    }
    return null;
  }

  @override
  Future<void> clearAllIeltsExam() async {
    await _sharedPreferences.remove("all_ielts_exam");
  }
}
