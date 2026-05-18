import 'package:ielts_learning/models/ielts_test_detail_model.dart';

class QuestionContext {
  static bool shouldShowContextRight({
    required List<Question> questions,
    required int currentIndex,
  }) {
    if (currentIndex < 0 || currentIndex >= questions.length) return false;

    final currentContext = questions[currentIndex].content.context_right.trim();
    if (currentContext.isEmpty) return false;
    if (currentIndex == 0) return true;

    final previousContext =
        questions[currentIndex - 1].content.context_right.trim();
    return currentContext != previousContext;
  }

  static bool shouldShowContextLeft({
    required List<Question> questions,
    required int currentIndex,
  }) {
    if (currentIndex < 0 || currentIndex >= questions.length) return false;

    final currentQuestion = questions[currentIndex];
    final currentContext = currentQuestion.content.context_left.trim();
    if (currentContext.isEmpty) return false;

    // For Reading: Only show context_left at the first question of each section
    final currentSection = currentQuestion.section;

    // Check if this is the first question in the section
    if (currentIndex == 0) return true;

    final previousQuestion = questions[currentIndex - 1];
    final previousSection = previousQuestion.section;

    // Show context if we're entering a new section
    return currentSection != previousSection;
  }

  static Map<String, int> getContextQuestionRange({
    required List<Question> questions,
    required int currentIndex,
  }) {
    if (currentIndex < 0 || currentIndex >= questions.length) {
      return {'start': 0, 'end': 0};
    }

    final currentContext = questions[currentIndex].content.context_right.trim();
    if (currentContext.isEmpty) return {'start': 0, 'end': 0};

    int startIndex = currentIndex;
    while (startIndex > 0) {
      final prevContext =
          questions[startIndex - 1].content.context_right.trim();
      if (prevContext != currentContext) break;
      startIndex--;
    }

    int endIndex = currentIndex;
    while (endIndex < questions.length - 1) {
      final nextContext = questions[endIndex + 1].content.context_right.trim();
      if (nextContext != currentContext) break;
      endIndex++;
    }

    return {
      'start': questions[startIndex].order,
      'end': questions[endIndex].order,
    };
  }
}
