// ignore_for_file: deprecated_member_use

import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_luminous_clone/auth/auth.dart';
import 'package:flutter_luminous_clone/l10n/l10n.dart';

/// {@template sign_in_into_account_button}
/// Sign in button shown at the bottom of the signup screen.
/// {@endtemplate}
class SignInIntoAccountButton extends StatelessWidget {
  /// {@macro sign_in_into_account_button}
  const SignInIntoAccountButton({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AuthCubit>();
    return Tappable(
      onTap: () => cubit.changeAuth(showLogin: true),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: RichText(
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          text: TextSpan(
            children: [
              TextSpan(
                text: '${context.l10n.alreadyHaveAccountText} ',
                style: context.bodyMedium?.copyWith(
                  color: Colors.white.withOpacity(0.45),
                  fontSize: 13,
                ),
              ),
              TextSpan(
                text: '${context.l10n.loginText}.',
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
