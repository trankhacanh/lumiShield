import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_luminous_clone/auth/login/login.dart';
import 'package:flutter_luminous_clone/auth/login/widgets/widgets.dart';
import 'package:user_repository/user_repository.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(
        userRepository: context.read<UserRepository>(),
      ),
      child: const LoginView(),
    );
  }
}

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      releaseFocus: true,
      resizeToAvoidBottomInset: true,
      // Nền tối với gradient nhẹ
      backgroundColor: const Color(0xFF08080F),
      body: Stack(
        children: [
          // Ambient glow top-left
          Positioned(
            top: -100,
            left: -100,
            child: _AmbientBlob(
              color: const Color(0xFF7050B8).withValues(alpha: 0.18),
              size: 400,
            ),
          ),
          // Ambient glow bottom-right
          Positioned(
            bottom: -80,
            right: -80,
            child: _AmbientBlob(
              color: const Color(0xFF4EB4BE).withValues(alpha: 0.12),
              size: 300,
            ),
          ),
          AppConstrainedScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xlg,
            ),
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.xlg),
                // Logo với pill background
                _LogoPill(),
                const SizedBox(height: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const LoginForm(),
                      const Padding(
                        padding: EdgeInsets.only(
                          bottom: AppSpacing.md,
                          top: AppSpacing.xs,
                        ),
                        child: Align(
                          alignment: Alignment.bottomRight,
                          child: ForgotPasswordButton(),
                        ),
                      ),
                      const Align(child: SignInButton()),
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                        child: AppDivider(withText: true),
                      ),
                      Align(
                        child: AuthProviderSignInButton(
                          provider: AuthProvider.google,
                          onPressed: () =>
                              context.read<LoginCubit>().loginWithGoogle(),
                        ),
                      ),
                      Align(
                        child: AuthProviderSignInButton(
                          provider: AuthProvider.github,
                          onPressed: () =>
                              context.read<LoginCubit>().loginWithGithub(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SignUpNewAccountButton(),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Logo với pill background gradient
class _LogoPill extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xlg,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF7050B8).withValues(alpha: 0.18),
            const Color(0xFF4EB4BE).withValues(alpha: 0.10),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFA882FF).withValues(alpha: 0.15),
        ),
      ),
      child: const AppLogo(
        height: AppSpacing.xxxlg * 1.8,
        fit: BoxFit.fitHeight,
        width: double.infinity,
      ),
    );
  }
}

// Blob tròn mờ làm ambient light
class _AmbientBlob extends StatelessWidget {
  const _AmbientBlob({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, Colors.transparent],
        ),
      ),
    );
  }
}
