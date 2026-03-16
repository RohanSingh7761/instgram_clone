# Instagram Flutter Clone

A pixel-faithful Instagram UI clone built with Flutter.

---

## Features

- **Feed** — Infinite-scroll post feed with image carousels, like/save toggles, and double-tap heart animation
- **Stories** — Horizontal story tray with shimmer skeleton loading
- **Pinch-to-zoom** — Overlay-based zoom on any post image, with animated snap-back
- **Shimmer loading** — Skeleton placeholders shown during the initial data fetch
- **Navigation** — 5-tab bottom nav bar (Home, Search, Add, Reels, Profile) with filled/outlined icon states
- **Dark theme** — App-wide dark mode via `ThemeMode.dark`

---

## State Management

This project uses **Provider** (`provider: ^6.1.2`) with Flutter's built-in `ChangeNotifier`.

**Why Provider + ChangeNotifier?**

The app's state surface is narrow — a list of posts, a list of stories, a loading flag, and per-post like/save toggles. `ChangeNotifier` models this naturally as a single `FeedProvider` class with plain Dart fields and `notifyListeners()` calls. There is no need for streams, reducers, or immutable state graphs at this scale.

Provider was chosen specifically because:
- It integrates directly with Flutter's widget tree (`Consumer` / `context.watch`) with zero boilerplate
- `ChangeNotifier` is trivial to test in isolation
- It avoids the complexity overhead of BLoC or Riverpod for a UI-only prototype

The single provider, `FeedProvider`, owns:
- The post list and story list (populated by `PostRepository` with a simulated 1.5 s delay)
- Pagination state (`loadMorePosts`)
- `toggleLike` and `toggleSave` mutators

---

## Project Structure

```
lib/
├── main.dart                  # App entry point, theme, Provider setup
├── main_screen.dart           # 5-tab scaffold
├── models/                    # Immutable value objects (UserModel, StoryModel, PostModel)
├── services/                  # PostRepository — mock data source
├── providers/                 # FeedProvider (ChangeNotifier)
├── components/                # Composed UI pieces (PostCard, StoryTray, StoryAvatar…)
├── widgets/                   # Leaf reusable widgets (PinchZoomImage, shimmer cards)
└── pages/                     # Full-screen pages (Home, Explore, Reels, Profile, Messages)
```

---

## Dependencies

| Package | Purpose |
|---|---|
| `provider` | State management |
| `cached_network_image` | Network image caching |
| `shimmer` | Skeleton loading effect |
| `smooth_page_indicator` | Carousel dot indicator |
| `google_fonts` | Instagram-style logo font (Lobster Two) |

---

## Running the Project

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed (Dart SDK `^3.11.1`)
- A connected device or emulator

> **Windows note:** If your Flutter SDK path contains spaces (e.g. `F:\Flutter SDK\`), APK builds will fail at the Gradle step. Move the SDK to a path without spaces (e.g. `F:\FlutterSDK\`) before building for Android.

### Steps

```bash
# 1. Install dependencies
flutter pub get

# 2. Run on a connected device / emulator
flutter run

# 3. (Optional) Run on a specific platform
flutter run -d chrome          # Web
flutter run -d windows         # Desktop


---

## Static Analysis

```bash
flutter analyze
```
