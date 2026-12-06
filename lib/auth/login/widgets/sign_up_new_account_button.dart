// ignore_for_file: deprecated_member_use

import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_luminous_clone/auth/cubit/auth_cubit.dart';
import 'package:flutter_luminous_clone/l10n/l10n.dart';

class SignUpNewAccountButton extends StatelessWidget {
  const SignUpNewAccountButton({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AuthCubit>();
    return Tappable(
      onTap: () => cubit.changeAuth(showLogin: false),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Text.rich(
          overflow: TextOverflow.visible,
          style: context.bodyMedium?.copyWith(
            color: Colors.white.withOpacity(0.45),
            fontSize: 13,
          ),
          TextSpan(
            children: [
              TextSpan(text: '${context.l10n.noAccountText} '),
              TextSpan(
                text: '${context.l10n.signUpText}.',
                style: context.bodyMedium?.copyWith(
                  color: const Color(0xFFA882FF),
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
