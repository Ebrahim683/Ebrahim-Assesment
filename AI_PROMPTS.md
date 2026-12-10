# AI Prompts Log

This file records the prompts used to build and refine the Notices feature in this Flutter app. Each prompt block is listed in the order it was used.

## Prompt 1

Context/goal: Set up the Flutter project with Clean Architecture, Riverpod codegen, easy_localization, and flutter_screenutil for the Notices feature.

```text
Build a Flutter Notices feature using Clean Architecture with Riverpod @riverpod codegen, easy_localization, flutter_screenutil, and a mock API adapter. Add a notice list with read/unread state, shimmer loading, offline handling, empty states, and mark-all-read with undo.
```

## Prompt 2

Context/goal: Adjust empty states so the Unread filter shows a caught-up view and the All list keeps a no-notices wireframe, while keeping pull-to-refresh available.

```text
Make the Unread filter show a "You're all caught up" view when there are zero unread notices. Keep "No notices yet" for an empty All list. Make the empty view scrollable so pull-to-refresh still works.
```

## Prompt 3

Context/goal: Add the optional bonus features: swipe to mark read/unread with undo, and an attachment chip when a notice has a link.

```text
Add swipe to mark read or unread with undo, and an attachment chip when a notice has a link. Implement toggleReadStatus(Notice) on the controller, markAsUnread in the repository/adapter/SharedPreferencesWithCache, a Dismissible with confirmDismiss returning false, themed backgrounds, a SnackBar with UNDO, attachment chips from attachment_url, and at least 3 mock notices with URLs.
```

## Prompt 4

Context/goal: Make the swipe UNDO action restore the exact previous read/unread state instead of blindly toggling.

```text
Ensure the swipe-to-toggle read/unread feature includes a working UNDO SnackBar action. Capture previousIsRead before toggling, call toggleReadStatus(notice), show a floating SnackBar with marked_as_read or marked_as_unread, and add an UNDO action that calls setNoticeReadStatus(notice.id, previousIsRead). Add the required undo translations.
```

## Prompt 5

Context/goal: Create the final project deliverables documentation.

```text
Update README.md and create AI_PROMPTS.md in the root directory. Document how to run the app, key decisions, scoped-out features, future improvements, AI usage, the demo recording, and all 10 screenshots in a 3-column grid.
```
