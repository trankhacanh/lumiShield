// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_luminous_clone/auth/auth.dart';
import 'package:luminous_blocks_ui/luminous_blocks_ui.dart';
import 'package:notifications_repository/notifications_repository.dart';
import 'package:user_repository/user_repository.dart';

class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SignUpCubit(
        userRepository: context.read<UserRepository>(),
        notificationsRepository: context.read<NotificationsRepository>(),
      ),
      child: const SignUpView(),
    );
  }
}

class SignUpView extends StatefulWidget {
  const SignUpView({super.key});

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  File? _avatarFile;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      releaseFocus: true,
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFF08080F),
      body: Stack(
        children: [
          // Ambient glow top-left
          Positioned(
            top: -100,
            left: -100,
            child: _AmbientBlob(
              color: const Color(0xFF7050B8).withOpacity(0.18),
              size: 400,
            ),
          ),
          // Ambient glow bottom-right
          Positioned(
            bottom: -80,
            right: -80,
            child: _AmbientBlob(
              color: const Color(0xFF4EB4BE).withOpacity(0.12),
              size: 300,
            ),
          ),
          AppConstrainedScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xlg),
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.xlg),
                // Logo pill (giống login)
                _LogoPill(),
                const SizedBox(height: AppSpacing.lg),
                Expanded(
                  child: Column(
                    children: [
                      // Avatar picker với ring gradient
                      _StyledAvatarPicker(
                        onUpload: (_, avatarFile) {
                          setState(() => _avatarFile = avatarFile);
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      const SignUpForm(),
                      const SizedBox(height: AppSpacing.xlg),
                      SignUpButton(avatarFile: _avatarFile),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                const SignInIntoAccountButton(),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Avatar picker bọc trong ring gradient
class _StyledAvatarPicker extends StatelessWidget {
  const _StyledAvatarPicker({required this.onUpload});
  final void Function(dynamic, File) onUpload;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            const Color(0xFF7050B8).withOpacity(0.7),
            const Color(0xFF4EB4BE).withOpacity(0.5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xFF08080F),
        ),
        child: AvatarImagePicker(
          onUpload: onUpload,
        ),
      ),
    );
  }
}

// Logo pill — giống login_page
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
            const Color(0xFF7050B8).withOpacity(0.18),
            const Color(0xFF4EB4BE).withOpacity(0.10),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFA882FF).withOpacity(0.15),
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
