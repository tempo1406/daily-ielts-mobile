enum AppRouter {
  splash('/splash'),
  onboarding('/onboarding'),
  login('/login'),
  register('/register'),
  main('/'),
  profile('/profile'),
  practice('/practice'),
  listeningIelts('/listening-ielts'),
  listeningIeltsPreview('/listening-ielts/preview'),
  listeningIeltsPassage('/listening-ielts/passage/:testId'),
  listeningIeltsResult('/listening-ielts/result'),
  readingIelts('/reading-ielts'),
  readingIeltsPreview('/reading-ielts/preview'),
  readingIeltsPassage('/reading-ielts/passage/:testId'),
  readingIeltsResult('/reading-ielts/result'),
  writingIelts('/writing-ielts'),
  writingIeltsPreview('/writing-ielts/preview'),
  writingIeltsPassage('/writing-ielts/passage/:testId'),
  writingIeltsResult('/writing-ielts/result'),
  listeningPractice('/listening-practice'),
  listeningPracticeCategories('/listening-categories'),
  listeningPracticeSessions('/listening-sessions/:categoryId'),
  listeningPracticeQuestions('/listening-questions/:lessonId'),
  writingPractice('/writing-practice/:practiceId'),
  writingPracticeOverview('/writing-practice/overview'),
  writingPracticeParagraph('/writing-practice/paragraph'),
  writingPracticeSentence('/writing-practice/sentence'),
  writingPracticeIelts('/writing-practice/ielts'),
  flashcardCollections('/flashcard-collections'),
  flashcardDetail('/flashcard-collections/:collectionId'),
  speakingTest('/speaking');

  final String path;
  const AppRouter(this.path);

  String buildPath({Map<String, String>? params}) {
    var finalPath = path;
    params?.forEach((key, value) {
      finalPath = finalPath.replaceAll(':$key', value);
    });
    return finalPath;
  }
}
