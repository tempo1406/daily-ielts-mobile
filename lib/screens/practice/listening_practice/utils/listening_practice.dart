class ListeningPracticeUtils {
  bool isAnswerCorrect(String userAnswer, String correctAnswer) {
    return normalizeText(userAnswer) == normalizeText(correctAnswer);
  }

  String normalizeText(String text) {
    return text.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), '').trim();
  }

  /// Get hint by adding the next correct word to user's answer
  String getHint(String userAnswer, String correctAnswer) {
    final userWords = userAnswer.trim().split(RegExp(r'\s+'));
    final correctWords = correctAnswer.trim().split(RegExp(r'\s+'));

    // Remove empty strings
    final filteredUserWords = userWords.where((w) => w.isNotEmpty).toList();
    final filteredCorrectWords =
        correctWords.where((w) => w.isNotEmpty).toList();

    // If user answer is empty, return first word
    if (filteredUserWords.isEmpty) {
      return filteredCorrectWords.isNotEmpty ? filteredCorrectWords[0] : '';
    }

    // Find how many correct words user has entered
    int correctCount = 0;
    for (
      int i = 0;
      i < filteredUserWords.length && i < filteredCorrectWords.length;
      i++
    ) {
      final userWord = filteredUserWords[i].toLowerCase().replaceAll(
        RegExp(r'[^\w]'),
        '',
      );
      final correctWord = filteredCorrectWords[i].toLowerCase().replaceAll(
        RegExp(r'[^\w]'),
        '',
      );

      if (userWord == correctWord) {
        correctCount++;
      } else {
        // Stop at first incorrect word
        break;
      }
    }

    // If all current words are correct and there are more words, add the next one
    if (correctCount == filteredUserWords.length &&
        correctCount < filteredCorrectWords.length) {
      return '${userAnswer.trim()} ${filteredCorrectWords[correctCount]}';
    }

    // If current word is incorrect, replace it with correct one
    if (correctCount < filteredUserWords.length &&
        correctCount < filteredCorrectWords.length) {
      final correctedWords = filteredCorrectWords.sublist(0, correctCount + 1);
      return correctedWords.join(' ');
    }

    // User has completed all words correctly
    return userAnswer;
  }

  List<Map<String, dynamic>> getWordComparison(
    String userAnswer,
    String correctAnswer,
  ) {
    final userWords = userAnswer.trim().toLowerCase().split(RegExp(r'\s+'));
    final correctWords = correctAnswer.trim().toLowerCase().split(
      RegExp(r'\s+'),
    );

    List<Map<String, dynamic>> result = [];
    bool foundError = false;

    for (int i = 0; i < correctWords.length; i++) {
      final word = correctWords[i];
      final normalizedWord = word.replaceAll(RegExp(r'[^\w]'), '');

      bool isCorrect = false;
      bool isMissing = i >= userWords.length;

      if (!foundError && i < userWords.length) {
        final userWord = userWords[i].replaceAll(RegExp(r'[^\w]'), '');
        isCorrect = normalizedWord == userWord;

        // If this word is incorrect, mark that we found an error
        if (!isCorrect) {
          foundError = true;
        }
      } else if (foundError) {
        // Don't check remaining words after finding an error
        isMissing = true;
      }

      result.add({
        'word': isCorrect ? word : '****',
        'isCorrect': isCorrect,
        'isMissing': isMissing,
      });
    }

    return result;
  }
}
