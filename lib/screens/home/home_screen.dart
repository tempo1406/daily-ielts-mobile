import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/screens/common/widgets/banner_ad_with_close.dart';
import 'package:ielts_learning/screens/common/widgets/loading.dart';
import 'package:ielts_learning/screens/home/widgets/card_progress.dart';
import 'package:ielts_learning/screens/home/widgets/custom_appbar.dart';
import 'package:ielts_learning/screens/home/widgets/grid_card_skill.dart';
import 'package:ielts_learning/screens/home/widgets/tips_today.dart';
import 'package:ielts_learning/screens/ielts_test/bloc/ielts_bloc.dart';
import 'package:ielts_learning/screens/profile/bloc/profile/profile_bloc.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<IeltsBloc>().add(IeltsEvent.getAllIeltsExam());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(notificationCount: 10),
      body: MultiBlocListener(
        listeners: [
          BlocListener<IeltsBloc, IeltsState>(
            listener: (context, state) {
              if (state.failure != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.failure?.message ?? 'Error')),
                );
              }
              if (state.isLoading) {
                // Show loading indicator
                Loading();
              }
            },
          ),
        ],
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(12),
          child: BlocBuilder<ProfileBloc, ProfileState>(
            builder: (context, state) {
              if (state.isLoading) {
                return const Loading();
              }
              final userName = state.user?.fullName ?? state.user?.email ?? "";
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(userName, style: AppStyle.displayMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Ready to improve your IELTS skills today?',
                    style: AppStyle.bodyLarge.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),

                  const CardProgress(),

                  const SizedBox(height: 24),
                  GridCardSkill(),

                  const BannerAdWithClose(),

                  const TipOfDay(),

                  const SizedBox(height: 100),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
