/// IELTS Task Type Enum
enum IELTSTask { task1, task2 }

extension IELTSTaskExtension on IELTSTask {
  String get displayName {
    switch (this) {
      case IELTSTask.task1:
        return 'Task 1';
      case IELTSTask.task2:
        return 'Task 2';
    }
  }

  String get icon {
    switch (this) {
      case IELTSTask.task1:
        return '📋';
      case IELTSTask.task2:
        return '✍️';
    }
  }

  String get description {
    switch (this) {
      case IELTSTask.task1:
        return 'Describe charts, graphs, and processes in a formal report style.';
      case IELTSTask.task2:
        return 'Develop a clear and well-structured essay in response to a specific question or issue.';
    }
  }

  /// API value for category parameter
  String get apiValue {
    switch (this) {
      case IELTSTask.task1:
        return 'task1';
      case IELTSTask.task2:
        return 'task2';
    }
  }
}

/// Task 1 Type Enum (Chart/Graph Types)
enum Task1Type { all, pieChart, barChart, mixedChart }

extension Task1TypeExtension on Task1Type {
  String get displayName {
    switch (this) {
      case Task1Type.all:
        return 'All';
      case Task1Type.pieChart:
        return 'Pie chart';
      case Task1Type.barChart:
        return 'Bar chart';
      case Task1Type.mixedChart:
        return 'Mixed chart';
    }
  }
}

enum WritingLevel { beginner, intermediate, advanced }

extension WritingLevelExtension on WritingLevel {
  String get displayName {
    switch (this) {
      case WritingLevel.beginner:
        return 'Beginner';
      case WritingLevel.intermediate:
        return 'Intermediate';
      case WritingLevel.advanced:
        return 'Advanced';
    }
  }

  String get icon {
    switch (this) {
      case WritingLevel.beginner:
        return '🌱';
      case WritingLevel.intermediate:
        return '⭐';
      case WritingLevel.advanced:
        return '👑';
    }
  }

  String get description {
    switch (this) {
      case WritingLevel.beginner:
        return 'Perfect for those just starting their English journey. Simple sentences and basic vocabulary.';
      case WritingLevel.intermediate:
        return 'For learners ready to tackle more complex sentences and varied vocabulary.';
      case WritingLevel.advanced:
        return 'Challenge yourself with sophisticated texts and professional vocabulary.';
    }
  }

  String get ieltsDescription {
    switch (this) {
      case WritingLevel.beginner:
        return 'Ideal for those starting IELTS Writing (estimated Band 5.0–6.0). Focuses on simple grammar, basic sentence structures, and common vocabulary.';
      case WritingLevel.intermediate:
        return 'Designed for learners targeting Band 6.5–7.0. Emphasizes paraphrasing, sentence variety, and task response.';
      case WritingLevel.advanced:
        return 'For those aiming for Band 8.0+. Focus on coherence, complex grammar, advanced vocabulary, and strong argument development.';
    }
  }

  String get bandScore {
    switch (this) {
      case WritingLevel.beginner:
        return 'Band 5.0–6.0';
      case WritingLevel.intermediate:
        return 'Band 6.5–7.0';
      case WritingLevel.advanced:
        return 'Band 8.0+';
    }
  }

  String get sentenceDescription {
    switch (this) {
      case WritingLevel.beginner:
        return 'Perfect for those just starting their English journey. Simple sentences and basic vocabulary.';
      case WritingLevel.intermediate:
        return 'For learners ready to tackle more complex sentences and varied vocabulary.';
      case WritingLevel.advanced:
        return 'Challenge yourself with sophisticated texts and professional expressions.';
    }
  }

  String get duration {
    switch (this) {
      case WritingLevel.beginner:
        return '15–20 min per lesson';
      case WritingLevel.intermediate:
        return '20–30 min per lesson';
      case WritingLevel.advanced:
        return '30–40 min per lesson';
    }
  }

  /// API value for level parameter
  String get apiValue {
    switch (this) {
      case WritingLevel.beginner:
        return 'beginner';
      case WritingLevel.intermediate:
        return 'intermediate';
      case WritingLevel.advanced:
        return 'advanced';
    }
  }
}

/// Content Type Enum
enum ContentType { emails, diaries, essays, articles, stories, reports }

