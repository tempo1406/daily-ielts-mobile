import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ielts_learning/screens/common/widgets/loading.dart';
import 'package:ielts_learning/helpers/enums/app_router.dart';
import 'package:ielts_learning/screens/auth/bloc/login_bloc.dart';
import 'package:ielts_learning/screens/profile/bloc/profile/profile_bloc.dart';
import 'package:ielts_learning/screens/progress/bloc/study_time_bloc.dart';
import 'package:ielts_learning/screens/profile/widgets/profile_header.dart';
import 'package:ielts_learning/screens/profile/widgets/profile_stats_card.dart';
import 'package:ielts_learning/screens/profile/widgets/profile_menu_section.dart';
import 'package:ielts_learning/screens/profile/widgets/profile_action_buttons.dart';
import 'package:ielts_learning/screens/profile/widgets/change_password_bottom_sheet.dart';
import 'package:ielts_learning/screens/profile/widgets/edit_profile_bottom_sheet.dart';
import 'package:ielts_learning/screens/profile/widgets/profile_streak_badge.dart';
import 'package:ielts_learning/screens/profile/widgets/avatar_picker_bottom_sheet.dart';
import 'package:ielts_learning/screens/profile/widgets/notification_settings_bottom_sheet.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';
import 'package:intl/intl.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _ProfileView();
  }
}

class _ProfileView extends StatefulWidget {
  const _ProfileView();

  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {
  @override
  void initState() {
    super.initState();
    // Ensure ProfileBloc stream is running when screen loads
    final profileBloc = context.read<ProfileBloc>();
    if (profileBloc.state.user == null) {
      profileBloc.add(const ProfileEvent.startWatching());
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<LoginBloc, LoginState>(
          listener: (context, state) {
            if (!state.isLoggedIn) {
              context.go(AppRouter.login.path);
            }
          },
        ),
        BlocListener<ProfileBloc, ProfileState>(
          listener: (context, state) {
            if (state.failure != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.failure!.message),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          },
        ),
      ],
      child: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          if (state.isLoading && state.user == null) {
            return Scaffold(
              backgroundColor: AppColors.background,
              body: Loading(withBackground: true),
            );
          }

          final user = state.user;
          if (user == null) {
            return const Scaffold(
              backgroundColor: AppColors.background,
              body: Center(child: Text('Failed to load user data')),
            );
          }

          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              centerTitle: true,
              leadingWidth: 120,
              leading: Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ProfileStreakBadge(streakDays: user.currentStreak),
                ),
              ),
              title: Text(
                'Profile',
                style: AppStyle.headingMedium.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              actions: [
                _ActionButton(
                  icon: Icons.edit_rounded,
                  onTap: () => _handleEditProfile(context, user),
                ),
                const SizedBox(width: 8),
                _ActionButton(
                  icon: Icons.settings_rounded,
                  onTap: () => _handleNotificationSettings(context),
                ),
                const SizedBox(width: 16),
              ],
            ),
            body: RefreshIndicator(
              onRefresh: () async {
                context.read<ProfileBloc>().add(const ProfileEvent.refresh());
                await Future.delayed(const Duration(seconds: 1));
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        ProfileHeader(
                          userName: user.fullName,
                          userEmail: user.email,
                          avatarUrl: user.avatar,
                          onEditAvatar: () => _handleEditAvatar(context),
                        ),
                        if (state.isUploadingAvatar)
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation(
                                    Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildInfoSection(user),
                    const SizedBox(height: 24),
                    BlocBuilder<StudyTimeBloc, StudyTimeState>(
                      builder: (context, studyTimeState) {
                        final totalMinutes =
                            studyTimeState.studyTime?.totalMinutes ?? 0;
                        return ProfileStatsCard(
                          currentStreak: user.currentStreak,
                          totalStudyMinutes: totalMinutes,
                          currentBand: 0,
                          completedTests: 0,
                          totalStudyHours: (totalMinutes / 60).floor(),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    ProfileMenuSection(
                      onEditProfile: () => _handleEditProfile(context, user),
                      onChangePassword: () => _handleChangePassword(context),
                      onNotificationSettings:
                          () => _handleNotificationSettings(context),
                      onPrivacyPolicy: () => _handlePrivacyPolicy(context),
                      onTermsOfService: () => _handleTermsOfService(context),
                      onHelpSupport: () => _handleHelpSupport(context),
                    ),
                    const SizedBox(height: 24),
                    ProfileActionButtons(
                      onLogout: () => _handleLogout(context),
                      onDeleteAccount: () => _handleDeleteAccount(context),
                    ),
                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoSection(user) {
    final dateFormat = DateFormat('dd MMM yyyy');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Personal Information',
            style: AppStyle.subHeadingMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          if (user.bio != null) ...[
            _InfoRow(label: 'Bio', value: user.bio!),
            const SizedBox(height: 12),
          ],
          if (user.phone != null) ...[
            _InfoRow(label: 'Phone', value: user.phone!),
            const SizedBox(height: 12),
          ],
          if (user.dateOfBirth != null) ...[
            _InfoRow(
              label: 'Date of Birth',
              value: dateFormat.format(user.dateOfBirth!),
            ),
            const SizedBox(height: 12),
          ],
          if (user.address != null) ...[
            _InfoRow(label: 'Address', value: user.address!),
            const SizedBox(height: 12),
          ],
          if (user.country != null)
            _InfoRow(label: 'Country', value: user.country!),
        ],
      ),
    );
  }

  void _handleLogout(BuildContext context) {
    context.read<ProfileBloc>().add(const ProfileEvent.reset());
    context.read<LoginBloc>().add(const LoginEvent.logout());
  }

  void _handleEditProfile(BuildContext context, user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (modalContext) => EditProfileBottomSheet(
            user: user,
            onSave: (request) async {
              context.read<ProfileBloc>().add(
                ProfileEvent.updateProfile(request),
              );
            },
          ),
    );
  }

  void _handleEditAvatar(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder:
          (modalContext) => AvatarPickerBottomSheet(
            onImageSelected: (image) {
              context.read<ProfileBloc>().add(ProfileEvent.uploadAvatar(image));

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Uploading avatar...'),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
          ),
    );
  }

  void _handleChangePassword(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => ChangePasswordBottomSheet(
            onChangePassword: (currentPassword, newPassword) async {
              await Future.delayed(const Duration(seconds: 2));
            },
          ),
    );
  }

  void _handleNotificationSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) => const NotificationSettingsBottomSheet(),
    );
  }

  void _handlePrivacyPolicy(BuildContext context) {}

  void _handleTermsOfService(BuildContext context) {}

  void _handleHelpSupport(BuildContext context) {}

  void _handleDeleteAccount(BuildContext context) {}
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primaryLight.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: AppStyle.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppStyle.bodyMedium.copyWith(color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}
