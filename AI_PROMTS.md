# AI Prompts & Execution Guide (Kilo Code)

## 1. Project Setup & Directory Structure

Before running the prompts, organize your rules and skill files inside `.kilocode/rules/` at the root of your Flutter project so **Kilo Code** automatically loads all architectural guardrails:

```text
ebrahim_assesment/
├── .kilocode/
│   └── rules/
│       ├── rules.md                  <-- Master architecture & routing rules
│       ├── project-core.md           <-- project-core/SKILL.md
│       ├── network-offline-sync.md   <-- network-offline-sync/SKILL.md
│       ├── state-management.md       <-- state-management/SKILL.md
│       └── ui-theming.md             <-- ui-theming/SKILL.md
├── AI_PROMPTS.md                     <-- Sequential prompt log (Deliverable)
└── lib/
```

## 2. Execution Workflow

1. **Run One Prompt at a Time:** Execute Prompt 1 first, verify `flutter analyze` passes with 0 errors, commit your changes, and then move to the next prompt.
2. **Preserve Context:** Do not paste all prompts together so the free agent maintains clean context and accurate code generation.
3. **Meaningful Git Commits:** Create a clean Git commit after completing each step.

---

## Prompt 1: Core Setup, Theme, Localization & Routing

```markdown
Follow all rules in `.kilocode/rules/` strictly. We are building a single-screen student notices Flutter app using Flutter 3.50+ (Dart 3). Keep the implementation strictly aligned with the assessment scope—no over-engineering.

### Step 1 Tasks:
1. **Dependencies (`pubspec.yaml`)**: Add latest compatible versions of:
   - `flutter_riverpod`, `riverpod_annotation`
   - `freezed_annotation`, `json_annotation`
   - `go_router`, `dio`
   - `shared_preferences`
   - `easy_localization`
   - `flutter_screenutil`
   - `shimmer`
   - Dev dependencies: `build_runner`, `riverpod_generator`, `freezed`, `json_serializable`, `flutter_lints`.
2. **Theme (`lib/core/theme/`)**:
   - Create `AppTheme` with Material 3 `lightTheme` and `darkTheme` using the exact palette from the brief:
     - Primary: `#0891B2`
     - Primary Container / Light Tint: `#E6F6FA`
     - OnSurface / Dark Text: `#0F2530`
     - Error: `#E5484D`
   - Create `AppColorsExtension` (with `copyWith` and `lerp`) for semantic tokens (`unreadCardTint`, `unreadBadge`, `categoryPillBg`, `categoryPillText`) and register it in both Light and Dark themes.
   - Zero hardcoded colors allowed in presentation screens/widgets.
3. **Localization (`assets/translations/en.json` & `bn.json`)**:
   - Setup `easy_localization` for English (`en`) and Bangla (`bn`).
   - Add translation keys for all UI text: `Notices`, `All`, `Unread`, `Classes`, `Exams`, `General`, `Mark all read`, `New`, `You're all caught up`, `No notices yet`, `New notices from your school show up here`, `Couldn't load notices`, `Check your connection and try again.`, `Retry`, `Couldn't mark as read`, `Simulate Next Error`, and relative time strings.
   - Zero hard-coded user text in UI.
4. **Core Errors & Extensions**:
   - Create `lib/core/errors/failures.dart` using `@freezed sealed class Failure` (`network`, `server`, `cache`, `unknown`).
   - Create `lib/core/utils/context_extensions.dart` with `colorScheme`, `textTheme`, `appColors`, and safe `showSnackBar` with optional `SnackBarAction` (for Retry).
5. **Routing & App Bootstrap (`lib/app/routes/` & `lib/main.dart`)**:
   - Configure `GoRouter` with `/` pointing to `NoticesScreen`.
   - Initialize `EasyLocalization`, `SharedPreferencesWithCache`, `ProviderScope`, and `ScreenUtilInit` (`designSize: Size(375, 812)`).

Run `dart run build_runner build -d` and verify `flutter analyze` has 0 errors before finishing.
```

---

## Prompt 2: Domain Layer, Mock Dio API & Local Read Persistence

```markdown
Follow all rules in `.kilocode/rules/` strictly. Enforce Clean Architecture isolation: `lib/features/notices/domain/` must be 100% pure Dart with NO Flutter, Dio, or Freezed imports. Do NOT use Drift/SQLite; use `SharedPreferencesWithCache` only for persisting read IDs.

