import 'package:flutter/material.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/custom_main_appbar.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class ReadingPracticeScreen extends StatefulWidget {
  final String practiceId;

  const ReadingPracticeScreen({
    super.key,
    required this.practiceId,
  });

  @override
  State<ReadingPracticeScreen> createState() => _ReadingPracticeScreenState();
}

class _ReadingPracticeScreenState extends State<ReadingPracticeScreen> {
  late List<ReadingPassage> _passages;
  int _currentPassageIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadReadingData();
  }

  void _loadReadingData() {
    // Mock data - in real app, this would load from API or local storage
    _passages = [
      ReadingPassage(
        id: 1,
        title: 'The History of Coffee',
        content: '''Coffee, one of the world's most popular beverages, has a rich and complex history that spans centuries and continents. The story of coffee begins in Ethiopia, where legend has it that a goat herder named Kaldi discovered the energizing effects of coffee beans around 850 AD.

According to this popular legend, Kaldi noticed that his goats became unusually energetic and playful after eating berries from a particular plant. Curious about these berries, he decided to try them himself and experienced a similar burst of energy. He then brought these berries to a nearby monastery, where monks were struggling to stay awake during long prayer sessions. The monks discovered that when they brewed the berries into a drink, they could remain alert throughout their religious duties.

From Ethiopia, coffee cultivation spread to the Arab world, particularly to Yemen. By the 15th century, coffee had become so popular in the Middle East that coffeehouses began to appear in cities like Mecca, Cairo, and Damascus. These coffeehouses became known as "schools of the wise" and served as important social and intellectual hubs where scholars, poets, and merchants gathered to discuss philosophy, politics, and business.

Coffee eventually reached Europe through Venetian merchants who had contact with the Ottoman Empire. By the 17th century, coffee had become fashionable among European aristocracy and intellectuals. The first European coffeehouse opened in Venice in 1645, followed by coffeehouses in other major cities like Oxford, London, and Paris. These establishments played a crucial role in the intellectual development of Europe, serving as meeting places for scientists, writers, and political thinkers during the Enlightenment.

The arrival of coffee in the Americas came with European colonization. Dutch traders introduced coffee cultivation to Java and other parts of the Dutch East Indies in the late 17th century. The Spanish brought coffee to the Caribbean and Central America in the 18th century, where ideal climate conditions allowed for successful cultivation. Today, countries like Brazil, Colombia, and Vietnam are among the world's largest coffee producers.

The industrial revolution of the 19th and 20th centuries transformed coffee from a luxury item into a commodity accessible to the masses. The invention of the coffee percolator in the 1860s, instant coffee in 1901, and the espresso machine in the early 1900s all contributed to making coffee preparation faster and more convenient. The rise of coffee chains in the late 20th century, beginning with Starbucks in 1971, transformed coffee consumption patterns and turned coffeeshops into popular meeting places once again.''',
        questions: [
          ReadingQuestion(
            id: 1,
            question: 'According to the legend, what did Kaldi discover about coffee berries?',
            options: [
              'They came from a specific monastery',
              'They had energizing effects on animals',
              'They were originally grown in Yemen',
              'They were used in religious ceremonies'
            ],
            correctAnswer: 1,
          ),
          ReadingQuestion(
            id: 2,
            question: 'What were Middle Eastern coffeehouses called?',
            options: [
              'Libraries of knowledge',
              'Schools of the wise',
              'Houses of merchants',
              'Temples of philosophy'
            ],
            correctAnswer: 1,
          ),
          ReadingQuestion(
            id: 3,
            question: 'When did the first European coffeehouse open?',
            options: [
              '1600',
              '1645',
              '1700',
              '1750'
            ],
            correctAnswer: 1,
          ),
        ],
      ),
      ReadingPassage(
        id: 2,
        title: 'Climate Change and Global Temperature Rise',
        content: '''Climate change, characterized by long-term shifts in global temperatures and weather patterns, has become one of the most pressing challenges of our time. Scientific consensus indicates that the primary cause of contemporary climate change is the emission of greenhouse gases, particularly carbon dioxide (CO₂), resulting from human activities such as burning fossil fuels, deforestation, and industrial processes.

The Earth's climate system operates through a delicate balance of energy exchange between the atmosphere, oceans, and land. The greenhouse effect, a natural phenomenon, keeps the planet warm enough to sustain life. However, the concentration of greenhouse gases has increased significantly since the Industrial Revolution, intensifying this natural effect and leading to what scientists refer to as "global warming."

Over the past century, global temperatures have risen by approximately 1.1°C. While this may seem small, it has already triggered significant changes in the Earth's climate system. Rising temperatures lead to thermal expansion of ocean water and the melting of glaciers and polar ice sheets, resulting in a steady rise in sea levels. This phenomenon poses a serious threat to coastal communities and island nations.

The consequences of climate change extend far beyond rising sea levels and temperatures. Changes in precipitation patterns have led to severe droughts in some regions while increasing the frequency of intense rainfall and flooding in others. Wildlife habitats are being destroyed or altered, leading to species extinction at rates not seen since the extinction of the dinosaurs. Agricultural productivity is being affected, threatening global food security.

Ocean acidification is another critical consequence of climate change. As the ocean absorbs excess CO₂ from the atmosphere, it becomes more acidic. This acidification threatens marine ecosystems, particularly corals and shellfish-producing animals, which depend on alkaline conditions to build their shells and skeletons. The disruption of marine ecosystems can have cascading effects throughout the food chain.

Addressing climate change requires a multifaceted approach. Transitioning to renewable energy sources such as solar and wind power is essential. Improving energy efficiency in buildings and transportation, protecting and restoring forests, and developing sustainable agriculture practices are also crucial steps. International cooperation, as evidenced by agreements like the Paris Climate Agreement, demonstrates the global commitment to addressing this challenge, though considerable effort remains to meet these ambitious climate targets.''',
        questions: [
          ReadingQuestion(
            id: 1,
            question: 'What is the primary cause of contemporary climate change?',
            options: [
              'Natural solar cycles',
              'Volcanic eruptions',
              'Emission of greenhouse gases from human activities',
              'Changes in ocean currents'
            ],
            correctAnswer: 2,
          ),
          ReadingQuestion(
            id: 2,
            question: 'By how much has global temperature risen over the past century?',
            options: [
              '0.5°C',
              '1.1°C',
              '2.0°C',
              '3.5°C'
            ],
            correctAnswer: 1,
          ),
          ReadingQuestion(
            id: 3,
            question: 'Which of the following is NOT mentioned as a consequence of climate change?',
            options: [
              'Rising sea levels',
              'Ocean acidification',
              'Increased CO₂ in the atmosphere',
              'Reduction in the rate of species extinction'
            ],
            correctAnswer: 3,
          ),
        ],
      ),
    ];
  }

  void _onAnswerSelected(int questionId, int selectedOptionIndex) {
    setState(() {
      final passage = _passages[_currentPassageIndex];
      final questionIndex = passage.questions.indexWhere((q) => q.id == questionId);
      if (questionIndex != -1) {
        passage.questions[questionIndex] = passage.questions[questionIndex].copyWith(
          userAnswer: selectedOptionIndex,
        );
      }
    });
  }

  void _nextPassage() {
    if (_currentPassageIndex < _passages.length - 1) {
      setState(() {
        _currentPassageIndex++;
      });
    }
  }

  void _previousPassage() {
    if (_currentPassageIndex > 0) {
      setState(() {
        _currentPassageIndex--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentPassage = _passages[_currentPassageIndex];
    final completedQuestions = currentPassage.questions.where((q) => q.userAnswer != null).length;
    final totalQuestions = currentPassage.questions.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Reading Practice',
        backgroundColor: AppColors.red.withOpacity(0.2),
        foregroundColor: AppColors.black,
        titleColor: AppColors.black,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Progress indicator
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Passage ${_currentPassageIndex + 1} of ${_passages.length}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        'Questions: $completedQuestions/$totalQuestions',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.red.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: completedQuestions / totalQuestions,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.red,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Reading passage and questions
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Passage title
                  Text(
                    currentPassage.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Passage content
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      border: Border.all(
                        color: AppColors.border,
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      currentPassage.content,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.6,
                        color: AppColors.textPrimary,
                      ),
                      textAlign: TextAlign.justify,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Questions
                  Text(
                    'Answer the following questions:',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  ...currentPassage.questions.asMap().entries.map((entry) {
                    final questionIndex = entry.key;
                    final question = entry.value;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Question ${questionIndex + 1}: ${question.question}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...question.options.asMap().entries.map((optionEntry) {
                            final optionIndex = optionEntry.key;
                            final optionText = optionEntry.value;
                            final isSelected = question.userAnswer == optionIndex;
                            final isCorrect = optionIndex == question.correctAnswer;

                            return GestureDetector(
                              onTap: () => _onAnswerSelected(question.id, optionIndex),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? (isCorrect ? AppColors.green.withOpacity(0.2) : AppColors.red.withOpacity(0.2))
                                      : Colors.white,
                                  border: Border.all(
                                    color: isSelected
                                        ? (isCorrect ? AppColors.green : AppColors.red)
                                        : AppColors.border,
                                    width: 2,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected
                                              ? (isCorrect ? AppColors.green : AppColors.red)
                                              : AppColors.border,
                                          width: 2,
                                        ),
                                      ),
                                      child: isSelected
                                          ? Center(
                                              child: Container(
                                                width: 12,
                                                height: 12,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: isCorrect ? AppColors.green : AppColors.red,
                                                ),
                                              ),
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        optionText,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: isSelected
                                              ? (isCorrect ? AppColors.green : AppColors.red)
                                              : AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 24),

                  // Navigation buttons
                  Row(
                    children: [
                      if (_currentPassageIndex > 0)
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _previousPassage,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.border,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Previous',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      if (_currentPassageIndex > 0) const SizedBox(width: 12),
                      if (_currentPassageIndex < _passages.length - 1)
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _nextPassage,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.red,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Next',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      if (_currentPassageIndex == _passages.length - 1)
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              // Submit answers
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Practice completed!'),
                                  backgroundColor: AppColors.green,
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.green,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Submit',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReadingPassage {
  final int id;
  final String title;
  final String content;
  final List<ReadingQuestion> questions;

  ReadingPassage({
    required this.id,
    required this.title,
    required this.content,
    required this.questions,
  });

  ReadingPassage copyWith({
    int? id,
    String? title,
    String? content,
    List<ReadingQuestion>? questions,
  }) {
    return ReadingPassage(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      questions: questions ?? this.questions,
    );
  }
}

class ReadingQuestion {
  final int id;
  final String question;
  final List<String> options;
  final int correctAnswer;
  final int? userAnswer;

  ReadingQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswer,
    this.userAnswer,
  });

  ReadingQuestion copyWith({
    int? id,
    String? question,
    List<String>? options,
    int? correctAnswer,
    int? userAnswer,
  }) {
    return ReadingQuestion(
      id: id ?? this.id,
      question: question ?? this.question,
      options: options ?? this.options,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      userAnswer: userAnswer ?? this.userAnswer,
    );
  }
}
