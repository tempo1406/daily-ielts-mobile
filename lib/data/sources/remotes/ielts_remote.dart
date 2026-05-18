import 'package:dio/dio.dart';
import 'package:ielts_learning/models/enums/ielts_test_type.dart';
import 'package:ielts_learning/models/ielts_exam_model.dart';
import 'package:ielts_learning/models/ielts_test_detail_model.dart';
import 'package:ielts_learning/models/ielts_submission_model.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

abstract interface class IeltsExamRemote {
  Future<List<ExamIelts>> getAllIeltsExam();
  Future<List<ExamIelts>> getAllIeltsExamByType(IeltsTestType type);
  Future<IeltsTestDetail> getIeltsExamDetailByIdAndType(
    String id,
    IeltsTestType type,
  );

  Future<SubmissionResponse> submitTest(SubmitExamData body);
  Future<SubmissionDetail> getSubmissionDetail(String submissionId);
}

@LazySingleton(as: IeltsExamRemote)
class IeltsExamRemoteImpl implements IeltsExamRemote {
  final Dio _ieltsExamDio;
  final Logger _logger;

  IeltsExamRemoteImpl(
    @Named('ielts_external') this._ieltsExamDio,
    this._logger,
  );

  @override
  Future<List<ExamIelts>> getAllIeltsExam() async {
    try {
      final response = await _ieltsExamDio.get('/api/tests');

      _logger.d('Get all IELTS exams response: ${response.data}');

      final List<dynamic>? data = response.data as List<dynamic>?;
      if (data != null) {
        return data.map((e) => ExamIelts.fromJson(e)).toList();
      } else {
        throw Exception(
          'Failed to fetch IELTS exams: ${response.statusMessage}',
        );
      }
    } catch (e) {
      _logger.e('Error fetching IELTS exams: $e');
      throw Exception('Failed to fetch IELTS exams: $e');
    }
  }

  @override
  Future<List<ExamIelts>> getAllIeltsExamByType(IeltsTestType type) async {
    try {
      final allIeltsExam = await getAllIeltsExam();

      _logger.d('Get IELTS exams by type $type response: $allIeltsExam');

      final List<ExamIelts> data = allIeltsExam;
      return data.where((exam) => exam.type == type).toList();
    } catch (e) {
      _logger.e('Error fetching IELTS exams by type: $e');
      throw Exception('Failed to fetch IELTS exams: $e');
    }
  }

  @override
  Future<IeltsTestDetail> getIeltsExamDetailByIdAndType(
    String id,
    IeltsTestType type,
  ) async {
    try {
      final typeString = type.value.toLowerCase();
      final response = await _ieltsExamDio.get('/api/tests/$id/$typeString');

      _logger.d(
        'Get IELTS exam detail by id and type response: ${response.data}',
      );

      if (response.data != null) {
        return IeltsTestDetail.fromJson(response.data);
      } else {
        throw Exception(
          'Failed to fetch IELTS exam detail: ${response.statusMessage}',
        );
      }
    } catch (e) {
      _logger.e('Error fetching IELTS exam detail by id and type: $e');
      throw Exception('Failed to fetch IELTS exam detail: $e');
    }
  }

  @override
  Future<SubmissionResponse> submitTest(SubmitExamData body) async {
    try {
      _logger.d('Submit IELTS test for testId: ${body.toJson()}');
      final response = await _ieltsExamDio.post(
        '/api/submissions',
        data: body.toJson(),
      );
      _logger.d('Submit IELTS test response: ${response.data}');
      
      if (response.data != null) {
        return SubmissionResponse.fromJson(response.data);
      } else {
        throw Exception('Failed to submit IELTS test: ${response.statusMessage}');
      }
    } catch (e) {
      _logger.e('Error submitting IELTS test: $e');
      throw Exception('Failed to submit IELTS test: $e');
    }
  }

  @override
  Future<SubmissionDetail> getSubmissionDetail(String submissionId) async {
    try {
      _logger.d('Get submission detail for id: $submissionId');
      final response = await _ieltsExamDio.get('/api/submissions/$submissionId');
      _logger.d('Get submission detail response: ${response.data}');
      
      if (response.data != null) {
        return SubmissionDetail.fromJson(response.data);
      } else {
        throw Exception('Failed to get submission detail: ${response.statusMessage}');
      }
    } catch (e) {
      _logger.e('Error getting submission detail: $e');
      throw Exception('Failed to get submission detail: $e');
    }
  }
}
