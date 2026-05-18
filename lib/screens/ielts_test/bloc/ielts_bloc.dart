import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/core/base/api_response.dart';
import 'package:ielts_learning/data/repositories/ielts_repository.dart';
import 'package:ielts_learning/models/enums/ielts_test_type.dart';
import 'package:ielts_learning/models/ielts_exam_model.dart';
import 'package:ielts_learning/models/ielts_test_detail_model.dart';
import 'package:ielts_learning/models/ielts_submission_model.dart';
import 'package:injectable/injectable.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:logger/logger.dart';

part 'ielts_bloc.freezed.dart';
part 'ielts_event.dart';
part 'ielts_state.dart';

@injectable
class IeltsBloc extends Bloc<IeltsEvent, IeltsState> {
  final IeltsRepository _ieltsRepository;
  final Logger _logger;

  IeltsBloc(this._ieltsRepository, this._logger) : super(const IeltsState()) {
    on<IeltsEvent>((event, emit) async {
      switch (event) {
        case _GetAllIeltsExam _:
          await _onGetAllIeltsExam(emit);
          break;
        case _GetCurrentIeltsExamByType event:
          await _onGetIeltsExamByType(emit, event.type);
          break;
        case _GetCurrentIeltsExamDetailByIdAndType event:
          await _onGetIeltsExamDetailByIdAndType(emit, event.id, event.type);
          break;
        case _GoToQuestion event:
          _onGoToQuestion(emit, event.questionIndex);
          break;
        case _GoToSection event:
          _onGoToSection(emit, event.section);
          break;
        case _UpdateAnswer event:
          _onUpdateAnswer(emit, event.questionIndex, event.answer);
          break;
        case _SubmitTest event:
          await _onSubmitTest(emit, event.id, event.type, event.userAnswers);
          break;
        case _ClearAnswers _:
          _onClearAnswers(emit);
          break;
      }
    });
  }

