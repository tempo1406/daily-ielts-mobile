class TextComparisonResult {
  final bool isCorrect;
  final double score; // 0.0 to 100.0
  final String feedback;
  final List<String> differences;

  const TextComparisonResult({
    required this.isCorrect,
    required this.score,
    required this.feedback,
    required this.differences,
  });
}

class TextComparisonHelper {
  /// Compare user answer with correct answer using multiple criteria
  static TextComparisonResult compareTexts(String userAnswer, String correctAnswer) {
    final normalizedUser = _normalizeText(userAnswer);
    final normalizedCorrect = _normalizeText(correctAnswer);

    // Exact match
    if (normalizedUser == normalizedCorrect) {
      return const TextComparisonResult(
        isCorrect: true,
        score: 100.0,
        feedback: 'Perfect! ✅',
        differences: [],
      );
    }

    // Calculate similarity using multiple methods
    final levenshteinScore = _calculateLevenshteinSimilarity(normalizedUser, normalizedCorrect);
    final wordSimilarityScore = _calculateWordSimilarity(normalizedUser, normalizedCorrect);
    final overallScore = (levenshteinScore + wordSimilarityScore) / 2;

    // Determine if answer is acceptable
    final isCorrect = overallScore >= 80.0; // 80% threshold for correct
    
    // Generate feedback
    final feedback = _generateFeedback(normalizedUser, normalizedCorrect, overallScore, isCorrect);
    final differences = _findDifferences(normalizedUser, normalizedCorrect);

    return TextComparisonResult(
      isCorrect: isCorrect,
      score: overallScore,
      feedback: feedback,
      differences: differences,
    );
  }

  /// Normalize text for comparison
  static String _normalizeText(String text) {
    return text
        .toLowerCase()
        .trim()
        // Remove most punctuation but keep apostrophes
        .replaceAll(',', '')
        .replaceAll('.', '')
        .replaceAll('!', '')
        .replaceAll('?', '')
        .replaceAll(';', '')
        .replaceAll(':', '')
        // Remove extra whitespace
        .replaceAll(RegExp(r'\s+'), ' ')
        // Handle common variations
        .replaceAll('cannot', 'can not')
        .replaceAll("won't", 'will not')
        .replaceAll("can't", 'can not')
        .replaceAll("don't", 'do not')
        .replaceAll("doesn't", 'does not')
        .replaceAll("isn't", 'is not')
        .replaceAll("aren't", 'are not');
  }

  /// Calculate similarity using Levenshtein distance
  static double _calculateLevenshteinSimilarity(String s1, String s2) {
    if (s1.isEmpty && s2.isEmpty) return 100.0;
    if (s1.isEmpty || s2.isEmpty) return 0.0;

    final distance = _levenshteinDistance(s1, s2);
    final maxLength = s1.length > s2.length ? s1.length : s2.length;
    final similarity = (1.0 - distance / maxLength) * 100;
    
    return similarity.clamp(0.0, 100.0);
  }

  /// Calculate word-level similarity
  static double _calculateWordSimilarity(String s1, String s2) {
    final words1 = s1.split(' ').where((w) => w.isNotEmpty).toList();
    final words2 = s2.split(' ').where((w) => w.isNotEmpty).toList();

    if (words1.isEmpty && words2.isEmpty) return 100.0;
    if (words1.isEmpty || words2.isEmpty) return 0.0;

    int matchedWords = 0;
    final usedIndices = <int>{};

    for (final word1 in words1) {
      for (int i = 0; i < words2.length; i++) {
        if (usedIndices.contains(i)) continue;
        
        final word2 = words2[i];
        if (_areWordsSimilar(word1, word2)) {
          matchedWords++;
          usedIndices.add(i);
          break;
        }
      }
    }

    final maxWords = words1.length > words2.length ? words1.length : words2.length;
    return (matchedWords / maxWords) * 100;
  }

