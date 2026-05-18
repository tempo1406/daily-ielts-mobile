import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/helpers/enums/app_router.dart';
import 'package:ielts_learning/screens/auth/bloc/login_bloc.dart';
import 'package:ielts_learning/screens/auth/widgets/baselogin_form.dart';
import 'package:ielts_learning/screens/auth/widgets/button_login_google.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:go_router/go_router.dart';
import 'package:ielts_learning/screens/common/widgets/text_devider.dart';
import 'package:ielts_learning/screens/common/widgets/custom_toast.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormBuilderState>();

  void _submit(BuildContext context) {
    if (_formKey.currentState?.saveAndValidate() ?? false) {
      context.read<LoginBloc>().add(
        LoginEvent.login(
          email: _formKey.currentState?.value['email'] ?? '',
          password: _formKey.currentState?.value['password'] ?? '',
        ),
      );
    }
  }

  void _forgotPassword() {
    print('Forgot password');
  }

  void _signUp(BuildContext context) {
    context.go(AppRouter.register.path);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginBloc, LoginState>(
      listener: (context, state) {
        if (state.isLoggedIn) {
          CustomToast.showSuccess(
            context,
            'Login successful! Welcome back!',
          );
          // Delay navigation to show the success message
          Future.delayed(const Duration(milliseconds: 1500), () {
            context.go(AppRouter.main.path);
          });
        }
        if (state.failure != null) {
          String errorMessage = state.failure!.message;
          CustomToast.showError(context, errorMessage);
        }
      },
      child: FormBuilder(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Use BaseLoginForm instead of duplicating fields
            const BaseLoginForm(),

            const SizedBox(height: 16),

            TextButton(
              onPressed: _forgotPassword,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 0),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Forgot your password?',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Login Button
            BlocBuilder<LoginBloc, LoginState>(
              builder: (context, state) {
                return SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: state.isLoading ? null : () => _submit(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 8,
                      shadowColor: AppColors.primary.withValues(alpha: 0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child:
                        state.isLoading
                            ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                            : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Login Now',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward, size: 18),
                              ],
                            ),
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            // Divider
            TextDevider(text: 'OR'),

            const SizedBox(height: 24),

            // Google Sign In Button
            const ButtonLoginGoogle(),

            const SizedBox(height: 32),

            // Sign Up Link
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'New here ? ',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                  ),
                ),
                GestureDetector(
                  onTap: () => _signUp(context),
                  child: const Text(
                    'Sign up',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.primary,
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
}
