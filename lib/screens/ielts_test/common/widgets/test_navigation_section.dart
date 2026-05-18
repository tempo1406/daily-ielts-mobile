import 'package:flutter/material.dart';
import 'package:ielts_learning/models/ielts_test_detail_model.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/test_progress_indicator.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/passage_section_tabs.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/passage_question_navigator.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class TestNavigationSection extends StatefulWidget {
  // Data
  final List<Question> questions;
  final List<UserAnswer> userAnswers;
  final int currentQuestionIndex;
  final int currentSection;

  // Callbacks
  final Function(int) onSectionChanged;
  final Function(int) onQuestionTap;

  // UI Customization
  final Color? activeBackgroundColor;
  final Color? inactiveBackgroundColor;
  final Color? activeBorderColor;
  final Color? inactiveBorderColor;
  final Color? activeTextColor;
  final Color? inactiveTextColor;
  final Color? activeProgressColor;
  final Color? inactiveProgressColor;
  final Color? activeProgressBackgroundColor;
  final Color? inactiveProgressBackgroundColor;

  // Control options
  final bool showGlobalOrder;
  final bool showSectionTabs;
  final bool showProgressIndicator;

  const TestNavigationSection({
    super.key,
    required this.questions,
    required this.userAnswers,
    required this.currentQuestionIndex,
    required this.currentSection,
    required this.onSectionChanged,
    required this.onQuestionTap,
    this.activeBackgroundColor,
    this.inactiveBackgroundColor,
    this.activeBorderColor,
    this.inactiveBorderColor,
    this.activeTextColor,
    this.inactiveTextColor,
    this.activeProgressColor,
    this.inactiveProgressColor,
    this.activeProgressBackgroundColor,
    this.inactiveProgressBackgroundColor,
    this.showGlobalOrder = true,
    this.showSectionTabs = true,
    this.showProgressIndicator = true,
  });

  @override
  State<TestNavigationSection> createState() => _TestNavigationSectionState();
}

class _TestNavigationSectionState extends State<TestNavigationSection> {
  late ScrollController questionListController;

  @override
  void initState() {
    super.initState();
    questionListController = ScrollController();
  }

  @override
  void dispose() {
    questionListController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(TestNavigationSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Auto scroll when current question changes
    if (oldWidget.currentQuestionIndex != widget.currentQuestionIndex ||
        oldWidget.currentSection != widget.currentSection) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToCurrentQuestionInNavigator();
      });
    }
  }

  List<int> get sections {
    return widget.questions.map((q) => q.section).toSet().toList()..sort();
  }

  List<Question> get currentSectionQuestions {
    return widget.questions
        .where((q) => q.section == widget.currentSection)
        .toList();
  }

  List<int> get currentSectionQuestionIndices {
    List<int> indices = [];
    for (int i = 0; i < widget.questions.length; i++) {
      if (widget.questions[i].section == widget.currentSection) {
        indices.add(i);
      }
    }
    return indices;
  }

  int get currentQuestionRelativeIndex {
    final sectionIndices = currentSectionQuestionIndices;
    return sectionIndices.indexOf(widget.currentQuestionIndex);
  }

  List<UserAnswer> _getCurrentSectionUserAnswers() {
    final sectionQuestions =
        widget.questions
            .where((q) => q.section == widget.currentSection)
            .toList();

    return widget.userAnswers
        .where(
          (answer) => sectionQuestions.any((q) => q.id == answer.questionId),
        )
        .toList();
  }

  void _scrollToCurrentQuestionInNavigator() {
    if (questionListController.hasClients) {
      final relativeIndex = currentQuestionRelativeIndex;
      if (relativeIndex >= 0) {
        // Calculate the position to scroll to
        final itemWidth = 58.0; // 50 + 8 (margin)
        final targetOffset = relativeIndex * itemWidth;
        final maxOffset = questionListController.position.maxScrollExtent;
        final viewportWidth = questionListController.position.viewportDimension;

        // Center the current question in the viewport
        final centeredOffset =
            targetOffset - (viewportWidth / 2) + (itemWidth / 2);
        final clampedOffset = centeredOffset.clamp(0.0, maxOffset);

        questionListController.animateTo(
          clampedOffset,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  void _goToQuestionInCurrentSection(int sectionQuestionIndex) {
    final sectionIndices = currentSectionQuestionIndices;
    if (sectionQuestionIndex >= 0 &&
        sectionQuestionIndex < sectionIndices.length) {
      final globalIndex = sectionIndices[sectionQuestionIndex];
      widget.onQuestionTap(globalIndex);
    }
  }

  void _onSectionChanged(int section) {
    widget.onSectionChanged(section);

    // Auto scroll to top of navigator when section changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (questionListController.hasClients) {
        questionListController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Progress Indicator
        if (widget.showProgressIndicator)
          TestProgressIndicator(
            currentQuestion: widget.currentQuestionIndex + 1,
            totalQuestions: widget.questions.length,
            answeredQuestions: widget.userAnswers.length,
          ),

        // Section Tabs
        if (widget.showSectionTabs)
          Container(
            color: Colors.white,
            child: PassageSectionTabs(
              sections: sections,
              currentSection: widget.currentSection,
              questions: widget.questions,
              userAnswers: widget.userAnswers,
              onSectionChanged: _onSectionChanged,
              // Custom colors with defaults
              activeBackgroundColor:
                  widget.activeBackgroundColor ?? AppColors.blueLight,
              inactiveBackgroundColor:
                  widget.inactiveBackgroundColor ?? AppColors.border,
              activeBorderColor:
                  widget.activeBorderColor ?? AppColors.blueLight,
              inactiveBorderColor:
                  widget.inactiveBorderColor ?? Colors.grey[200],
              activeTextColor: widget.activeTextColor ?? Colors.white,
              inactiveTextColor: widget.inactiveTextColor,
              activeProgressColor: widget.activeProgressColor ?? Colors.white,
              inactiveProgressColor:
                  widget.inactiveProgressColor ?? AppColors.blueLight,
              activeProgressBackgroundColor:
                  widget.activeProgressBackgroundColor ??
                  Colors.white.withOpacity(0.3),
              inactiveProgressBackgroundColor:
                  widget.inactiveProgressBackgroundColor ?? Colors.grey[200],
            ),
          ),

        // Question Navigator
        PassageQuestionNavigator(
          questions: currentSectionQuestions,
          currentQuestionIndex: currentQuestionRelativeIndex,
          userAnswers: _getCurrentSectionUserAnswers(),
          onQuestionTap: _goToQuestionInCurrentSection,
          scrollController: questionListController,
          showGlobalOrder: widget.showGlobalOrder,
        ),
      ],
    );
  }
}
