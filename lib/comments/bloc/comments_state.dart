part of 'comments_bloc.dart';

enum CommentsStatus {
  initial,
  populated,
  loading,
  success,
  error,
  moderationFailed,
}

@JsonSerializable()
class CommentsState extends Equatable {
  const CommentsState({
    required this.status,
    required this.comments,
    this.moderationReason,
  });

  factory CommentsState.fromJson(Map<String, dynamic> json) =>
      _$CommentsStateFromJson(json);

  const CommentsState.initial()
    : this(
        status: CommentsStatus.initial,
        comments: const [],
        moderationReason: null,
      );

  Map<String, dynamic> toJson() => _$CommentsStateToJson(this);

  final CommentsStatus status;
  final List<Comment> comments;

  /// Lý do bị AI chặn comment
  final String? moderationReason;

  @override
  List<Object?> get props => [
    status,
    comments,
    moderationReason,
  ];

  CommentsState copyWith({
    CommentsStatus? status,
    List<Comment>? comments,
    String? moderationReason,
  }) {
    return CommentsState(
      status: status ?? this.status,
      comments: comments ?? this.comments,
      moderationReason: moderationReason ?? this.moderationReason,
    );
  }
}