  /// Check if two words are similar (handles typos)
  static bool _areWordsSimilar(String word1, String word2) {
    if (word1 == word2) return true;
    
    // Allow one character difference for words longer than 3 characters
    if (word1.length > 3 && word2.length > 3) {
      final distance = _levenshteinDistance(word1, word2);
      return distance <= 1;
    }
    
    return false;
  }

  /// Calculate Levenshtein distance between two strings
  static int _levenshteinDistance(String s1, String s2) {
    final len1 = s1.length;
    final len2 = s2.length;

    final matrix = List.generate(
      len1 + 1,
      (i) => List.filled(len2 + 1, 0),
    );

    for (int i = 0; i <= len1; i++) {
      matrix[i][0] = i;
    }

    for (int j = 0; j <= len2; j++) {
      matrix[0][j] = j;
    }

    for (int i = 1; i <= len1; i++) {
      for (int j = 1; j <= len2; j++) {
        final cost = s1[i - 1] == s2[j - 1] ? 0 : 1;
        
        matrix[i][j] = [
          matrix[i - 1][j] + 1,     // deletion
          matrix[i][j - 1] + 1,     // insertion
          matrix[i - 1][j - 1] + cost, // substitution
        ].reduce((a, b) => a < b ? a : b);
      }
    }

    return matrix[len1][len2];
  }

  /// Generate feedback message based on comparison results
  static String _generateFeedback(String userAnswer, String correctAnswer, double score, bool isCorrect) {
    if (isCorrect) {
      if (score == 100.0) {
        return 'Perfect! ✅';
      } else if (score >= 95.0) {
        return 'Excellent! Minor differences only. ✅';
      } else {
        return 'Good job! Close enough. ✅';
      }
    } else {
      if (score >= 60.0) {
        return 'Almost there! Check your spelling and try again. 🔄';
      } else if (score >= 30.0) {
        return 'Some words are correct, but please review. 🔄';
      } else {
        return 'Try listening again. Correct answer: $correctAnswer ❌';
      }
    }
  }

  /// Find specific differences between texts
  static List<String> _findDifferences(String userAnswer, String correctAnswer) {
    final differences = <String>[];
    final userWords = userAnswer.split(' ');
    final correctWords = correctAnswer.split(' ');

    // Find missing words
    for (final correctWord in correctWords) {
      if (!userWords.contains(correctWord)) {
        differences.add('Missing word: "$correctWord"');
      }
    }

    // Find extra words
    for (final userWord in userWords) {
      if (!correctWords.contains(userWord)) {
        differences.add('Extra word: "$userWord"');
      }
    }

    return differences;
  }

  /// Check if answer contains key content words (ignoring articles, prepositions)
  static bool containsKeyWords(String userAnswer, String correctAnswer) {
    const ignoredWords = {
      'a', 'an', 'the', 'is', 'are', 'was', 'were', 'be', 'been', 'being',
      'have', 'has', 'had', 'do', 'does', 'did', 'will', 'would', 'could',
      'should', 'may', 'might', 'can', 'must', 'shall', 'in', 'on', 'at',
      'by', 'for', 'with', 'to', 'of', 'from', 'up', 'down', 'out', 'off',
      'over', 'under', 'again', 'further', 'then', 'once'
    };

    final normalizedUser = _normalizeText(userAnswer);
    final normalizedCorrect = _normalizeText(correctAnswer);

    final userKeyWords = normalizedUser
        .split(' ')
        .where((word) => word.isNotEmpty && !ignoredWords.contains(word))
        .toSet();

    final correctKeyWords = normalizedCorrect
        .split(' ')
        .where((word) => word.isNotEmpty && !ignoredWords.contains(word))
        .toSet();

    if (correctKeyWords.isEmpty) return true;

    final matchedKeyWords = userKeyWords.intersection(correctKeyWords);
    return matchedKeyWords.length / correctKeyWords.length >= 0.7; // 70% of key words
  }
}