### Step 2 Tasks (`lib/features/notices/`):
1. **Domain Layer (`domain/`)**:
   - `entities/notice.dart`: Pure immutable `Notice` entity with fields: `id`, `category` (`classes`, `exams`, `general`), `titleEn`, `titleBn`, `bodyEn`, `bodyBn`, `publishedAt`, `isRead`, `attachmentUrl` (optional `String?`). Include `copyWith` and localized getters `localizedTitle(String langCode)` and `localizedBody(String langCode)`.
   - `repositories/notice_repository.dart`: Abstract contract defining:
     - `Future<List<Notice>> getNotices({bool unreadOnly = false})`
     - `Future<void> markAsRead(String id)`
     - `Future<int> markAllAsRead()`
     - `void setFailNextRequest(bool value)`
     - `bool get shouldFailNextRequest`
2. **Mock Data (`assets/mock/notices.json`)**:
   - Create a mock JSON file containing **12 realistic school notices** in English and Bangla (`n_001` through `n_012`), including the 5 starter notices from the brief (`n_001` to `n_005`) plus 7 more across `classes`, `exams`, and `general` with mixed `is_read` flags and 2 notices containing an `attachment_url`.
3. **Mock Dio Adapter (`lib/core/network/mock_notice_adapter.dart`)**:
   - Implement a custom Dio `HttpClientAdapter` (or `Interceptor`) handling:
     - `GET /notices` (supports `?filter=unread`): Returns `{ "server_time": "...", "notices": [...] }` after a **5-second delay** (so skeleton loading is clearly visible).
     - `POST /notices/{id}/read`: Updates in-memory state and returns `{ "id": id, "is_read": true }` after 400ms.
     - `POST /notices/read-all`: Updates all in-memory read states and returns `{ "updated": count }` after 400ms.
   - **Deterministic Debug Failure Switch**: Include a boolean flag `failNextRequest`. When enabled via the UI debug toggle, the very next `GET` or `POST` fails once with a simulated `DioException` and automatically resets `failNextRequest = false` (no random errors).
4. **Data Models & Repository (`data/`)**:
   - `models/notice_model.dart`: `@freezed sealed class NoticeModel` with `fromJson`, `toEntity()`, and `fromEntity()`.
   - `repositories/notice_repository_impl.dart`: Fetches via Dio `ApiClient`, merges/persists read notice IDs in `SharedPreferencesWithCache` (so read flags survive app restarts), maps models to pure `Notice` entities, and maps `DioException` to typed `Failure`.

Run `dart run build_runner build -d` and verify `flutter analyze` passes with 0 errors.
```

---

## Prompt 3: Riverpod Controller & Optimistic Rollback Logic

```markdown
Follow all rules in `.kilocode/rules/` strictly. Use `@riverpod` code generation and `@freezed` sealed states only. No `StateNotifier` or `ChangeNotifier`.

### Step 3 Tasks (`lib/features/notices/presentation/controllers/`):
1. **UI State (`notices_state.dart`)**:
   - Create `@freezed sealed class NoticesState` containing:
     - `List<Notice> notices`
     - `NoticeFilter filter` (enum: `all`, `unread`)
     - `String? selectedCategory` (`null` for all, or `'classes'`, `'exams'`, `'general'`)
     - `String? expandedNoticeId` (tracks the single expanded card in place)
     - `Set<String> inFlightReadIds` (double-tap protection for single read requests)
     - `bool isMarkingAllRead` (double-tap protection for mark-all-read)
     - `bool failNextArmed` (tracks debug failure toggle)
     - Computed getters: `unreadCount`, `visibleNotices` (applies both `filter` and `selectedCategory`).
2. **Controller (`notices_controller.dart`)**:
   - Implement `@riverpod class NoticesController extends _$NoticesController` returning `FutureOr<NoticesState>`.
   - **Silent Pull-to-Refresh**: `refreshSilently()` uses `const AsyncLoading<NoticesState>().copyWithPrevious(state)` so current notices remain visible without triggering full-screen skeletons.
   - **In-Place Expand & Optimistic Mark-as-Read**:
     - `onNoticeTap(Notice notice)`:
       1. Toggle `expandedNoticeId` (expands card in place to show full body; no separate detail screen).
       2. If `!notice.isRead` and `!inFlightReadIds.contains(notice.id)`:
          - Optimistically set `isRead: true` in state immediately (unread badge decrements at once) and add `notice.id` to `inFlightReadIds`.
          - Call `repository.markAsRead(notice.id)`.
          - On success: remove `notice.id` from `inFlightReadIds`.
          - On failure: **Roll back** `isRead` to `false`, remove from `inFlightReadIds`, and emit a friendly error message (`"Couldn't mark as read"`) with retry metadata so the UI shows a SnackBar with a `Retry` button.
   - **Optimistic Mark All Read**:
     - `markAllRead()`: Guards against double taps (`isMarkingAllRead`), snapshots current list, sets all `isRead: true` optimistically, calls `repository.markAllAsRead()`, and rolls back to the snapshot with a friendly Retry SnackBar if the save fails.
   - **Filters & Debug Toggle**:
     - Methods `setFilter(NoticeFilter)`, `setCategory(String?)`, and `toggleDebugFailure()` (arms `repository.setFailNextRequest(true)`).