  Future<void> _onGetAllIeltsExam(Emitter<IeltsState> emit) async {
    try {
      emit(state.copyWith(isLoading: true));

      final response = await _ieltsRepository.getAllIeltsExam();

      response.fold(
        onSuccess: (success) {
          emit(state.copyWith(isLoading: false, allExamsIelts: success.data));
        },
        onFailure: (failure) {
          emit(state.copyWith(isLoading: false, failure: failure));
        },
      );
    } catch (e) {
      _logger.e('Get all IELTS exam failed: $e');
      emit(
        state.copyWith(
          isLoading: false,
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  Future<void> _onGetIeltsExamByType(
    Emitter<IeltsState> emit,
    IeltsTestType type,
  ) async {
    try {
      emit(state.copyWith(isLoading: true));

      final response = await _ieltsRepository.getAllIeltsExamByType(type);

      response.fold(
        onSuccess: (success) {
          emit(
            state.copyWith(isLoading: false, examIeltsCurrent: success.data),
          );
        },
        onFailure: (failure) {
          emit(state.copyWith(isLoading: false, failure: failure));
        },
      );
    } catch (e) {
      _logger.e('Get current IELTS exam failed: $e');
      emit(
        state.copyWith(
          isLoading: false,
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  Future<void> _onGetIeltsExamDetailByIdAndType(
    Emitter<IeltsState> emit,
    String id,
    IeltsTestType type,
  ) async {
    try {
      emit(state.copyWith(isLoading: true));

      final response = await _ieltsRepository.getIeltsExamDetailByIdAndType(
        id,
        type,
      );

      response.fold(
        onSuccess: (success) {
          emit(
            state.copyWith(
              isLoading: false,
              examIeltsCurrentDetail: success.data,
            ),
          );
          _logger.i('Get current IELTS exam detail success: ${success.data}');
        },
        onFailure: (failure) {
          emit(state.copyWith(isLoading: false, failure: failure));
        },
      );
    } catch (e) {
      _logger.e('Get current IELTS exam detail failed: $e');
      emit(
        state.copyWith(
          isLoading: false,
          failure: Failure(message: e.toString(), statusCode: 500),
        ),
      );
    }
  }

  void _onGoToQuestion(Emitter<IeltsState> emit, int questionIndex) {
    if (state.examIeltsCurrentDetail == null) return;

    final questions = state.examIeltsCurrentDetail!.questions;
    if (questionIndex >= 0 && questionIndex < questions.length) {
      final question = questions[questionIndex];
      emit(
        state.copyWith(
          currentQuestionIndex: questionIndex,
          currentSection: question.section,
        ),
      );
    }
  }

  void _onGoToSection(Emitter<IeltsState> emit, int section) {
    if (state.examIeltsCurrentDetail == null) return;

    final questions = state.examIeltsCurrentDetail!.questions;
    final firstQuestionIndex = questions.indexWhere(
      (q) => q.section == section,
    );

    if (firstQuestionIndex != -1) {
      emit(
        state.copyWith(
          currentSection: section,
          currentQuestionIndex: firstQuestionIndex,
        ),
      );
    }
  }

  void _onUpdateAnswer(
    Emitter<IeltsState> emit,
    int questionIndex,
    String answer,
  ) {
    if (state.examIeltsCurrentDetail == null) return;

    final questions = state.examIeltsCurrentDetail!.questions;
    if (questionIndex < 0 || questionIndex >= questions.length) return;

    final question = questions[questionIndex];
    final updatedAnswers = List<UserAnswer>.from(state.userAnswers);

    // tìm kiếm xem đã có câu trả lời cho câu hỏi này chưa, nếu có thì cập nhật, nếu chưa thì thêm mới
    final existingIndex = updatedAnswers.indexWhere(
      (a) => a.questionId == question.id,
    );

    // cập nhật câu trả lời nếu đã tồn tại, thêm mới nếu chưa tồn tại
    if (existingIndex != -1) {
      updatedAnswers[existingIndex] = UserAnswer(
        questionId: question.id,
        answer: answer,
      );
    } else {
      updatedAnswers.add(UserAnswer(questionId: question.id, answer: answer));
    }
    _logger.i('Updated answers: $updatedAnswers');
    emit(state.copyWith(userAnswers: updatedAnswers));
  }

  Future<void> _onSubmitTest(
    Emitter<IeltsState> emit,
    String id,
    IeltsTestType type,
    List<UserAnswer> userAnswers,
  ) async {
    try {
      emit(state.copyWith(isTestSubmitting: true));
      _logger.i('Test submitted with answers: ${state.userAnswers}');
      final body = SubmitExamData(testId: id, answers: userAnswers);
      final response = await _ieltsRepository.submitTest(body);
      response.fold(
        onSuccess: (success) {
          if (!emit.isDone) {
            emit(
              state.copyWith(
                isTestSubmitting: false,
                isTestSubmitted: true,
                submissionDetail: success.data,
              ),
            );
          }
          _logger.i('Test submission success: ${success.data}');
        },
        onFailure: (failure) {
          if (!emit.isDone) {
            emit(state.copyWith(isTestSubmitting: false, failure: failure));
          }
        },
      );
    } catch (e) {
      _logger.e('Test submission failed: $e');
      if (!emit.isDone) {
        emit(
          state.copyWith(
            failure: Failure(message: e.toString(), statusCode: 500),
            isTestSubmitting: false,
            isTestSubmitted: false,
          ),
        );
      }
    }
  }

  void _onClearAnswers(Emitter<IeltsState> emit) {
    _logger.i('Clearing all user answers');
    emit(
      state.copyWith(
        userAnswers: [],
        currentQuestionIndex: 0,
        currentSection: 1,
        isTestStarted: false,
        isTestSubmitted: false,
        isTestSubmitting: false,
        testStartTime: null,
        testEndTime: null,
        currentQuestions: null,
      ),
    );
  }
}
