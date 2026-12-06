import 'package:chats_repository/chats_repository.dart';
import 'package:database_client/database_client.dart';
import 'package:env/env.dart';
import 'package:firebase_notifications_client/firebase_notifications_client.dart';

import 'package:flutter_luminous_clone/app/app.dart';
import 'package:flutter_luminous_clone/bootstrap.dart';
import 'package:flutter_luminous_clone/firebase_options_dev.dart';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:notifications_repository/notifications_repository.dart';
import 'package:persistent_storage/persistent_storage.dart';
import 'package:posts_repository/posts_repository.dart';
import 'package:search_repository/search_repository.dart';
import 'package:shared/shared.dart';
import 'package:stories_repository/stories_repository.dart';
import 'package:supabase_authentication_client/supabase_authentication_client.dart';
import 'package:token_storage/token_storage.dart';
import 'package:user_repository/user_repository.dart';

Future<void> main() async {
  await bootstrap(
    (
      powersyncRepository,
      firebaseMessaging,
      firebaseRemoteConfigRepository,
      sharedPreferences,
    ) async {
      final firebaseNotificationsClient = FirebaseNotificationsClient(
        firebaseMessaging: firebaseMessaging,
      );

      final notificationsRepository = NotificationsRepository(
        notificationsClient: firebaseNotificationsClient,
      );
      final tokenStorage = InMemoryTokenStorage();
      final webClientId = getIt<AppFlavor>().getEnv(Env.webClientId);
      final googleSignIn = GoogleSignIn(
        serverClientId: webClientId,
      );
      final supabaseAuthenticationClient = SupabaseAuthenticationClient(
        powerSyncRepository: powersyncRepository,
        tokenStorage: tokenStorage,
        googleSignIn: googleSignIn,
      );

      final powerSyncDatabaseClient = PowerSyncDatabaseClient(
        powerSyncRepository: powersyncRepository,
      );

      final searchRepository = SearchRepository(
        databaseClient: powerSyncDatabaseClient,
      );
      final persistentStorage = PersistentStorage(
        sharedPreferences: sharedPreferences,
      );

      final storiesStorage = StoriesStorage(storage: persistentStorage);
      final userRepository = UserRepository(
        databaseClient: powerSyncDatabaseClient,
        authenticationClient: supabaseAuthenticationClient,
      );

      final postsRepository = PostsRepository(
        databaseClient: powerSyncDatabaseClient,
      );

      final chatRepository = ChatsRepository(
        databaseClient: powerSyncDatabaseClient,
      );
      final storiesRepository = StoriesRepository(
        databaseClient: powerSyncDatabaseClient,
        storage: storiesStorage,
      );
      return App(
        user: await userRepository.user.first,
        userRepository: userRepository,
        storiesRepository: storiesRepository,
        notificationsRepository: notificationsRepository,
        postsRepository: postsRepository,
        searchRepository: searchRepository,
        firebaseRemoteConfigRepository: firebaseRemoteConfigRepository,
        chatsRepository: chatRepository,
      );
    },
    appFlavor: AppFlavor.development(),
    options: DefaultFirebaseOptions.currentPlatform,
  );
}
