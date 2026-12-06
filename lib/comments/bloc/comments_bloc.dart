// ignore_for_file: avoid_redundant_argument_values, avoid_catches_without_on_clauses

import 'package:ai_moderation/ai_moderation.dart';
import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:posts_repository/posts_repository.dart';
import 'package:shared/shared.dart';

part 'comments_bloc.g.dart';
part 'comments_event.dart';
part 'comments_state.dart';

class CommentsBloc extends HydratedBloc<CommentsEvent, CommentsState> {
  CommentsBloc({
    required String postId,
    required PostsRepository postsRepository,
    required ModerationService moderationService,
  }) : _postId = postId,
       _postsRepository = postsRepository,
       _moderationService = moderationService,
       super(const CommentsState.initial()) {
    on<CommentsSubscriptionRequested>(
      _onCommentsSubscriptionRequested,
      transformer: throttleDroppable(),
    );

    on<CommentsCommentCreateRequested>(
      _onCommentsCommentCreateRequested,
    );
  }

  final String _postId;

  @override
  String get id => _postId;

  final PostsRepository _postsRepository;
  final ModerationService _moderationService;

  Future<void> _onCommentsSubscriptionRequested(
    CommentsSubscriptionRequested event,
    Emitter<CommentsState> emit,
  ) async {
    await emit.forEach<List<Comment>>(
      _postsRepository.commentsOf(postId: id),
      onData: (comments) {
        return state.copyWith(
          comments: comments,
          status: CommentsStatus.populated,
        );
      },
    );
  }

  Future<void> _onCommentsCommentCreateRequested(
    CommentsCommentCreateRequested event,
    Emitter<CommentsState> emit,
  ) async {
    emit(
      state.copyWith(
        status: CommentsStatus.loading,
        moderationReason: null,
      ),
    );

    try {
      // =========================
      // AI Moderation
      // =========================
      final moderationResult = await _moderationService.checkText(
        event.content,
      );

      // Nếu vi phạm -> chặn
      if (moderationResult.isFlagged) {
        emit(
          state.copyWith(
            status: CommentsStatus.moderationFailed,
            moderationReason: moderationResult.reason,
          ),
        );
        return;
      }

      // =========================
      // Tạo comment
      // =========================
      await _postsRepository.createComment(
        postId: id,
        userId: event.userId,
        content: event.content,
        repliedToCommentId: event.repliedToCommentId,
      );

      emit(
        state.copyWith(
          status: CommentsStatus.success,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: CommentsStatus.error,
        ),
      );
    }
  }

  @override
  CommentsState? fromJson(Map<String, dynamic> json) =>
      CommentsState.fromJson(json);

  @override
  Map<String, dynamic>? toJson(CommentsState state) => state.toJson();
}
