import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ielts_learning/models/ielts_test_detail_model.dart';
import 'package:ielts_learning/screens/ielts_test/bloc/ielts_bloc.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/passage_appbar.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/test_navigation_section.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/passage_bottom_navigation.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

/// Universal test layout that handles navigation, scroll, and provides content area
/// Can be used for Listening, Reading, Writing, Speaking tests
class PassageExamLayout extends StatefulWidget {
  // Test data
  final List<Question> questions;
  final List<UserAnswer> userAnswers;
  final String testTitle;
  final int testDuration; // in minutes

  // Current state
  final int currentQuestionIndex;
  final int currentSection;

  // Callbacks
  final Function(int) onQuestionTap;
  final Function(int) onSectionChanged;
  final Function() onPrevious;
  final Function() onNext;
  final Function() onSubmit;
  final Function()? onTimeUp;

  // Content builders
  final Widget Function(BuildContext context, int currentSection)?
  headerContent;
  final Widget Function(
    BuildContext context,
    Question question,
    int questionIndex,
    int globalIndex,
  )
  contentBuilder;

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

  // Layout options
  final bool showProgressIndicator;
  final bool showSectionTabs;
  final bool showGlobalOrder;
  final Color? backgroundColor;
  final Color? appBarBackgroundColor;

  const PassageExamLayout({
    super.key,
    required this.questions,
    required this.userAnswers,
    required this.testTitle,
    required this.testDuration,
    required this.currentQuestionIndex,
    required this.currentSection,
    required this.onQuestionTap,
    required this.onSectionChanged,
    required this.onPrevious,
    required this.onNext,
    required this.onSubmit,
    required this.contentBuilder,
    this.onTimeUp,
    this.headerContent,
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
    this.showProgressIndicator = true,
    this.showSectionTabs = true,
    this.showGlobalOrder = true,
    this.backgroundColor,
    this.appBarBackgroundColor,
  });

  @override
  State<PassageExamLayout> createState() => _PassageExamLayoutState();
}

class _PassageExamLayoutState extends State<PassageExamLayout> {
  late ScrollController mainScrollController;
  Map<int, GlobalKey> questionKeys = {};

  @override
  void initState() {
    super.initState();
    mainScrollController = ScrollController();

    // Initialize global keys for each question
    for (int i = 0; i < widget.questions.length; i++) {
      questionKeys[i] = GlobalKey();
    }
  }

