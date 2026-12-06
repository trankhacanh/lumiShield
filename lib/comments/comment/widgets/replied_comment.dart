import 'package:flutter/material.dart';
import 'package:flutter_luminous_clone/comments/comment/comment.dart';
import 'package:lumi_blocks/lumi_blocks.dart';
import 'package:shared/shared.dart';

class RepliedComment extends StatelessWidget {
  const RepliedComment({
    required this.comment,
    required this.post,
    super.key,
  });

  final Comment comment;
  final PostBlock post;

  @override
  Widget build(BuildContext context) {
    return CommentView(isReplied: true, post: post, comment: comment);
  }
}
