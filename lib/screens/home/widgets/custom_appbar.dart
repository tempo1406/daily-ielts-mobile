import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/screens/home/bloc/streak/streak_bloc.dart';
import 'package:ielts_learning/screens/home/widgets/avatar_button.dart';
import 'package:ielts_learning/screens/home/widgets/notification_icon_button.dart';
import 'package:ielts_learning/screens/home/widgets/steak_button.dart';
import 'package:ielts_learning/screens/profile/bloc/profile/profile_bloc.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  final int notificationCount;
  const CustomAppBar({super.key, this.notificationCount = 0});

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _CustomAppBarState extends State<CustomAppBar> {
  bool canCheckIn = false;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      centerTitle: true,
      elevation: 0,
      title: BlocConsumer<StreakBloc, StreakState>(
        listener: (context, state) {
          if (state.streakResponse != null) {
            setState(() {
              canCheckIn = state.streakResponse?.canCheckIn ?? true;
            });
          }
        },
        builder: (context, state) {
          return Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SteakButton(canCheckIn: state.streakResponse?.canCheckIn ?? true),
              Row(
                children: [
                  NotificationIconButton(
                    notificationCount: widget.notificationCount,
                  ),
                  const SizedBox(width: 12),
                  BlocBuilder<ProfileBloc, ProfileState>(
                    builder: (context, state) {
                      final user = state.user;
                      if (user == null) {
                        return const SizedBox.shrink();
                      }
                      return AvatarButton(avatarUrl: user.avatar);
                    },
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
