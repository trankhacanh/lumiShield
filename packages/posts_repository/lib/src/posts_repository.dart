import 'dart:math' as math;

import 'package:database_client/database_client.dart';
import 'package:lumi_blocks/lumi_blocks.dart';
import 'package:shared/shared.dart';
import 'package:user_repository/user_repository.dart';

/// {@template posts_repository}
/// A Very Good Project created by Very Good CLI.
/// {@endtemplate}
class PostsRepository extends PostsBaseRepository {
  /// {@macro posts_repository}
  const PostsRepository({required DatabaseClient databaseClient})
    : _databaseClient = databaseClient;

  final DatabaseClient _databaseClient;
  @override
  Stream<int> postsAmountOf({required String userId}) =>
      _databaseClient.postsAmountOf(userId: userId);

  @override
  Future<Post?> createPost({
    required String id,

    required String caption,
    required String media,
  }) => _databaseClient.createPost(
    id: id,

    caption: caption,
    media: media,
  );

  @override
  Future<List<Post>> getPage({
    required int offset,
    required int limit,
    bool onlyReels = false,
  }) => _databaseClient.getPage(
    offset: offset,
    limit: limit,
    onlyReels: onlyReels,
  );

  @override
  Future<List<User>> getPostLikersInFollowings({
    required String postId,
    int limit = 3,
    int offset = 0,
  }) => _databaseClient.getPostLikersInFollowings(
    postId: postId,
    limit: limit,
    offset: offset,
  );

  @override
  Stream<int> likesOf({required String id, bool post = true}) =>
      _databaseClient.likesOf(id: id, post: post);

  @override
  Future<String?> deletePost({required String id}) =>
      _databaseClient.deletePost(id: id);
  @override
  Stream<List<Comment>> commentsOf({required String postId}) =>
      _databaseClient.commentsOf(postId: postId);

  @override
  Future<void> createComment({
    required String content,
    required String postId,
    required String userId,
    String? repliedToCommentId,
  }) => _databaseClient.createComment(
    content: content,
    postId: postId,
    userId: userId,
    repliedToCommentId: repliedToCommentId,
  );
  @override
  Future<void> deleteComment({required String id}) =>
      _databaseClient.deleteComment(id: id);

  @override
  Stream<List<Comment>> repliedCommentsOf({required String commentId}) =>
      _databaseClient.repliedCommentsOf(commentId: commentId);

  @override
  Stream<bool> isLiked({
    required String id,
    String? userId,
    bool post = true,
  }) => _databaseClient.isLiked(id: id, userId: userId, post: post);

  @override
  Stream<int> commentsAmountOf({required String postId}) =>
      _databaseClient.commentsAmountOf(postId: postId);

  @override
  Future<Post?> updatePost({
    required String id,
    String? caption,
  }) => _databaseClient.updatePost(id: id, caption: caption);

  @override
  Future<Post?> getPostBy({required String id}) =>
      _databaseClient.getPostBy(id: id);
  @override
  Future<void> like({
    required String id,
    bool post = true,
  }) => _databaseClient.like(id: id, post: post);
  @override
  Stream<List<Post>> postsOf({String? userId}) =>
      _databaseClient.postsOf(userId: userId);

  @override
  Future<void> sharePost({
    required String id,
    required User sender,
    required User receiver,
    required Message sharedPostMessage,
    Message? message,
    PostAuthor? postAuthor,
  }) => _databaseClient.sharePost(
    id: id,
    sender: sender,
    sharedPostMessage: sharedPostMessage,
    message: message,
    receiver: receiver,
    postAuthor: postAuthor,
  );

  /// Returns a list of recommended posts.
  static final List<PostLargeBlock> recommendedPosts = <PostLargeBlock>[
    PostLargeBlock(
      id: uuid.v4(),
      author: PostAuthor.randomConfirmed(),
      createdAt: DateTime.now().subtract(
        Duration(
          minutes: math.Random().nextInt(60),
          hours: math.Random().nextInt(24),
          days: math.Random().nextInt(12),
        ),
      ),
      media: [
        ImageMedia(
          id: uuid.v4(),
          url:
              'https://img.freepik.com/free-photo/morskie-oko-tatry_1204-510.jpg?size=626&ext=jpg',
        ),
      ],
      caption: 'Hello world!',
    ),
    PostLargeBlock(
      id: uuid.v4(),
      author: PostAuthor.randomConfirmed(),
      createdAt: DateTime.now().subtract(
        Duration(
          minutes: math.Random().nextInt(60),
          hours: math.Random().nextInt(24),
          days: math.Random().nextInt(12),
        ),
      ),
      media: [
        VideoMedia(
          id: uuid.v4(),
          firstFrameUrl: '',
          url:
              'https://player.vimeo.com/progressive_redirect/playback/903856061/rendition/540p/file.mp4?loc=external&oauth2_token_id=1747418641&signature=1bf8c7fcb5788b45eb5b8b30519f1eb872eb5be562ef9b0e04191ee44d53acff',
        ),
      ],
      caption: 'Hello world!',
    ),
  ].withNavigateToPostAuthorAction;
}
