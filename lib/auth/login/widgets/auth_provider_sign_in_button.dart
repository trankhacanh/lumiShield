// ignore_for_file: avoid_types_on_closure_parameters

import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_luminous_clone/auth/login/login.dart';
import 'package:flutter_luminous_clone/l10n/l10n.dart';

class AuthProviderSignInButton extends StatelessWidget {
  const AuthProviderSignInButton({
    required this.provider,
    required this.onPressed,
    super.key,
  });

  final AuthProvider provider;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isInProgress = context.select(
      (LoginCubit cubit) => switch (provider) {
        AuthProvider.google => cubit.state.status.isGoogleAuthInProgress,
        AuthProvider.github => cubit.state.status.isGithubAuthInProgress,
      },
    );

    final effectiveIcon = switch (provider) {
      AuthProvider.github => Assets.icons.github.svg(),
      AuthProvider.google => Assets.icons.google.svg(),
    };

    final minWidth = context.screenWidth > 600
        ? context.screenWidth * .6
        : context.screenWidth;

    return Container(
      constraints: BoxConstraints(minWidth: minWidth),
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: isInProgress ? null : onPressed,
          splashColor: Colors.white.withValues(alpha: 0.05),
          highlightColor: Colors.white.withValues(alpha: 0.03),
          child: isInProgress
              ? Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: context.adaptiveColor,
                    ),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox.square(dimension: 22, child: effectiveIcon),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        context.l10n.signInWithText(provider.value),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0.2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

enum AuthProvider {
  github('Github'),
  google('Google')
  ;

  const AuthProvider(this.value);
  final String value;
}
