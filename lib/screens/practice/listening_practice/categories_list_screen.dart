import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/screens/common/widgets/loading.dart';
import 'package:ielts_learning/screens/practice/listening_practice/bloc/listening_practive_bloc.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/custom_appbar.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/category_header_widget.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/category_card_widget.dart';

class CategoriesListScreen extends StatefulWidget {
  const CategoriesListScreen({super.key});

  @override
  State<CategoriesListScreen> createState() => _CategoriesListScreenState();
}

class _CategoriesListScreenState extends State<CategoriesListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ListeningPracticeBloc>().add(
      const ListeningPracticeEvent.getCategories(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'IELTS Listening Practice',
        backgroundColor: AppColors.blueLight.withOpacity(0.2),
        foregroundColor: AppColors.black,
        titleColor: AppColors.black,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header section
            const CategoryHeaderWidget(),

            const SizedBox(height: 24),

            // Categories list
            Text(
              'Available Categories',
              style: AppStyle.bodyLarge.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            BlocConsumer<ListeningPracticeBloc, ListeningPracticeState>(
              listener: (context, state) {
                if (state.failure != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.failure!.message)),
                  );
                }
              },
              builder: (context, state) {
                return Stack(
                  children: [
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.categories.length,
                      itemBuilder: (context, index) {
                        final category = state.categories[index];
                        return CategoryCardWidget(category: category);
                      },
                    ),
                    if (state.isLoadingCategories) const Loading(),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
