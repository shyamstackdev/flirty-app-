# Flirtly — Words. Feelings. Stories.

[![Flutter](https://img.shields.io/badge/Flutter-Android%20API%2024%2B-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%5E3.13.3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Offline First](https://img.shields.io/badge/Offline--First-SQLite-722C42)](https://www.sqlite.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-E8C7CC.svg)](./LICENSE)

**Flirtly** is a free, offline-first Android literary library, private writing studio, and visual quote card editor built with **Flutter & Dart**. Designed around an editorial burgundy-and-cream aesthetic, Flirtly gives readers and writers a calm, ad-free space to discover poetry, quotes, flirty lines, and affirmations, journal privately, and design shareable quote cards—without accounts, subscriptions, or internet dependency.

---

## Core Guarantees

- **100% Free** — Zero ads, zero subscriptions, and zero paywalls.
- **Guest-First** — No sign-up, login, or cloud account required.
- **Offline-First** — Bundled SQLite catalog, favorites, bookmarks, collections, writing studio, journal, letters, and Quote Studio all work completely offline.
- **Private by Default** — Personal writing, journal entries, and letters stay strictly on-device (`allowBackup="false"`), with an optional 4-digit PIN lock for your journal.
- **Distraction-Free** — No public social feed, no chat rooms, and no mandatory AI.

---

## App Features

Flirtly is organized around a 5-tab navigation shell (`Home`, `Discover`, `Create`, `Studio`, `Library`) backed by `IndexedStack` so your reading and writing state is preserved as you switch tabs.

### 1. Home & Daily Rituals
- **Time-of-Day Greeting & Daily Streak**: Tracks your daily reading and writing habit. Completing both a reading and writing activity in a day advances your streak and plays a custom celebratory chime.
- **Quote of the Day**: Hero editorial panel featuring a daily curated quote with one-tap **Open in Studio** prefill.
- **Quick Category Chips & Highlights**: Instant access to *Love*, *Poetry*, *Flirty Lines*, *Messages*, *Wisdom*, and *Moods*, alongside daily affirmations, writing prompts, featured poems, and recently viewed items.
- **Quote Calendar**: Revisit daily quotes from the past 14 days.

### 2. Discover & Literary Catalog
- **6 Content Types**: Browse *Quotes*, *Poetry*, *Flirty Lines*, *Messages*, *Writing Prompts*, and *Affirmations*.
- **Search & Filtering**: Search within a specific content type or toggle global search across the entire catalog, filter by category, or tap **Shuffle** for a random discovery.
- **Author Directory & Profiles**: Explore classic poets and writers with biographies, literary backgrounds, and linked works.
- **Mood Discovery**: Browse literary pieces curated by emotional tone and mood.

### 3. Create — Private Writing Studio
A distraction-free personal workspace divided into three tabs:
- **Writing Docs**: Draft poems, stories, and reflections with live word/character counts and **PDF export**.
- **Private Journal**: Record mood-tagged daily entries protected by an optional **4-digit PIN lock** stored locally.
- **Letters**: Compose private letters and keepsake notes stored strictly on your device.

### 4. Studio — Visual Quote Card Editor
Turn any quote, poem, or personal line into a shareable image card:
- **105+ Curated Templates** across 10 visual themes (`Editorial`, `Soft Rose`, `Classic`, `Minimal`, `Bold`, `Poetry`, `Nocturne`, `Botanical`, `Warm Cream`, and `Vintage`).
- **Backgrounds & Framing**: Choose solid colors, gradients, or pick a custom background photo from your gallery (`image_picker`), and adjust aspect ratios.
- **Typography & Layout Controls**: Customize font family, font size, letter spacing, line height, bold/italic styling, text alignment, decorative borders, quote marks, watermark toggle, and drag-to-position text placement.
- **Export & Share**: Render high-resolution cards and share directly to any app via the native share sheet (`share_plus`).

### 5. My Library
Keep your favorite words organized offline across four tabs:
- **Favorites** — Hearted quotes, poems, flirty lines, and messages.
- **Bookmarks** — Saved longer poems and reflections to revisit later.
- **Collections** — Create custom themed folders and group saved items.
- **History** — Automatically tracks recently viewed pieces, paired with a Reading Journey summary.

### 6. Settings, Notifications & Attribution
- **Light & Dark Themes**: Switch between the warm editorial light palette and a dark reading theme.
- **Scheduled Daily Reminders**: Opt in to local daily notifications for Quotes, Poetry, Writing Prompts, or Affirmations at your preferred time.
- **Journal PIN Lock**: Enable, change, or disable the 4-digit PIN protecting your private journal.
- **Sources & Licensing Register**: Built-in transparency screen documenting the source, license, and verification status of every bundled literary work.

---

## Bundled Content Inventory

| Content Type | Bundled Count | Source / License |
|---|---:|---|
| Complete Poems | **266** | PoetryDB (`CC BY 4.0` data / Public Domain texts) |
| Quotes | **105** | 85 verified classic historical quotes + 20 Flirtly original quotes |
| Flirty Lines | **40** | Flirtly original |
| Romantic Messages | **16** | Flirtly original |
| Writing Prompts | **15** | Flirtly original |
| Daily Affirmations | **15** | Flirtly original |
| Quote Studio Templates | **105** | 10 curated visual themes |

---

## Tech Stack & Project Structure

- **Framework**: Flutter (Android API 24+ / `compileSdk = 36`, Java 17)
- **Language**: Dart (`^3.13.3`)
- **State Management**: `flutter_riverpod`
- **Local Persistence**: `sqflite` (normalized SQLite separating public catalog from private user data) & `shared_preferences`
- **Media & Utilities**: `pdf`, `share_plus`, `image_picker`, `flutter_local_notifications`, `timezone`, `audioplayers`, `intl`, `uuid`, `url_launcher`

```text
lib/
├── main.dart                         # App entry, startup gate, onboarding & 5-tab shell
├── app/                              # Theme, Riverpod providers & global scaffold keys
├── data/
│   ├── database/app_database.dart    # SQLite schema, seeding & queries
│   └── seed/                         # Original content & 105 Studio templates
├── domain/models/                    # ContentItem, Author & domain models
├── services/                         # Daily streaks, notifications, PDF export & celebration audio
└── ui/
    ├── screens/                      # Home, Discover, Write, Studio, Library, Detail & Settings
    └── widgets/                      # Reusable editorial UI components
```

---

## Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (compatible with Dart SDK `^3.13.3`)
- Android Studio / Android SDK (API level 24 or higher)
- Java Development Kit (JDK 17)

### 1. Clone the Repository
```bash
git clone https://github.com/shyamstackdev/flirty-app-.git
cd flirty-app-
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Run Code Analysis & Tests
```bash
flutter analyze
flutter test
```

### 4. Run on an Android Device or Emulator
```bash
flutter run
```

### 5. Build a Release APK
```bash
flutter build apk --release
```
The compiled APK will be output to `build/app/outputs/flutter-apk/app-release.apk`.  
*(Note: The release build currently uses the debug signing config from the Flutter template for local testing. Configure a production keystore in `android/app/build.gradle.kts` before publishing to Google Play.)*

---

## License & Attributions

The Flirtly application source code is licensed under the [MIT License](./LICENSE).  
Bundled literary content and media retain their respective source licenses and attributions as recorded in the in-app **Sources & Licensing Register**.

- Onboarding photography from Unsplash under the [Unsplash License](https://unsplash.com/license): `photo-1455390582262-044cdead277a` and `photo-1516589178581-6cd7833ae3b2`.
- Streak celebration chime (`assets/audio/streak_celebration.wav`) is an original, locally synthesized sound created for Flirtly.
