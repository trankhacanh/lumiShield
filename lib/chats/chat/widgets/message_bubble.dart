import 'package:app_ui/app_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_luminous_clone/app/app.dart';
import 'package:flutter_luminous_clone/chats/chat/chat.dart';
import 'package:flutter_luminous_clone/l10n/l10n.dart';
import 'package:luminous_blocks_ui/luminous_blocks_ui.dart';

import 'package:shared/shared.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    required this.message,
    required this.highlightMessageId,
    this.onMessageTap,
    this.onEditTap,
    this.onReplyTap,
    this.onDeleteTap,
    this.onRepliedMessageTap,
    this.borderRadius,
    super.key,
  });

  final Message message;
  final ValueSetter<Message>? onReplyTap;
  final ValueSetter<Message>? onEditTap;
  final ValueSetter<Message>? onDeleteTap;
  final ValueSetter<String>? onRepliedMessageTap;
  final BorderRadiusGeometry Function({required bool isMine})? borderRadius;
  final OnMessageTap<MessageAction>? onMessageTap;
  final ValueListenable<String?>? highlightMessageId;

  @override
  Widget build(BuildContext context) {
    final message = this.message;

    final user = context.read<AppBloc>().state.user;
    final isMine = message.sender?.id == user.id;
    final messageAlignment = !isMine ? Alignment.topLeft : Alignment.topRight;

    final messageWidget = Tappable(
      animationEffect: TappableAnimationEffect.none,
      onTapUp: (details) async {
        late final onDeleteTap = context.confirmAction(
          title: context.l10n.deleteMessageText,
          content: context.l10n.messageDeleteConfirmationText,
          yesText: context.l10n.deleteText,
          noText: context.l10n.cancelText,
          fn: () => this.onDeleteTap?.call(message),
        );
        final option = await onMessageTap?.call(
          details,
          message.id,
          isMine: isMine,
          hasSharedPost: message.sharedPost != null,
        );
        if (option == null) return;
        void action() => switch (option) {
          MessageAction.delete => onDeleteTap,
          MessageAction.edit => onEditTap?.call(message),
          MessageAction.reply => onReplyTap?.call(message),
        };
        action();
      },
      child: ValueListenableBuilder<String?>(
        valueListenable: highlightMessageId ?? ValueNotifier(''),
        child: FractionallySizedBox(
          alignment: messageAlignment,
          widthFactor: 0.85,
          child: Align(
            alignment: messageAlignment,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: ClipPath(
                clipper: ShapeBorderClipper(
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        borderRadius?.call(isMine: isMine) ??
                        const BorderRadius.all(Radius.circular(22)),
                  ),
                ),
                child: RepaintBoundary(
                  child: MessageBubbleContent(
                    message: message,
                    onRepliedMessageTap: onRepliedMessageTap,
                  ),
                ),
              ),
            ),
          ),
        ),
        builder: (context, highlightedId, child) {
          return AnimatedContainer(
            duration: 350.ms,
            curve: Curves.fastOutSlowIn,
            decoration: BoxDecoration(
              color: highlightedId == message.id
                  ? AppColors.blue.withValues(alpha: 0.2)
                  : null,
            ),
            child: child,
          );
        },
      ),
    );

    if (!isMine && !message.isRead) {
      return Viewable(
        itemKey: ValueKey(message.id),
        onSeen: () {
          logD('👁 Message seen: ${message.id}');
          context.read<ChatBloc>().add(ChatMessageSeen(message.id));
        },
        child: messageWidget,
      );
    }

    return messageWidget;
  }
}
