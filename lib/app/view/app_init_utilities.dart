// ignore_for_file: depend_on_referenced_packages, use_build_context_synchronously, discarded_futures

import 'package:app_ui/app_ui.dart';
import 'package:chats_repository/chats_repository.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_luminous_clone/app/app.dart';
import 'package:flutter_luminous_clone/chats/chat/chat.dart';
import 'package:flutter_luminous_clone/l10n/l10n.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous_blocks_ui/luminous_blocks_ui.dart';
import 'package:shared/shared.dart';
import 'package:stories_editor/stories_editor.dart';
import 'package:user_repository/user_repository.dart';

bool _notificationClickHandlerInitialized = false;
bool _appLifecycleObserverInitialized = false;

class _AppLifecycleObserver extends WidgetsBindingObserver {
  _AppLifecycleObserver(this.userRepository);

  final UserRepository userRepository;

  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    switch (state) {
      case AppLifecycleState.resumed:
        // Mark user as online when app is opened
        await userRepository.updateUser(
          data: {'last_active': DateTime.now().toIso8601String()},
        );
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.inactive:
        // Update last_active when app goes to background
        await userRepository.updateUser(
          data: {'last_active': DateTime.now().toIso8601String()},
        );
      case AppLifecycleState.hidden:
        break;
    }
  }
}

void initUtilities(BuildContext context, Locale locale) {
  final l10n = context.l10n;

  // Initialize app lifecycle observer to track online status
  if (!_appLifecycleObserverInitialized) {
    _appLifecycleObserverInitialized = true;
    final userRepository = context.read<UserRepository>();
    WidgetsBinding.instance.addObserver(_AppLifecycleObserver(userRepository));
    // Set initial last_active
    userRepository.updateUser(
      data: {'last_active': DateTime.now().toIso8601String()},
    );
  }

  PickImage().init(
    tabsTexts: TabsTexts(
      photoText: l10n.photoText,
      videoText: l10n.videoText,
      acceptAllPermissions: l10n.acceptAllPermissionsText,
      clearImagesText: l10n.clearImagesText,
      deletingText: l10n.deletingText,
      galleryText: l10n.galleryText,
      holdButtonText: l10n.holdButtonText,
      noMediaFound: l10n.noMediaFound,
      notFoundingCameraText: l10n.notFoundingCameraText,
      noCameraFoundText: l10n.noCameraFoundText,
      newPostText: l10n.newPostText,
      newAvatarImageText: l10n.newAvatarImageText,
    ),
  );

  BlockSettings().init(
    postDelegate: PostTextDelegate(
      cancelText: l10n.cancelText,
      editText: l10n.editText,
      deleteText: l10n.deleteText,
      deletePostText: l10n.deletePostText,
      deletePostConfirmationText: l10n.deletePostConfirmationText,
      notShowAgainText: l10n.notShowAgainText,
      blockAuthorConfirmationText: l10n.blockAuthorConfirmationText,
      blockAuthorText: l10n.blockAuthorText,
      blockPostAuthorText: l10n.blockPostAuthorText,
      blockText: l10n.blockText,
      noPostsText: l10n.noPostsText,
      visitSponsoredInstagramProfileText: l10n.visitSponsoredInstagramProfile,
      likedByText: (count, name, onUsernameTap) => t.likedBy(
        name: TextSpan(
          text: name,
          style: context.titleMedium?.copyWith(fontWeight: AppFontWeight.bold),
          recognizer: TapGestureRecognizer()..onTap = onUsernameTap,
        ),
        and: TextSpan(text: count < 1 ? '' : l10n.andText),
        others: TextSpan(
          text: l10n.othersText(count),
          style: context.titleMedium?.copyWith(fontWeight: AppFontWeight.bold),
        ),
      ),
      sponsoredPostText: l10n.sponsoredPostText,
      likesCountText: l10n.likesCountText,
      likesCountShortText: l10n.likesCountTextShort,
    ),
    commentDelegate: CommentTextDelegate(
      seeAllCommentsText: l10n.seeAllComments,
      replyText: l10n.replyText,
    ),
    followDelegate: FollowTextDelegate(
      followText: l10n.followUser,
      followingText: l10n.followingUser,
    ),
  );

  _initNotificationClickHandler(context);
}

void _initNotificationClickHandler(BuildContext context) {
  if (_notificationClickHandlerInitialized) return;
  _notificationClickHandlerInitialized = true;

  FirebaseMessaging.onMessageOpenedApp.listen(
    (remoteMessage) => _handleNotificationTap(context, remoteMessage),
  );

  FirebaseMessaging.instance.getInitialMessage().then(
    (remoteMessage) {
      if (remoteMessage != null) {
        _handleNotificationTap(context, remoteMessage);
      }
    },
  );
}

Future<void> _handleNotificationTap(
  BuildContext context,
  RemoteMessage remoteMessage,
) async {
  final chatId = remoteMessage.data['chat_id'] as String?;
  if (chatId == null || chatId.isEmpty) return;

  final user = context.read<AppBloc>().state.user;
  final chatsRepository = context.read<ChatsRepository>();

  final chats = await chatsRepository.chatsOf(userId: user.id).first;
  ChatInbox? chat;
  for (final item in chats) {
    if (item.id == chatId) {
      chat = item;
      break;
    }
  }

  if (chat == null) return;

  if (context.mounted) {
    context.goNamed(
      'chat',
      pathParameters: {'chat_id': chat.id},
      extra: ChatProps(chat: chat),
    );
  }
}

StoriesEditorLocalizationDelegate storiesEditorLocalizationDelegate(
  BuildContext context,
) {
  final l10n = context.l10n;
  return StoriesEditorLocalizationDelegate(
    cancelText: l10n.cancelText,
    discardEditsText: l10n.discardEditsText,
    discardText: l10n.discardText,
    doneText: l10n.doneText,
    draftEmpty: l10n.draftEmpty,
    errorText: l10n.errorText,
    loseAllEditsText: l10n.loseAllEditsText,
    saveDraft: l10n.saveDraft,
    successfullySavedText: l10n.successfullySavedText,
    tapToTypeText: l10n.tapToTypeText,
    uploadText: l10n.uploadText,
  );
}
