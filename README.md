# 城市碎片 · City Fragments

> 把你住的城市，一點一點收集起來。

A Flutter app that turns the streets you walk every day into a quiet, slow,
collectible journal — old signs, rainy arcades, alley cats, the orange
window of a 7-11 at 1 a.m. iOS-first Cupertino design, warm earthy palette,
zero-database mock data so the experience is the contract.

## What it is

Five tabs, one quiet ritual:

- **今日** — daily task, streak, district unlock progress, friend stream.
- **地圖** — fog-of-war Taipei. Locked districts are inked over; collecting
  a fragment burns a 200m halo through the fog. Toggle "迷霧 ↔ 全圖".
- **收藏** — three dex modes: 主題 / 行政區 / 時間段. Theme detail page
  with locked grid slots like a Pokédex.
- **動態** — friends / 同城 / 今日任務 / 精選 segmented feed with warm
  reactions (`我懂` / `想去` / `太台北` / `好溫柔` / `下次帶我`) and
  inspiration verbs (`想去這裡`, `我也做這個任務`, `收藏靈感`).
- **我的** — city persona, stats, public preview, share dex via card or QR.

A floating `+` button opens the four-step capture flow (照片 → 故事 →
位置主題 → 隱私 + 預覽). Long-press it for **快速儲存** when you only have
3 seconds.

## Product loops the app encourages

1. **每日任務** — open → today task → photo + sentence → unlock progress.
2. **隨手記錄** — see something → 3-second capture → auto-fill location/
   weather/metro/task → one sentence → save.
3. **圖鑑成就** — fragments accumulate into theme/district/time dex.
4. **回憶** — week/month later, see your city footprint.
5. **輕社交** — friends' fragments, react, do the same task. **Not**
   Instagram-style stimulation.

## Architecture

```
lib/
├── app/
│   └── app.dart                    # CupertinoApp shell + AppServicesScope
├── main.dart                       # 6-line entry
├── core/
│   ├── app_services.dart           # InheritedWidget DI for repositories
│   ├── theme/                      # colors, text styles, dimensions, theme
│   └── widgets/                    # AppScaffold, AppCard, AppButton,
│                                   #   AppChip, AppProgressBar,
│                                   #   AppSegmentedControl, AppEmptyState,
│                                   #   AppPrivacyBadge, AppShareSheet,
│                                   #   CityFragmentCard, CityIllustration
├── domain/
│   ├── models/                     # CityFragment, CityTheme, CityTask,
│   │                               #   AppUser, AppBadge
│   └── repositories/               # FragmentRepository, ThemeRepository,
│                                   #   TaskRepository, UserRepository
├── data/
│   ├── mock/                       # MockFragments / MockThemes /
│   │                               #   MockTasks / MockUser /
│   │                               #   TaipeiDistricts (12 polygons)
│   └── repositories/               # Mock implementations of the four
│                                   #   repository interfaces
└── features/
    ├── onboarding/                 # 4-page intro
    ├── main_scaffold.dart          # CupertinoTabScaffold + create FAB
    ├── today/                      # Today page (FutureBuilder + repos)
    ├── map/                        # Fog-of-war map with district polygons
    ├── collection/                 # Three dex modes + theme detail
    ├── feed/                       # Friend / city / task / curated feed
    ├── profile/                    # Persona, stats, share entries
    ├── create_fragment/            # 4-step flow + quick-save
    ├── fragment_detail/            # Big-image hero + share sheet
    └── share/                      # Fragment card / dex card / public
                                    #   profile preview pages
```

### Why this shape

- **Domain layer** has no Flutter imports except for `CityTheme.icon/color`
  (UI carries those for now — easy to peel into a `ThemeIcons` adapter
  later if the model goes JSON).
- **Repositories return Futures**, even though the mock impl is sync, so
  swapping in Supabase / Firebase doesn't change a single call site.
- **AppServices + AppServicesScope** is a 50-line InheritedWidget instead
  of Riverpod or Provider. Once state grows beyond `setState + Future`
  (e.g. live feed updates, optimistic reactions), graduate to Riverpod —
  the seams are already there.

## Mock data

- **12 themes** in `mock_themes.dart` — each is a `(name, description,
  icon, color, targetCount)` tuple.
- **15 tasks** in `mock_tasks.dart` — daily flavors like "找一個你平常會
  忽略的招牌", "拍一張今天最像你心情的台北角落".
- **10 fragments** in `mock_fragments.dart` — real Taipei coordinates
  (中山, 大安, 萬華, 中正, 永康街, 基隆河堤…) with Unsplash placeholder
  photos so the feed feels like real Taipei.
- **12 districts** in `taipei_districts.dart` — hand-tuned simplified
  bounding boxes, ready to replace with real GeoJSON.

Visualisations are CustomPainter (`CityIllustration`) — no PNG asset
pipeline yet.

## Running it

```bash
flutter pub get
flutter analyze        # clean
flutter test           # 4 smoke tests, all green
flutter run            # iOS simulator preferred; Android works
flutter build apk --debug
```

iOS-specific build needs macOS; on Windows we ship to Android for QA.

## Pulling in a real backend

Plan: when ready, drop in `SupabaseFragmentRepository` next to
`MockFragmentRepository` and switch the factory:

```dart
factory AppServices.live(SupabaseClient client) => AppServices(
  fragments: SupabaseFragmentRepository(client),
  themes: SupabaseThemeRepository(client),
  tasks: SupabaseTaskRepository(client),
  users: SupabaseUserRepository(client),
);
```

Suggested PostgreSQL schema (matches the domain models): `users`,
`city_fragments`, `themes`, `fragment_themes`, `tasks`, `task_themes`,
`reactions`, `badges`, `user_badges`, `follows`. Storage bucket for
fragment photos. Row-level security on `city_fragments.visibility`.

## What's next (not in this branch)

Queued for next branch (`device-integration-v1` or similar):

- Real camera + geolocator: drop in `image_picker` and `geolocator`,
  wire iOS / Android permission descriptors, replace the mock
  `_imageUrl` URL with a local file path.
- Notifications: weather-aware, low-frequency, opt-in late.
- Real Taipei GeoJSON: replace the bounding-box polygons in
  `taipei_districts.dart` with the open-data shapefile.
- Real persistence: drop in `SupabaseFragmentRepository` next to
  `MockFragmentRepository` (see "Pulling in a real backend" below).
- i18n: extract zh-TW strings to ARB files; the app currently
  hardcodes Traditional Chinese throughout.

Already shipped on `product-logic-v1`:

- Achievement engine (theme/district/time/behavior badges + streak).
- City persona derived from behavior (11 personas with reason text).
- Recap (week / month / year-on-year ±7 days).
- Search + filter + inbox.
- Task packs (4 mock packs, 2 free / 2 paid).
- Friend graph + want-to-go list + co-task model.
- PNG export via RepaintBoundary + share_plus.

## Conventions

- iOS-first, Cupertino widgets where they exist; reach into Material only
  when forced (`SliverAppBar` is the one current exception).
- Don't add a comment unless the *why* isn't obvious. UI has zero comments
  on purpose — names should carry the meaning.
- One feature folder owns its files end-to-end: page + private widgets
  in the same file unless a private widget grows past ~150 lines.
- Repository methods are always `Future<T>` — even the mocks return
  futures so callers don't depend on sync behaviour.
- Every page that fetches data uses `FutureBuilder` and shows a
  `CupertinoActivityIndicator` while loading. Empty states use
  `AppEmptyState`.
