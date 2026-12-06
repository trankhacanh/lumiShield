// ignore_for_file: deprecated_member_use, document_ignores, avoid_types_on_closure_parameters

import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_luminous_clone/auth/login/login.dart';
import 'package:flutter_luminous_clone/l10n/l10n.dart';

class PasswordFormField extends StatefulWidget {
  const PasswordFormField({super.key});

  @override
  State<PasswordFormField> createState() => _PasswordFormFieldState();
}

class _PasswordFormFieldState extends State<PasswordFormField> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode()..addListener(_focusNodeListener);
  }

  void _focusNodeListener() {
    setState(() => _isFocused = _focusNode.hasFocus);
    if (!_focusNode.hasFocus) {
      context.read<LoginCubit>().onPasswordUnfocused();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode
      ..removeListener(_focusNodeListener)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final passwordError = context.select(
      (LoginCubit cubit) => cubit.state.password.errorMessage,
    );
    final showPassword = context.select(
      (LoginCubit cubit) => cubit.state.showPassword,
    );

    return _StyledField(
      isFocused: _isFocused,
      hasError: passwordError != null,
      child: AppTextField(
        filled: false,
        errorText: passwordError,
        textController: _controller,
        focusNode: _focusNode,
        hintText: context.l10n.passwordText,
        obscureText: !showPassword,
        suffixIcon: Tappable(
          color: AppColors.transparent,
          onTap: context.read<LoginCubit>().changePasswordVisibility,
          child: Icon(
            !showPassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: const Color(0xFFA882FF).withOpacity(0.7),
            size: 20,
          ),
        ),
        textInputType: TextInputType.visiblePassword,
        textInputAction: TextInputAction.done,
        onChanged: (value) {
          context.read<LoginCubit>().onPasswordChanged(value);
        },
      ),
    );
  }
}

class _StyledField extends StatelessWidget {
  const _StyledField({
    required this.child,
    required this.isFocused,
    required this.hasError,
  });
  final Widget child;
  final bool isFocused;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final borderColor = hasError
        ? Colors.redAccent.withOpacity(0.7)
        : isFocused
        ? const Color(0xFFA882FF).withOpacity(0.55)
        : Colors.white.withOpacity(0.08);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        color: isFocused
            ? Colors.white.withOpacity(0.07)
            : Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
        boxShadow: isFocused
            ? [
                BoxShadow(
                  color: const Color(0xFF7050B8).withOpacity(0.15),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ]
            : [],
      ),
      child: child,
    );
  }
}
