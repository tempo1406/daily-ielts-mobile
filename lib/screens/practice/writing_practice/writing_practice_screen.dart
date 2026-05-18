import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ielts_learning/helpers/enums/app_router.dart';

class WritingPracticeScreen extends StatelessWidget {
  final String practiceId;

  const WritingPracticeScreen({super.key, required this.practiceId});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.pushReplacement(AppRouter.writingPracticeOverview.path);
    });

    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
