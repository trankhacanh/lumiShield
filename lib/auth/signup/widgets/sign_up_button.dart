// ignore_for_file: avoid_redundant_argument_values, lines_longer_than_80_chars, document_ignores, avoid_types_on_closure_parameters, deprecated_member_use

import 'dart:io';

import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_luminous_clone/auth/auth.dart';
import 'package:flutter_luminous_clone/l10n/l10n.dart';

class SignUpButton extends StatelessWidget {
  const SignUpButton({super.key, this.avatarFile});

  final File? avatarFile;

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select(
      (SignUpCubit bloc) => bloc.state.submissionStatus.isLoading,
    );

    final minWidth = context.screenWidth > 600
        ? context.screenWidth * .6
        : context.screenWidth;

    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidth),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF7050B8), Color(0xFF4A72E8)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7050B8).withOpacity(0.35),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: isLoading
                ? null
                : () => context.read<SignUpCubit>().onSubmit(
                    avatarFile: avatarFile,
                  ),
            splashColor: Colors.white.withOpacity(0.08),
            highlightColor: Colors.white.withOpacity(0.04),
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      context.l10n.signUpText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
