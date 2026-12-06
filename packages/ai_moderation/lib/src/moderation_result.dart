// ignore_for_file: lines_longer_than_80_chars, document_ignores, sort_constructors_first, public_member_api_docs

import 'package:equatable/equatable.dart';

class ModerationResult extends Equatable {
  final bool isFlagged;
  final String reason;

  const ModerationResult({
    required this.isFlagged,
    required this.reason,
  });

  const ModerationResult.passed() : isFlagged = false, reason = '';

  const ModerationResult.failed(this.reason) : isFlagged = true;

  bool get passed => !isFlagged;

  @override
  List<Object?> get props => [isFlagged, reason];
}
