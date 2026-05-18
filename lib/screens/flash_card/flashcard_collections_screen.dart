import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ielts_learning/helpers/enums/app_router.dart';
import 'package:ielts_learning/screens/common/widgets/banner_ad_with_close.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:flutter_animate/flutter_animate.dart';

class FlashcardCollectionsScreen extends StatelessWidget {
  const FlashcardCollectionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Hardcoded collection for now
    final collections = [
      FlashcardCollection(
        id: 'my-vocabulary',
        name: 'My Vocabulary',
        description: 'All your saved vocabulary words',
        icon: Icons.library_books_rounded,
        color: AppColors.primary,
        wordCount: 0, // Will be fetched from API
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(context),
            const SizedBox(height: 24),
            BannerAdWithClose(),
            const SizedBox(height: 24),

            // Collections List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: collections.length,
                itemBuilder: (context, index) {
                  final collection = collections[index];
                  return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _CollectionCard(
                          collection: collection,
                          onTap: () {
                            context.push(
                              AppRouter.flashcardDetail.path.replaceFirst(
                                ':collectionId',
                                collection.id,
                              ),
                            );
                          },
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 300.ms, delay: (index * 50).ms)
                      .slideY(
                        begin: 0.2,
                        end: 0,
                        duration: 300.ms,
                        delay: (index * 50).ms,
                      );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          // Title
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Flashcards',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Choose a collection to study',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FlashcardCollection {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final int wordCount;

  FlashcardCollection({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.wordCount,
  });
}

class _CollectionCard extends StatelessWidget {
  final FlashcardCollection collection;
  final VoidCallback onTap;

  const _CollectionCard({required this.collection, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              collection.color,
              collection.color.withAlpha((0.8 * 255).toInt()),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: collection.color.withAlpha((0.3 * 255).toInt()),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha((0.2 * 255).toInt()),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(collection.icon, size: 32, color: Colors.white),
            ),

            const SizedBox(width: 16),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    collection.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    collection.description,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withAlpha((0.8 * 255).toInt()),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha((0.2 * 255).toInt()),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Tap to view',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withAlpha((0.9 * 255).toInt()),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Arrow
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 24,
              color: Colors.white.withAlpha((0.8 * 255).toInt()),
            ),
          ],
        ),
      ),
    );
  }
}
