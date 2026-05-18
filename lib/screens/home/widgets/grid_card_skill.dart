import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ielts_learning/helpers/enums/app_router.dart';
import 'package:ielts_learning/screens/home/widgets/card_skill.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class GridCardSkill extends StatefulWidget {
  const GridCardSkill({super.key});

  @override
  State<GridCardSkill> createState() => _GridCardSkillState();
}

class _GridCardSkillState extends State<GridCardSkill> {
  void _navigationPush(BuildContext context, String route) {
    context.push(route);
  }

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.1,
      children: [
        CardSkill(
          icon: Icons.headphones,
          skillName: 'Listening',
          description: 'Practice tests',
          progress: 65,
          backgroundColor: AppColors.blue,
          onTap: () => _navigationPush(context, AppRouter.listeningIelts.path),
        ),
        CardSkill(
          icon: Icons.menu_book,
          skillName: 'Reading',
          description: 'Comprehension',
          progress: 72,
          backgroundColor: AppColors.red,
          onTap: () => _navigationPush(context, AppRouter.readingIelts.path),
        ),
        CardSkill(
          icon: Icons.edit,
          skillName: 'Writing',
          description: 'Essays & Tasks',
          progress: 58,
          backgroundColor: AppColors.orange,
          onTap: () {
            _navigationPush(context, AppRouter.writingIelts.path);
          },
        ),
        CardSkill(
          icon: Icons.mic,
          skillName: 'Speaking',
          description: 'Conversation (incomming)',
          progress: 80,
          backgroundColor: AppColors.green,
          onTap: () {
            print('Speaking card tapped');
          },
        ),
      ],
    );
  }
}