extension ContentTypeExtension on ContentType {
  String get displayName {
    switch (this) {
      case ContentType.emails:
        return 'Emails';
      case ContentType.diaries:
        return 'Diaries';
      case ContentType.essays:
        return 'Essays';
      case ContentType.articles:
        return 'Articles';
      case ContentType.stories:
        return 'Stories';
      case ContentType.reports:
        return 'Reports';
    }
  }

  String get icon {
    switch (this) {
      case ContentType.emails:
        return '✉️';
      case ContentType.diaries:
        return '📘';
      case ContentType.essays:
        return '✏️';
      case ContentType.articles:
        return '📰';
      case ContentType.stories:
        return '📖';
      case ContentType.reports:
        return '📊';
    }
  }

  String get description {
    switch (this) {
      case ContentType.emails:
        return 'Business and personal correspondence';
      case ContentType.diaries:
        return 'Personal reflections and experiences';
      case ContentType.essays:
        return 'Academic and opinion pieces';
      case ContentType.articles:
        return 'News and magazine content';
      case ContentType.stories:
        return 'Short stories and narratives';
      case ContentType.reports:
        return 'Business and research reports';
    }
  }

  /// API value for category parameter
  String get apiValue {
    switch (this) {
      case ContentType.emails:
        return 'email';
      case ContentType.diaries:
        return 'diary';
      case ContentType.essays:
        return 'essay';
      case ContentType.articles:
        return 'article';
      case ContentType.stories:
        return 'story';
      case ContentType.reports:
        return 'report';
    }
  }
}

/// Exercise Status Enum
enum ExerciseStatus { notStarted, inProgress, completed, isNew }

extension ExerciseStatusExtension on ExerciseStatus {
  String get displayName {
    switch (this) {
      case ExerciseStatus.notStarted:
        return 'Not Started';
      case ExerciseStatus.inProgress:
        return 'In Progress';
      case ExerciseStatus.completed:
        return 'Completed';
      case ExerciseStatus.isNew:
        return 'New';
    }
  }
}

/// Exercise Topic Enum
enum ExerciseTopic {
  all,
  personalCommunication,
  everydayLife,
  transportationTravel,
  schoolEducation,
  workBusiness,
  publicServices,
  healthMedicine,
  shoppingMoney,
  foodDrink,
  entertainmentLeisure,
  natureEnvironment,
  scienceTechnology,
  cultureSociety,
  governmentPolitics,
  historyGeography,
  sportsFitness,
  artsLiterature,
  religionSpirituality,
  lawJustice,
}

extension ExerciseTopicExtension on ExerciseTopic {
  String get displayName {
    switch (this) {
      case ExerciseTopic.all:
        return 'All';
      case ExerciseTopic.personalCommunication:
        return 'Personal & Communication';
      case ExerciseTopic.everydayLife:
        return 'Everyday Life';
      case ExerciseTopic.transportationTravel:
        return 'Transportation & Travel';
      case ExerciseTopic.schoolEducation:
        return 'School & Education';
      case ExerciseTopic.workBusiness:
        return 'Work & Business';
      case ExerciseTopic.publicServices:
        return 'Public Services';
      case ExerciseTopic.healthMedicine:
        return 'Health & Medicine';
      case ExerciseTopic.shoppingMoney:
        return 'Shopping & Money';
      case ExerciseTopic.foodDrink:
        return 'Food & Drink';
      case ExerciseTopic.entertainmentLeisure:
        return 'Entertainment & Leisure';
      case ExerciseTopic.natureEnvironment:
        return 'Nature & Environment';
      case ExerciseTopic.scienceTechnology:
        return 'Science & Technology';
      case ExerciseTopic.cultureSociety:
        return 'Culture & Society';
      case ExerciseTopic.governmentPolitics:
        return 'Government & Politics';
      case ExerciseTopic.historyGeography:
        return 'History & Geography';
      case ExerciseTopic.sportsFitness:
        return 'Sports & Fitness';
      case ExerciseTopic.artsLiterature:
        return 'Arts & Literature';
      case ExerciseTopic.religionSpirituality:
        return 'Religion & Spirituality';
      case ExerciseTopic.lawJustice:
        return 'Law & Justice';
    }
  }
}

