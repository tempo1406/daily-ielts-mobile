import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:ielts_learning/core/configs/google_signin_config.dart';
import 'package:ielts_learning/screens/auth/bloc/login_bloc.dart';
import 'package:ielts_learning/screens/common/widgets/custom_toast.dart';
import 'package:ielts_learning/utils/gens/assets.gen.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class ButtonLoginGoogle extends StatefulWidget {
  const ButtonLoginGoogle({super.key});

  @override
  State<ButtonLoginGoogle> createState() => _ButtonLoginGoogleState();
}

class _ButtonLoginGoogleState extends State<ButtonLoginGoogle> {
  bool _isLoading = false;

  Future<void> _handleGoogleSignIn() async {
    try {
      final GoogleSignIn signIn = GoogleSignIn.instance;

      // b1: Initialize với clientId
      await signIn.initialize(
        clientId:
            Theme.of(context).platform == TargetPlatform.iOS
                ? GoogleSignInConfig.iosClientId
                : GoogleSignInConfig.androidClientId,
        serverClientId: GoogleSignInConfig.serverClientId,
      );

      // b2: Lắng nghe sự kiện trước khi authenticate
      signIn.authenticationEvents.listen((event) async {
        if (event is GoogleSignInAuthenticationEventSignIn) {
          final user = event.user;
          final auth = user.authentication;
          // Gọi bloc để xử lý Google login
          if (mounted) {
            context.read<LoginBloc>().add(
              LoginEvent.loginWithGoogle(idToken: auth.idToken),
            );
          }
        } else if (event is GoogleSignInAuthenticationEventSignOut) {
          print('🚪 Người dùng đã đăng xuất');
        }
      });

      // b3 Gọi authenticate (sẽ mở popup chọn tài khoản Google)
      await signIn.authenticate();
    } catch (e) {
      if (mounted) {
        CustomToast.showError(
          context,
          'Google authentication failed: ${e.toString()}',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginBloc, LoginState>(
      listener: (context, state) {
        // Update loading state based on bloc state
        if (state.isGoogleLogin) {
          setState(() {
            _isLoading = state.isLoading;
          });
        }

        // Handle Google login success
        if (state.isLoggedIn && state.isGoogleLogin && !state.isLoading) {
          CustomToast.showSuccess(context, 'Google login successful! Welcome!');
        }

        // Handle Google login failure
        if (state.failure != null && state.isGoogleLogin && !state.isLoading) {
          String errorMessage = state.failure!.message;
          CustomToast.showError(context, errorMessage);
        }
      },
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton.icon(
          onPressed: _isLoading ? null : _handleGoogleSignIn,
          icon:
              _isLoading
                  ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.textPrimary,
                      ),
                    ),
                  )
                  : Assets.icons.google.svg(width: 24, height: 24),
          label: Text(
            _isLoading ? 'Logging in...' : 'Continue with Google',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.backgroundSecondary,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.border, width: 1),
            ),
            disabledBackgroundColor: AppColors.backgroundSecondary.withOpacity(
              0.7,
            ),
          ),
        ),
      ),
    );
  }
}
