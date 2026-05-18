import 'package:ielts_learning/core/base/api_response.dart';
import 'package:ielts_learning/data/sources/locals/ielts_storage.dart';
import 'package:ielts_learning/data/sources/remotes/ielts_remote.dart';
import 'package:ielts_learning/models/enums/ielts_test_type.dart';
import 'package:ielts_learning/models/ielts_exam_model.dart';
import 'package:ielts_learning/models/ielts_test_detail_model.dart';
import 'package:ielts_learning/models/ielts_submission_model.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

abstract interface class IeltsRepository {
  Future<ApiResponse<List<ExamIelts>>> getAllIeltsExam();
  Future<ApiResponse<List<ExamIelts>>> getAllIeltsExamByType(
    IeltsTestType type,
  );
  Future<ApiResponse<IeltsTestDetail>> getIeltsExamDetailByIdAndType(
    String id,
    IeltsTestType type,
  );
  Future<ApiResponse<SubmissionDetail>> submitTest(SubmitExamData body);
}

@LazySingleton(as: IeltsRepository)
class IeltsRepositoryImpl implements IeltsRepository {
  final IeltsExamRemote _ieltsExamRemote;
  final IeltsExamStorage _ieltsExamStorage;
  final Logger _logger;

  IeltsRepositoryImpl(
    this._ieltsExamRemote,
    this._ieltsExamStorage,
    this._logger,
  );

  @override
  Future<ApiResponse<List<ExamIelts>>> getAllIeltsExam() async {
    try {
      final List<ExamIelts> response;

      final ieltsLocal = _ieltsExamStorage.getAllIeltsExam();
      _logger.d('Local IELTS exams: $ieltsLocal');
      if (ieltsLocal == null) {
        response = await _ieltsExamRemote.getAllIeltsExam();
        await _ieltsExamStorage.setAllIeltsExam(response);
      } else {
        response = ieltsLocal;
      }

      return ApiResponse.success(
        data: response,
        statusCode: 200,
        message: 'Fetch ielts exams successful',
      );
    } catch (e) {
      _logger.e('Error fetching IELTS exams: $e');
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }

  @override
  Future<ApiResponse<List<ExamIelts>>> getAllIeltsExamByType(
    IeltsTestType type,
  ) async {
    try {
      final List<ExamIelts> response;

      final ieltsLocal = _ieltsExamStorage.getAllIeltsExamByType(type);
      _logger.d('Local IELTS exams by type $type: $ieltsLocal');
      if (ieltsLocal == null) {
        response = await _ieltsExamRemote.getAllIeltsExamByType(type);
      } else {
        response = ieltsLocal;
      }

      return ApiResponse.success(
        data: response,
        statusCode: 200,
        message: 'Fetch ielts exams by type $type successful',
      );
    } catch (e) {
      _logger.e('Error fetching IELTS exams by type $type: $e');
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }

  @override
  Future<ApiResponse<IeltsTestDetail>> getIeltsExamDetailByIdAndType(
    String id,
    IeltsTestType type,
  ) async {
    try {
      final IeltsTestDetail response = await _ieltsExamRemote
          .getIeltsExamDetailByIdAndType(id, type);

      return ApiResponse.success(
        data: response,
        statusCode: 200,
        message: 'Fetch IELTS exam detail by id $id and type $type successful',
      );
    } catch (e) {
      _logger.e(
        'Error fetching IELTS exam detail by id $id and type $type: $e',
      );
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }

  @override
  Future<ApiResponse<SubmissionDetail>> submitTest(SubmitExamData body) async {
    try {
      final submissionResponse = await _ieltsExamRemote.submitTest(body);
      _logger.d('Submission response: $submissionResponse');
      
      // Immediately get detailed result using the submission ID
      final submissionDetail = await _ieltsExamRemote.getSubmissionDetail(submissionResponse.id);
      _logger.d('Submission detail: $submissionDetail');
      
      return ApiResponse.success(
        data: submissionDetail,
        statusCode: 200,
        message: 'Submit IELTS test successful',
      );
    } catch (e) {
      _logger.e('Error submitting IELTS test: $e');
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }
}