/// Sentence Category Enum - 20 categories for Sentence Writing
enum SentenceCategory {
  personalCommunication,
  everydayLife,
  transportationTravel,
  schoolEducation,
  workBusiness,
  publicServices,
  healthMedicine,
  shoppingMoney,
  foodDrink,
  entertainmentLeisure,
  natureEnvironment,
  scienceTechnology,
  cultureSociety,
  governmentPolitics,
  historyGeography,
  sportsFitness,
  artsLiterature,
  religionSpirituality,
  lawJustice,
  philosophyEthics,
}

extension SentenceCategoryExtension on SentenceCategory {
  String get displayName {
    switch (this) {
      case SentenceCategory.personalCommunication:
        return 'Personal & Communication';
      case SentenceCategory.everydayLife:
        return 'Everyday Life';
      case SentenceCategory.transportationTravel:
        return 'Transportation & Travel';
      case SentenceCategory.schoolEducation:
        return 'School & Education';
      case SentenceCategory.workBusiness:
        return 'Work & Business';
      case SentenceCategory.publicServices:
        return 'Public Services';
      case SentenceCategory.healthMedicine:
        return 'Health & Medicine';
      case SentenceCategory.shoppingMoney:
        return 'Shopping & Money';
      case SentenceCategory.foodDrink:
        return 'Food & Drink';
      case SentenceCategory.entertainmentLeisure:
        return 'Entertainment & Leisure';
      case SentenceCategory.natureEnvironment:
        return 'Nature & Environment';
      case SentenceCategory.scienceTechnology:
        return 'Science & Technology';
      case SentenceCategory.cultureSociety:
        return 'Culture & Society';
      case SentenceCategory.governmentPolitics:
        return 'Government & Politics';
      case SentenceCategory.historyGeography:
        return 'History & Geography';
      case SentenceCategory.sportsFitness:
        return 'Sports & Fitness';
      case SentenceCategory.artsLiterature:
        return 'Arts & Literature';
      case SentenceCategory.religionSpirituality:
        return 'Religion & Spirituality';
      case SentenceCategory.lawJustice:
        return 'Law & Justice';
      case SentenceCategory.philosophyEthics:
        return 'Philosophy & Ethics';
    }
  }

  String get icon {
    switch (this) {
      case SentenceCategory.personalCommunication:
        return '👤';
      case SentenceCategory.everydayLife:
        return '🏠';
      case SentenceCategory.transportationTravel:
        return '🚌';
      case SentenceCategory.schoolEducation:
        return '🎓';
      case SentenceCategory.workBusiness:
        return '💼';
      case SentenceCategory.publicServices:
        return '🏢';
      case SentenceCategory.healthMedicine:
        return '💊';
      case SentenceCategory.shoppingMoney:
        return '🛒';
      case SentenceCategory.foodDrink:
        return '🍽️';
      case SentenceCategory.entertainmentLeisure:
        return '🎬';
      case SentenceCategory.natureEnvironment:
        return '🍃';
      case SentenceCategory.scienceTechnology:
        return '🔬';
      case SentenceCategory.cultureSociety:
        return '👥';
      case SentenceCategory.governmentPolitics:
        return '🏛️';
      case SentenceCategory.historyGeography:
        return '🌍';
      case SentenceCategory.sportsFitness:
        return '⚽';
      case SentenceCategory.artsLiterature:
        return '🎨';
      case SentenceCategory.religionSpirituality:
        return '🙏';
      case SentenceCategory.lawJustice:
        return '⚖️';
      case SentenceCategory.philosophyEthics:
        return '⚖️';
    }
  }

  /// API value for category parameter
  String get apiValue {
    switch (this) {
      case SentenceCategory.personalCommunication:
        return 'personal-communication';
      case SentenceCategory.everydayLife:
        return 'everyday-life';
      case SentenceCategory.transportationTravel:
        return 'transportation-travel';
      case SentenceCategory.schoolEducation:
        return 'school-education';
      case SentenceCategory.workBusiness:
        return 'work-business';
      case SentenceCategory.publicServices:
        return 'public-services';
      case SentenceCategory.healthMedicine:
        return 'health-medicine';
      case SentenceCategory.shoppingMoney:
        return 'shopping-money';
      default:
        return 'everyday-life';
    }
  }
}
