import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ielts_learning/helpers/enums/app_router.dart';

class AvatarButton extends StatefulWidget {
  final String? avatarUrl;
  const AvatarButton({super.key, this.avatarUrl});

  @override
  State<AvatarButton> createState() => _AvatarButtonState();
}

class _AvatarButtonState extends State<AvatarButton> {
  void _onTap() {
    context.pushReplacement(AppRouter.profile.path);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: () {
        _onTap();
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Image.network(
          widget.avatarUrl ??
              'https://ik.imagekit.io/b78xd9lggb/uploads/avatar_  G_Kxb2Gr4.jpg',
          height: 55,
          width: 55,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(Icons.error, color: Colors.red);
          },
        ),
      ),
    );
  }
}
