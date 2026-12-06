<div align="center">

# LumiShield

**An Offline-First Social Media App with AI-Powered Content Moderation**

[![Flutter](https://img.shields.io/badge/Flutter-3.41+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.11+-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![BLoC](https://img.shields.io/badge/State-BLoC%20%2F%20HydratedBloc-4A90E2)](https://bloclibrary.dev)
[![Supabase](https://img.shields.io/badge/Backend-Supabase-3ECF8E?logo=supabase&logoColor=white)](https://supabase.com)
[![PowerSync](https://img.shields.io/badge/Sync-PowerSync%20Offline--First-6C5CE7)](https://www.powersync.com)
[![Firebase](https://img.shields.io/badge/Firebase-FCM%20%7C%20Remote%20Config-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com)
[![Gemini AI](https://img.shields.io/badge/AI-Gemini%202.5%20Flash%20%2B%20Vision-8E75B2?logo=googlegemini&logoColor=white)](https://ai.google.dev)
[![style: very good analysis](https://img.shields.io/badge/style-very_good_analysis-B22C89.svg)](https://pub.dev/packages/very_good_analysis)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)

</div>

---

## Overview

**LumiShield** is a cross-platform social networking application built with **Flutter** following a **modular layered architecture (27 internal packages)**. Inspired by modern photo- and video-sharing platforms, LumiShield combines **real-time offline-first synchronization** (Supabase + PowerSync) with an **AI Content Moderation engine** powered by **Google Gemini 2.5 Flash** and **Google Cloud Vision SafeSearch** to foster a safer community experience.

---

## Key Features

### AI Content Moderation (`packages/ai_moderation`)
- **Vietnamese Text Moderation:** Uses **Gemini 2.5 Flash** with structured JSON output to detect profanity, insults, violence, hate speech, and offensive content in real time before submission (e.g., integrated in `CommentsBloc`).
- **Image Safety Detection:** Uses **Google Cloud Vision SafeSearch Detection** to evaluate uploaded images against `adult`, `violence`, `racy`, and `medical` thresholds.
- **Short-Circuit & Fail-Safe Pipeline:** `ModerationService.checkAll()` runs text screening first to short-circuit early on violations and applies fail-safe fallbacks so network errors never freeze the user experience.

### Offline-First & Real-Time Sync
- **Supabase + PowerSync:** Local SQLite persistence synchronized bi-directionally in real time with Postgres/Supabase, delivering instant UI responsiveness and seamless offline capability.
- **HydratedBloc:** Automatic state caching and restoration across app restarts.

### Full Social Experience
- **Feed & Posts:** Multi-block feed UI (`lumi_blocks`, `luminous_blocks_ui`), BlurHash image placeholders, post creation/editing, sharing, and quick previews.
- **Reels:** Viewport-aware auto-playing short videos powered by `inview_notifier_list`.
- **Stories & Custom Story Editor:** Built-in `stories_editor` with freehand drawing, styled text overlays, font/color selectors, image compression, and seen-story tracking.
- **Real-Time Messaging (Chats):** 1-to-1 chat inbox, floating date separators, swipe-to-reply (`swipeable_message`), media attachments, and OGP link previews.
- **Nested Comments:** Comment threads with replies and real-time AI moderation checks.
- **Search & Profiles:** User search (`search_repository`), profile pages, followers/following, and timeline views.
- **Authentication:** Email/Password sign-up & login, Google Sign-In, custom form validation (`form_fields`), and secure token storage.
- **Push Notifications & Remote Config:** Firebase Cloud Messaging (FCM) and dynamic feature/config management via Firebase Remote Config.
- **Localization (i18n):** Multi-language support with **Slang** & ARB files (`Vietnamese`, `English`, `Spanish`).

---

## Architecture

LumiShield follows **Very Good Architecture** — a clean, modular, layered architecture separating the app into **27 standalone local packages** across Data, Domain/Repository, UI/Design System, and Feature layers.

```mermaid
flowchart TD
    subgraph Presentation["Presentation Layer (lib/)"]
        Features["Features: Feed, Reels, Stories, Chats, Comments, Auth, Search, Profile"]
        State["State Management: BLoC / Cubit / HydratedBloc"]
        Router["Navigation & DI: GoRouter + GetIt"]
        Features --> State
        Features --> Router
    end

    subgraph UI["UI & Design System Packages"]
        AppUI["app_ui"]
        BlocksUI["luminous_blocks_ui"]
        StoriesEditor["stories_editor"]
        MediaPicker["gallery_media_picker / image_picker_plus"]
    end

    subgraph Domain["Repository & Service Layer"]
        Repos["posts_repository, chats_repository, stories_repository,\nuser_repository, search_repository, notifications_repository"]
        AIMod["ai_moderation (Gemini 2.5 Flash + Cloud Vision)"]
        RemoteCfg["firebase_remote_config_repository"]
    end

    subgraph Data["Data & Infrastructure Layer"]
        PowerSync["powersync_repository (Local SQLite <-> Realtime Sync)"]
        DBClient["database_client"]
        AuthClient["supabase_authentication_client + token_storage"]
        NotifClient["firebase_notifications_client (FCM)"]
        Storage["persistent_storage / secure_storage"]
    end

    subgraph External["External Services"]
        Supabase[("Supabase (Auth, Postgres, Storage)")]
        Firebase["Firebase (FCM, Remote Config)"]
        GoogleAI["Google AI (Gemini API & Vision API)"]
    end

    Presentation --> UI
    Presentation --> Domain
    Domain --> Data
    PowerSync <--> Supabase
    AuthClient <--> Supabase
    NotifClient <--> Firebase
    RemoteCfg <--> Firebase
    AIMod <--> GoogleAI
```

### AI Moderation Flow

```mermaid
flowchart LR
    Input["User Content\n(Text / Image)"] --> TextCheck["1. Gemini 2.5 Flash\nVietnamese Toxicity & Hate-Speech Check"]
    TextCheck -- "Flagged" --> Block["Block & Show Reason"]
    TextCheck -- "Passed" --> HasImg{"Has Image?"}
    HasImg -- "No" --> Allow["Publish Content"]
    HasImg -- "Yes" --> ImageCheck["2. Google Cloud Vision\nSafeSearch Detection"]
    ImageCheck -- "LIKELY / VERY_LIKELY" --> Block
    ImageCheck -- "Safe" --> Allow
```

---

## Project Structure

```text
.
├── lib/
│   ├── app/                # App root, GoRouter config, DI setup, AppBloc
│   ├── auth/               # Login & Sign-up flows
│   ├── chats/              # Inbox & real-time chat room UI + BLoCs
│   ├── comments/           # Nested comments + AI moderation integration
│   ├── feed/               # Home feed, posts, video player, sharing
│   ├── home/               # Main shell & bottom navigation
│   ├── l10n/               # Localization (en, vi, es)
│   ├── network_error/      # Offline / network fallback UI
│   ├── reels/              # Short-form vertical video feed
│   ├── search/             # User & content discovery
│   ├── stories/            # Story viewer & creation integration
│   ├── timeline/           # Timeline view
│   ├── user_profile/       # Profile, followers, post grid
│   ├── bootstrap.dart      # App initialization (Firebase, PowerSync, HydratedBloc, DI)
│   ├── main_development.dart
│   ├── main_staging.dart
│   └── main_production.dart
└── packages/               # 27 Modular Local Packages
    ├── ai_moderation/                      # Gemini 2.5 Flash + Vision SafeSearch service
    ├── app_ui/                             # Shared theme, typography, colors, core widgets
    ├── authentication_client/              # Auth interfaces, Supabase client & token storage
    ├── chats_repository/                   # Chat & messaging data abstraction
    ├── database_client/                    # Core database client layer
    ├── env/                                # Flavored environment config (Envied)
    ├── firebase_remote_config_repository/  # Firebase Remote Config wrapper
    ├── form_fields/                        # Reusable Formz input validators
    ├── gallery_media_picker/               # Custom media gallery picker
    ├── image_picker_plus/                  # Enhanced image/video picker
    ├── lumi_blocks/                        # Content block domain models
    ├── luminous_blocks_ui/                 # Feed & post block UI components
    ├── notifications_client/               # FCM & notification client abstractions
    ├── notifications_repository/           # Notification orchestration
    ├── posts_repository/                   # Posts & feed repository
    ├── powersync_repository/               # PowerSync offline-first SQLite sync engine
    ├── search_repository/                  # Search repository
    ├── shared/                             # Common models, extensions, logging, flavors
    ├── storage/                            # Storage interfaces, persistent & secure storage
    ├── stories_editor/                     # Custom interactive story editor
    ├── stories_repository/                 # Stories & seen-stories repository
    └── user_repository/                    # User profile & follow graph repository
```

---

## Tech Stack

| Category | Technologies |
| --- | --- |
| **Framework & Language** | Flutter 3.41+, Dart 3.11+ |
| **State Management** | `flutter_bloc`, `bloc`, `hydrated_bloc`, `bloc_concurrency` |
| **Navigation & DI** | `go_router`, `get_it` |
| **Backend & Offline Sync** | Supabase (Auth, Postgres, Storage), PowerSync (SQLite Sync) |
| **AI & Content Safety** | Google Gemini 2.5 Flash API, Google Cloud Vision API (SafeSearch), `dio` |
| **Firebase Services** | Firebase Core, Firebase Cloud Messaging (FCM), Firebase Remote Config |
| **UI & Media** | `flutter_animate`, `lottie`, `shimmer`, `blurhash_dart`, `inview_notifier_list`, `story_view`, `flutter_staggered_grid_view`, `ogp_data_extract` |
| **Localization** | `slang`, `slang_flutter`, `intl` (Vietnamese, English, Spanish) |
| **Quality & Testing** | `very_good_analysis`, `bloc_lint`, `bloc_test`, `mocktail`, `flutter_test` |

---

## Screenshots

> *Add app screenshots or demo GIFs here (Feed, Stories Editor, Reels, Chat, and AI Moderation blocking toxic content) to showcase the UI on GitHub.*

| Feed & Stories | AI Moderation | Reels & Media | Real-Time Chat |
| :---: | :---: | :---: | :---: |
| *Coming soon* | *Coming soon* | *Coming soon* | *Coming soon* |

---

## Getting Started

### Prerequisites

- Flutter SDK `>= 3.41.0` / Dart SDK `>= 3.11.0`
- A **Supabase** project & **PowerSync** instance
- A **Firebase** project (configured via `flutterfire configure`)
- API keys for **Google Gemini API** and **Google Cloud Vision API**

### 1. Clone the Repository

```sh
git clone https://github.com/trankhacanh/lumiShield.git
cd lumiShield
```

### 2. Configure Environment Variables

Inside `packages/env/`, create `.env.dev`, `.env.staging`, and `.env.prod` with the required keys (matching [`packages/env/lib/src/env.dart`](packages/env/lib/src/env.dart)):

```env
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_supabase_anon_key
POWERSYNC_URL=your_powersync_url
IOS_CLIENT_ID=your_google_ios_client_id
WEB_CLIENT_ID=your_google_web_client_id
FCM_SERVER_KEY=your_fcm_server_key
GEMINI_API_KEY=your_gemini_api_key
VISION_API_KEY=your_google_vision_api_key
```

Then generate the obfuscated env files:

```sh
cd packages/env
dart run build_runner build --delete-conflicting-outputs
cd ../..
```

### 3. Install Dependencies

```sh
flutter pub get
```

### 4. Run by Flavor

This project supports 3 flavors (`development`, `staging`, `production`):

```sh
# Development
flutter run --flavor development --target lib/main_development.dart

# Staging
flutter run --flavor staging --target lib/main_staging.dart

# Production
flutter run --flavor production --target lib/main_production.dart
```

---

## Testing & Code Quality

Run unit, widget, and BLoC tests:

```sh
# Run all tests with coverage (using Very Good CLI)
very_good test --coverage --test-randomize-ordering-seed random

# Or run standard Flutter tests
flutter test
```

Run BLoC & Dart static analysis:

```sh
flutter analyze
dart run bloc_tools:bloc lint .
```

Generate localizations:

```sh
flutter gen-l10n --arb-dir="lib/l10n/arb"
```

---

## Future Improvements

- Move Gemini & Google Cloud Vision API calls behind a **Supabase Edge Function** proxy for server-side API key protection and rate limiting.
- Expand AI moderation coverage to post captions, story uploads, and real-time chat attachments.
- Set up CI/CD pipelines (GitHub Actions) for automated testing, linting, and build distribution.

---

## Author

**Tran Khac Anh**
- GitHub: [@trankhacanh](https://github.com/trankhacanh)

---

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