  @override
  void dispose() {
    mainScrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(PassageExamLayout oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Scroll to question when currentQuestionIndex changes
    if (oldWidget.currentQuestionIndex != widget.currentQuestionIndex ||
        oldWidget.currentSection != widget.currentSection) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToCurrentQuestion();
      });
    }
  }

  void _scrollToCurrentQuestion() {
    final currentSectionQuestions =
        widget.questions
            .where((q) => q.section == widget.currentSection)
            .toList();

    final relativeIndex = currentSectionQuestions.indexWhere(
      (q) => widget.questions.indexOf(q) == widget.currentQuestionIndex,
    );

    if (relativeIndex >= 0) {
      _scrollToQuestionInMainContent(relativeIndex);
    }
  }

  void _scrollToQuestionInMainContent(int sectionQuestionIndex) {
    if (mainScrollController.hasClients) {
      final currentSectionQuestions =
          widget.questions
              .where((q) => q.section == widget.currentSection)
              .toList();

      if (sectionQuestionIndex < currentSectionQuestions.length) {
        final question = currentSectionQuestions[sectionQuestionIndex];
        final globalIndex = widget.questions.indexOf(question);
        final key = questionKeys[globalIndex];

        if (key?.currentContext != null) {
          // Use Scrollable.ensureVisible for precise scrolling
          Scrollable.ensureVisible(
            key!.currentContext!,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOut,
            alignment: 0.1, // Position near top of viewport
          );
        } else {
          // Fallback to estimated position
          final headerHeight = widget.headerContent != null ? 200.0 : 0.0;
          final questionContainerHeight = 300.0;
          final paddingTop = 16.0;

          final targetOffset =
              headerHeight +
              paddingTop +
              (sectionQuestionIndex * questionContainerHeight);
          final maxOffset = mainScrollController.position.maxScrollExtent;
          final clampedOffset = targetOffset.clamp(0.0, maxOffset);

          mainScrollController.animateTo(
            clampedOffset,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOut,
          );
        }
      }
    }
  }

  void _handleSectionChanged(int section) {
    widget.onSectionChanged(section);

    // Reset scroll position to top for new section
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mainScrollController.hasClients) {
        mainScrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentSectionQuestions =
        widget.questions
            .where((q) => q.section == widget.currentSection)
            .toList();

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return; // nếu đã pop rồi thì không làm gì thêm
        // Xử lý khi người dùng bấm back nhưng chưa thoát
        final shouldExit = await showDialog(
          context: context,
          builder:
              (_) => AlertDialog(
                backgroundColor: AppColors.background,
                title: const Text('Exit test?'),
                content: const Text('Are you sure you want to leave the test?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('No'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Yes'),
                  ),
                ],
              ),
        );

        // Nếu người dùng chọn "Có"
        if (shouldExit == true && mounted) {
          context.read<IeltsBloc>().add(const IeltsEvent.clearAnswers());
          context.pop();
        }
      },
      child: Scaffold(
        backgroundColor: widget.backgroundColor ?? Colors.grey[50],
        appBar: PassageAppBar(
          backgroundColor:
              widget.appBarBackgroundColor ??
              AppColors.blueLight.withOpacity(0.2),
          title: widget.testTitle,
          duration: widget.testDuration,
          onSubmit: widget.onSubmit,
          onTimeUp: widget.onTimeUp ?? widget.onSubmit,
        ),
        body: Column(
          children: [
            // Test Navigation Section
            TestNavigationSection(
              questions: widget.questions,
              userAnswers: widget.userAnswers,
              currentQuestionIndex: widget.currentQuestionIndex,
              currentSection: widget.currentSection,
              onSectionChanged: _handleSectionChanged,
              onQuestionTap: widget.onQuestionTap,
              // Colors with defaults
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
              showProgressIndicator: widget.showProgressIndicator,
              showSectionTabs: widget.showSectionTabs,
              showGlobalOrder: widget.showGlobalOrder,
            ),

            const Divider(height: 1),

            // Main Content
            Expanded(
              child: SingleChildScrollView(
                controller: mainScrollController,
                child: Column(
                  children: [
                    // Optional header content (e.g., audio player, passage text, etc.)
                    if (widget.headerContent != null)
                      widget.headerContent!(context, widget.currentSection),

                    // Questions List
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: currentSectionQuestions.length,
                      itemBuilder: (context, index) {
                        final question = currentSectionQuestions[index];
                        final globalIndex = widget.questions.indexOf(question);
                        final isCurrentQuestion =
                            globalIndex == widget.currentQuestionIndex;

                        return Container(
                          key: questionKeys[globalIndex],
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border:
                                isCurrentQuestion
                                    ? Border.all(
                                      color:
                                          widget.activeBorderColor ??
                                          AppColors.blueLight,
                                      width: 2,
                                    )
                                    : Border.all(
                                      color:
                                          widget.inactiveBorderColor ??
                                          Colors.grey[200]!,
                                      width: 1,
                                    ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: GestureDetector(
                            onTap: () {
                              widget.onQuestionTap(globalIndex);

                              // Auto scroll to this question
                              Future.delayed(
                                const Duration(milliseconds: 100),
                                () => _scrollToQuestionInMainContent(index),
                              );
                            },
                            child: widget.contentBuilder(
                              context,
                              question,
                              index,
                              globalIndex,
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 100), // Space for bottom navigation
                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: PassageBottomNavigation(
          height: 80,
          currentQuestionIndex: widget.currentQuestionIndex,
          totalQuestions: widget.questions.length,
          onPrevious: widget.onPrevious,
          onNext: widget.onNext,
          onSubmit: widget.onSubmit,
        ),
      ),
    );
  }
}
