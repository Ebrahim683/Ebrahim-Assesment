# ebrahim_assesmnent

A Flutter app that shows a list of notices. It supports read/unread state, filters, swipe to toggle read state with undo, attachment chips, localization, theming, offline handling, and empty states.

## How to Run

- Flutter: `3.50.0` (stable)
- Dart: `3.14.0`
- Install dependencies:

```bash
flutter pub get
```

- Run code generation:

```bash
dart run build_runner build --delete-conflicting-outputs
```

- Run the app:

```bash
flutter run
```

- Optional checks:

```bash
dart format .
flutter analyze
flutter test
```

## Key Decisions

- Clean Architecture separates domain, data, and presentation layers.
- Riverpod with `@riverpod` codegen manages state.
- Read/unread state updates use optimistic UI with rollback on failure.
- Empty, shimmer, offline, and error states are handled in the UI.
- `easy_localization` provides English and Bangla text.
- `flutter_screenutil` handles responsive sizing.
- Colors come from `context.colorScheme` and `context.appColors` only.

## What You Cut

- Persistent local database caching for read states across restarts (SharedPreferences stores read IDs only).
- Push notifications.
- Browser launch for attachments (a safe in-app preview sheet is used instead).

## What You Would Do With More Time

- Add unit and widget tests.
- Add persistent local storage for full offline data.
- Add hero animations.
- Add advanced attachment previews.

## AI Usage Log

AI was used to scaffold the feature, refine empty states, add swipe and attachment features, and draft documentation. See [AI_PROMPTS.md](./AI_PROMPTS.md) for the full prompt history.

## Demo Recording

https://github.com/user-attachments/assets/28e76ced-dc29-450d-8822-99c975266965

## Screenshots

<table>
  <tr>
    <td><p>Home</p><img src="screenshots/ss_home.png" width="220" alt="Home" /></td>
    <td><p>Bangla</p><img src="screenshots/ss_bangla.png" width="220" alt="Bangla" /></td>
    <td><p>Dark</p><img src="screenshots/ss_dark.png" width="220" alt="Dark" /></td>
  </tr>
  <tr>
    <td><p>Shimmer</p><img src="screenshots/ss_shimmer.png" width="220" alt="Shimmer" /></td>
    <td><p>Unread filter</p><img src="screenshots/ss_unread_filterred.png" width="220" alt="Unread filter" /></td>
    <td><p>Caught up</p><img src="screenshots/ss_caught_up.png" width="220" alt="Caught up" /></td>
  </tr>
  <tr>
    <td><p>Mark as read</p><img src="screenshots/ss_mark_as_read.png" width="220" alt="Mark as read" /></td>
    <td><p>Swipe</p><img src="screenshots/ss_slide.png" width="220" alt="Swipe" /></td>
    <td><p>Offline</p><img src="screenshots/ss_offline.png" width="220" alt="Offline" /></td>
  </tr>
  <tr>
    <td><p>Error mark as read</p><img src="screenshots/ss_error_mark_as_read.png" width="220" alt="Error mark as read" /></td>
  </tr>
</table>
