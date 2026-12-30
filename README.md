<div align="center">

# Flirtly — Words. Feelings. Stories.

<img src="assets/branding/flirtly_welcome.png" alt="Flirtly Logo" width="130" />

<p>
  <strong>A free, offline-first Android literary library, private writing studio, and visual quote card editor built with Flutter, Dart, Riverpod, and SQLite.</strong>
</p>

<p>
  <img src="https://img.shields.io/badge/Flutter-Mobile%20App-02569B?style=flat&logo=flutter&logoColor=white" alt="Flutter Mobile App" />
  <img src="https://img.shields.io/badge/Dart-%5E3.13.3-0175C2?style=flat&logo=dart&logoColor=white" alt="Dart ^3.13.3" />
  <img src="https://img.shields.io/badge/State-Flutter%20Riverpod-00A8E8?style=flat" alt="Flutter Riverpod" />
  <img src="https://img.shields.io/badge/Database-SQLite%20Offline--First-003B57?style=flat&logo=sqlite&logoColor=white" alt="SQLite Offline-First" />
  <img src="https://img.shields.io/badge/Android-API%2024%2B-3DDC84?style=flat&logo=android&logoColor=white" alt="Android API 24+" />
  <img src="https://img.shields.io/badge/License-MIT-722C42?style=flat" alt="MIT License" />
</p>

</div>

---

## Table of Contents

