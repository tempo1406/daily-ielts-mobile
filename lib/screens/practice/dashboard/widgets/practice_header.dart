import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class PracticeHeader extends StatelessWidget {
  final String greeting;
  final String subtitle;
  final VoidCallback? onProfileTap;
  final VoidCallback? onStreakTap;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onSettingsTap;
  final int currentStreak;
  final bool hasNotifications;

  const PracticeHeader({
    super.key,
    required this.greeting,
    required this.subtitle,
    this.onProfileTap,
    this.onStreakTap,
    this.onNotificationTap,
    this.onSettingsTap,
    this.currentStreak = 7,
    this.hasNotifications = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20), // Giảm từ 24 xuống 20
      decoration: BoxDecoration(
        gradient: AppColors.gradientPrimary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStreakBadge(),
                Row(
                  children: [
                    _buildActionButton(
                      icon: Icons.notifications_rounded,
                      hasNotification: hasNotifications,
                      onTap: onNotificationTap,
                    ),
                    const SizedBox(width: 8),
                    _buildActionButton(
                      icon: Icons.settings_rounded,
                      onTap: onSettingsTap,
                    ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 18), // Giảm từ 20 xuống 18
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        greeting,
                        style: AppStyle.headingLarge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2), // Giảm từ 4 xuống 2
                      Text(
                        subtitle,
                        style: AppStyle.bodyLarge.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                
                GestureDetector(
                  onTap: onProfileTap,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakBadge() {
    return GestureDetector(
      onTap: onStreakTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), // Giảm padding
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(18), // Giảm từ 20
          border: Border.all(
            color: Colors.white.withOpacity(0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.local_fire_department_rounded,
              color: Colors.orange,
              size: 16, // Giảm từ 18
            ),
            const SizedBox(width: 4), // Giảm từ 6
            Text(
              '$currentStreak', // Rút ngọn text để tránh overflow
              style: AppStyle.bodySmall.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12, // Thêm fontSize nhỏ hơn
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    bool hasNotification = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Stack(
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 20,
            ),
            if (hasNotification)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: Colors.white,
                      width: 1,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