Run `dart run build_runner build -d` and verify `flutter analyze` passes with 0 errors.
```

---

## Prompt 4: UI Screens, Skeletons, States & Atomic Widgets

```markdown
Follow all rules in `.kilocode/rules/` strictly:
- Zero hardcoded colors (`Color(0x...)` or `Colors.*` are forbidden in `presentation/`). Use `context.colorScheme` and `context.appColors`.
- Use `flutter_screenutil` (`.w`, `.h`, `.sp`, `.r`) for all spacing, sizes, and typography.
- Use `easy_localization` (`.tr()`) for all user-visible text.
- Never write `Widget _build...()` helper methods; extract dedicated `StatelessWidget` or `ConsumerWidget` classes with `const` constructors.
- Keep `NoticesScreen` under 200 lines.
- Use `ref.watch(provider.select(...))` in child widgets to isolate rebuilds.

### Step 4 Tasks (`lib/features/notices/presentation/`):
1. **AppBar (`widgets/notices_app_bar.dart`)**:
   - Displays `Notices` title and unread count pill badge.
   - Action buttons:
     - Language switcher (`EN` / `BN`) calling `context.setLocale(...)`.
     - Light / Dark theme mode toggle.
     - Debug failure switch icon (`Simulate Next Error`) so examiners can test error & rollback states with one tap.
2. **Filter & Action Bar (`widgets/notice_filter_bar.dart`)**:
   - `All` and `Unread` filter chips (with unread count).
   - Category filter chips (`Classes`, `Exams`, `General`) + `Mark all read` button (disabled when `unreadCount == 0` or `isMarkingAllRead` is true).
3. **Notice Card (`widgets/notice_card.dart`)**:
   - **Unread obvious without color alone**:
     - Unread: Bold title, leading unread dot indicator, `New` pill badge, and subtle tinted background (`context.appColors.unreadCardTint`).
     - Read: Regular font weight, muted surface/text tone, no `New` badge.
   - Displays relative timestamp and category pill (`Exams`, `Classes`, `General`).
   - **In-Place Expansion**: Smoothly expands/collapses using `AnimatedSize` to reveal the full notice body text when tapped. Shows an attachment chip if `attachmentUrl != null`.
4. **Loading, Empty & Error States (`widgets/notice_states.dart`)**:
   - **Loading (`NoticeListShimmer`)**: Skeleton placeholders matching the wireframe (rounded square icon box + 2 text bars, 5 rows) using `AppShimmer`, visible during the 5-second initial fetch.
   - **Empty (`NoticeEmptyView`)**:
     - When `Unread` filter is active and 0 unread remain: displays `"You're all caught up"`.
     - When no notices exist at all: circular megaphone icon + `"No notices yet"` + `"New notices from your school show up here"`.
   - **Error (`NoticeErrorView`)**: Circular warning icon + `"Couldn't load notices"` + `"Check your connection and try again."` + primary `Retry` button.
5. **Main Screen (`screens/notices_screen.dart`)**:
   - Integrates `NoticesAppBar`, `NoticeFilterBar`, `RefreshIndicator` (calling `refreshSilently()`), and state rendering (`hasValue`, `isLoading`, `hasError`).
   - Listens to save rollback errors and displays a floating SnackBar (`"Couldn't mark as read"`) with a `RETRY` action button.

Run `dart format .` and `flutter analyze` to confirm 0 errors and 0 warnings.
```

---

## 3. Final Pre-Submission Checklist

- [ ] **Git Commits:** At least 3 meaningful commits pushed to the repository.
- [ ] **Code Quality:** `flutter analyze` and `dart format .` pass with zero errors or warnings.
- [ ] **README.md:** Includes setup instructions, key architectural decisions, trade-offs/cuts, future improvements, and a reference to `AI_PROMPTS.md`.
- [ ] **Visual Proof:** Screenshots of all states (Loading skeleton, Unread/Read list, In-place expanded notice, Empty state, Error state, Save failed rollback SnackBar, Dark mode, Bangla locale) plus a 30-second screen recording.