- [Product Vision & Core Principles](#product-vision--core-principles)
- [Target Audience](#target-audience)
- [Product Scope & Boundaries](#product-scope--boundaries)
- [App Features & 5-Tab Architecture](#app-features--5-tab-architecture)
- [Advanced Quote Studio](#advanced-quote-studio)
- [UI/UX Design System](#uiux-design-system)
- [Content Architecture & Bundled Inventory](#content-architecture--bundled-inventory)
- [Database Schema & Privacy Model](#database-schema--privacy-model)
- [Tech Stack & Project Structure](#tech-stack--project-structure)
- [Getting Started](#getting-started)
- [Testing, Quality & Acceptance Criteria](#testing-quality--acceptance-criteria)
- [Documentation](#documentation)
- [License & Attributions](#license--attributions)

---

## Product Vision & Core Principles

**Flirtly** makes romantic and literary expression effortless: a thoughtfully curated place to discover the right words, shape them into polished visual quote cards, and keep personal writing in one calm, private space.

1. **Words First** — Typography, readability, and literary quality outweigh visual clutter.
2. **Private by Default** — Journal entries, notes, letters, drafts, favorites, and collections stay strictly on-device (`allowBackup="false"`), with an optional 4-digit PIN lock.
3. **Free Means Free** — Zero subscriptions, zero paid tiers, zero ads, zero paywalls, and zero feature gating.
4. **Rights-Aware** — Only content with verified public-domain status, documented reuse rights, or original authorship is bundled, cached, or exported.
5. **Offline-Resilient** — The bundled SQLite catalog, saved items, personal writing, and Quote Studio templates all work seamlessly without an internet connection.
6. **Focused Scope** — No social graph, no public profiles, no matchmaking, no user-to-user chat, and no AI chatbot.

---

## Target Audience

| Audience | Need | How Flirtly Helps |
|---|---|---|
| **Romantic Expression Seekers** | Find affectionate, playful, or heartfelt wording | Searchable quotes, poems, flirty lines, and romantic messages |
| **Writers & Journalers** | Capture feelings and build a daily writing habit | Private writing docs, mood-tagged journal, letters, and daily prompts |
| **Visual Content Creators** | Turn meaningful words into shareable graphics | Quote Studio with 105+ templates, custom typography, and PNG export |
| **Poetry Readers** | Read complete works with clean formatting | Dedicated reader view with line-break preservation and author profiles |
| **Occasional Users** | Get daily inspiration without setup friction | Guest-first launch with no account wall, daily quote, and quick discovery |

---

## Product Scope & Boundaries

### In Scope
- Home editorial dashboard with daily quote, streak tracker, category shortcuts, and recent/saved previews
- Discovery feeds across Quotes, Poetry, Flirty Lines, Romantic Messages, Writing Prompts, and Daily Affirmations
- Local full-text & metadata search, category/mood filtering, random shuffle, and Author Directory
- Favorites, Bookmarks, Recently Viewed history, and custom private Collections
- Advanced Quote Studio with live canvas preview, 105+ templates, typography/background customization, and PNG export/share
- Private Writing Studio (Writing Docs with PDF export, PIN-lockable Journal, and Letters)
- Scheduled local daily notifications with user-chosen time and per-category toggles
- Settings, Light/Dark reading themes, privacy controls, and a built-in **Sources & Licensing Register**

### Explicitly Out of Scope
- Web admin panel or cloud CMS
- Subscriptions, in-app purchases, paywalls, or advertisements
- Public user-submitted content, community feeds, or social graphs
- Dating, matchmaking, swipe discovery, or public user profiles
- In-app messaging, chat rooms, or public comments
- AI chatbot or generative assistant
- Mandatory account creation or sign-in

---

## App Features & 5-Tab Architecture

Flirtly uses an `IndexedStack`-backed 5-tab `NavigationBar` (**Home**, **Discover**, **Create**, **Studio**, **Library**) so reading positions, search filters, and writing drafts are preserved when switching tabs.

### 1. Home (`HomeScreen`)
- **Time-of-Day Greeting & Date Header**: Dynamic morning/afternoon/evening greeting.
- **Daily Streak Card**: Tracks daily reading and writing activity independently—your streak increments when both a reading and a writing action are completed in the same day, triggering a custom celebratory audio chime (`assets/audio/streak_celebration.wav`).
- **Quote of the Day**: Hero editorial panel displaying a deterministic daily quote with one-tap **Open in Studio** prefill.
- **Browse Categories**: Quick-jump chips for *Love*, *Poetry*, *Flirty Lines*, *Messages*, *Wisdom*, and *Moods*.
- **Daily Highlights**: Curated previews for Daily Affirmations, Daily Writing Prompts, Featured Poetry, Flirty Lines, Romantic Messages, Recently Viewed items, and Featured Authors.
- **Quote Calendar (`QuoteCalendarScreen`)**: Revisit daily quotes from the past 14 days.

### 2. Discover (`DiscoverScreen`, `AuthorDirectoryScreen`, `MoodDiscoveryScreen`)
- **6 Content Types**: Switch cleanly between *Quotes*, *Poetry*, *Flirty Lines*, *Messages*, *Writing Prompts*, and *Affirmations*.
- **Search & Global Toggle**: Instant local search across body text, titles, authors, and tags, with a toggle to search a single type or the entire catalog.
- **Category & Random Shuffle**: Filter by curated categories or tap **Shuffle** to jump straight to a random piece.
- **Author Directory & Profiles**: Browse poets and historical authors with nationality, lifespan, biography, literary background, and linked works.
- **Mood Discovery**: Explore literary pieces grouped by emotional tone.
- **Content Detail (`ContentDetailScreen`)**: Clean reading view with favorite/bookmark toggles, collection assignment, copy/share actions, rights/attribution badge, and direct **Create Quote Card** launch.

### 3. Create — Private Writing Studio (`WriteScreen`)
A distraction-free personal workspace split into three tabs:
- **Writing Docs**: Draft freeform poems, stories, and reflections with live word/character counts, autosave, and **PDF export** (`pdf_export_service.dart`).
- **Private Journal**: Record dated, mood-tagged entries protected by an optional **4-digit PIN lock** stored locally.
- **Letters**: Compose private letters and keepsake drafts from scratch or starters—strictly local, never auto-sent.

### 4. Studio (`StudioScreen`)
Turn any quote, poem excerpt, or personal line into a high-resolution PNG card. *(See [Advanced Quote Studio](#advanced-quote-studio) below.)*

### 5. Library (`LibraryScreen`, `ReadingJourneyScreen`)
- **Favorites**: All hearted quotes, poems, flirty lines, and messages.
- **Bookmarks**: Saved longer poems and reflections for offline reading.
- **Collections**: Create, rename, and manage custom folders (`CollectionDetailScreen`); deleting a collection never deletes underlying items.
- **History**: Chronological list of recently viewed items, paired with a **Reading Journey** stats overview.

### 6. Settings, Privacy & Attribution (`SettingsScreen`, `SourcesLicenseScreen`)
- **Appearance**: Switch between the warm editorial Light theme and Dark reading theme.
- **Daily Notifications**: Enable/disable local scheduled reminders for Quotes, Poetry, Prompts, and Affirmations at a custom `TimeOfDay`.
- **Journal Security**: Set, update, or remove the 4-digit Journal PIN.
- **Sources & Licensing Register**: Built-in transparency ledger listing every content source, license, and verification status.

---

## Advanced Quote Studio

Quote Studio is a full-featured visual editor powered by a single deterministic render model so the live preview matches the exported PNG:

- **105+ Curated Templates** across **10 Themes**: `Editorial`, `Soft Rose`, `Classic`, `Minimal`, `Bold`, `Poetry`, `Nocturne`, `Botanical`, `Warm Cream`, and `Vintage`.
- **Canvas & Backgrounds**: Multiple aspect-ratio presets, solid colors, subtle gradients, or custom background photos picked from your device gallery (`image_picker`).
- **Typography & Styling**: Bundled font families, adjustable font size, letter spacing, line height, bold/italic toggles, and left/center/right alignment.
- **Framing & Positioning**: Decorative border toggle, editorial quote marks toggle, optional Flirtly watermark toggle, and interactive drag-to-position text offset.
- **Export & Share**: Off-screen high-resolution `RepaintBoundary` PNG rendering and native Android sharing via `share_plus`.

---

## UI/UX Design System

Flirtly harmonizes a warm editorial palette with high-contrast typography and an 8dp spacing rhythm:

| Token | Hex | Usage |
|---|---|---|
| **Warm Cream** | `#FAF5EF` / `#F7F1E8` | Primary background and reading surfaces |
| **Burgundy / Deep Burgundy** | `#722C42` / `#512335` | Primary actions, headings, and active states |
| **Soft Rose** | `#E8C7CC` / `#D99AA8` | Secondary accents and editorial highlights |
| **Pale Rose** | `#F1E3E4` | Soft panels and selected filter chips |
| **Primary Ink** | `#292329` / `#30252A` | High-legibility body copy |
| **Muted** | `#766A6D` | Metadata, dates, and secondary labels |
| **Border** | `#E4D6D2` | Subtle hairline dividers |

- **Accessibility**: Respects system text scaling (clamped `1.0x–1.35x` for layout stability), TalkBack semantics, logical focus order, and contrast guidelines.

---

## Content Architecture & Bundled Inventory

Flirtly treats its literary catalog as a normalized, rights-verified dataset rather than hard-coded screen text. Every item carries `source_name`, `rights_status` (`public_domain_verified`, `original`, `license_granted`), `license`, `attribution`, and `verified_at`.

| Content Type | Bundled Count | Source / License |
|---|---:|---|
| **Complete Poems** | **266** | PoetryDB (`CC BY 4.0` data / Public Domain texts) |
| **Quotes** | **105** | 85 verified classic historical quotes + 20 Flirtly original quotes |
| **Flirty Lines** | **40** | Flirtly original (respectful, human tone) |
| **Romantic Messages** | **16** | Flirtly original |
| **Writing Prompts** | **15** | Flirtly original |
| **Daily Affirmations** | **15** | Flirtly original |
| **Quote Studio Templates** | **105** | 10 curated visual themes |

> **Rights Policy**: No content is scraped from restricted commercial sites (such as Goodreads, BrainyQuote, Poets.org, Cosmopolitan, or The Knot), and no filler content is fabricated.

---

## Database Schema & Privacy Model

Flirtly uses normalized local **SQLite (`sqflite`)** separating the immutable public literary catalog from private user-created data:

- **Catalog Tables**: `content_items`, `authors`, `sources` (rights & provenance register)
- **Personal Organization**: `favorites`, `bookmarks`, `collections`, `collection_items`, `recently_viewed`
- **Private Writing & Studio**: `writing_docs`, `journal_entries`, `letters`, `studio_designs`
- **Privacy Guarantees**:
  - `android:allowBackup="false"` in `AndroidManifest.xml`
  - Zero network transmission of private writing, journal entries, or letters
  - Optional 4-digit PIN lock for the Private Journal
  - Scoped image picking (no broad external storage permissions)

---

## Tech Stack & Project Structure

- **Framework**: Flutter (Android API 24+ / `compileSdk = 36`, Java 17)
- **Language**: Dart (`^3.13.3`)
- **State Management**: `flutter_riverpod` (`^3.5.0`)
- **Routing**: `go_router` (`^18.2.1`)
- **Local Persistence**: `sqflite` (`^2.4.8`), `shared_preferences` (`^2.5.6`), `path_provider` (`^2.1.7`)
- **Media, Export & Utilities**: `pdf` (`^3.12.0`), `share_plus` (`^13.3.1`), `image_picker` (`^1.2.4`), `flutter_local_notifications` (`^19.5.0`), `timezone` (`^0.10.0`), `audioplayers` (`^6.8.1`), `intl` (`^0.20.3`), `uuid` (`^4.7.0`), `url_launcher` (`^6.3.2`)

```text
├── android/                               # Native Android configuration (API 24+, MainActivity)
├── assets/
│   ├── audio/                             # Synthesized streak celebration chime
│   ├── branding/                          # Splash, onboarding & app branding assets
│   └── content/                           # Bundled public-domain poetry & author JSON packs
├── documents/
│   └── Flirtly_Product_Requirements_Document.pdf  # Full 20-page Product Requirements Document
├── lib/
│   ├── main.dart                          # App entry, startup gate, onboarding & 5-tab shell
│   ├── app/                               # Theme, Riverpod providers & global scaffold keys
│   ├── data/
│   │   ├── database/app_database.dart     # SQLite schema, seeding & queries
│   │   └── seed/                          # Original content & 105 Studio templates
│   ├── domain/models/                     # ContentItem, Author & domain models
│   ├── services/                          # Daily streaks, notifications, PDF export & audio
│   └── ui/
│       ├── screens/                       # Home, Discover, Write, Studio, Library, Detail & Settings
│       └── widgets/                       # Reusable editorial UI components
└── test/                                  # Unit & widget tests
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

### 3. Run Static Analysis & Tests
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
The compiled APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`.  
*(Note: The release build currently uses the debug signing config from the Flutter template for local testing. Configure a production keystore in `android/app/build.gradle.kts` before publishing to Google Play.)*

---

## Testing, Quality & Acceptance Criteria

The project includes automated tests covering core business rules and content integrity:
- `test/services/daily_streak_service_test.dart` — Verifies that daily streaks increment only when both reading and writing activities are completed.
- `test/widget_test.dart` — Verifies stable IDs, valid rights metadata across seed records, and restricted-source enforcement.

Core PRD Acceptance Criteria (`AC-01` – `AC-15`):
- Guest-first usability with zero account walls
- Persistent favorites, bookmarks, recents, and collections across restarts
- Full offline availability for saved content, writing studio, and Quote Studio templates
- Deterministic Quote-to-PNG export matching live preview geometry
- Strict enforcement of content provenance, license metadata, and zero prohibited social/ad/AI surfaces

---

## Documentation

- [Flirtly Product Requirements Document (PDF)](./documents/Flirtly_Product_Requirements_Document.pdf) — Complete 20-page specification covering product vision, feature specs (`F01–F22`), screen requirements, content ingestion pipeline, database schema, error handling, QA gates, and development roadmap.

---

## License & Attributions

The Flirtly application source code is licensed under the [MIT License](./LICENSE).  
Bundled literary content and media retain their respective source licenses and attributions as recorded in the in-app **Sources & Licensing Register**.

- Onboarding photography from Unsplash under the [Unsplash License](https://unsplash.com/license): `photo-1455390582262-044cdead277a` and `photo-1516589178581-6cd7833ae3b2`.
- Streak celebration chime (`assets/audio/streak_celebration.wav`) is an original, locally synthesized sound created for Flirtly.
