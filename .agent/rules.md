# Antigravity Agent Master Rules & Architecture Guardrails

This is the root configuration file for the AI agent. It defines the global execution policy, skill routing criteria, and strict Clean Architecture enforcement across all feature implementations.

---

## 1. Skill Index & Automatic Routing Matrix

Whenever a prompt or task is received, inspect the intent against the routing table below and load the corresponding skill before writing code:

| Task / Domain Area                                                                          | Target Skill File                             | Key Rules Enforced                                                                                                         |
| :------------------------------------------------------------------------------------------ | :-------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------- |
| **New feature scaffolding, layers, domain models, entity mapping, error handling, storage** | `.agent/skills/project-core/SKILL.md`         | Feature-First tree, Pure Entities, Freezed $\leftrightarrow$ Entity Mappers, `Failure` sealed class, `context` extensions. |
| **API requests, Dio setup, tokens, errors, local DB caching, WebSockets**                   | `.agent/skills/network-offline-sync/SKILL.md` | `ApiClient` contract, 401 Queue Lock, Selective Caching Matrix, Drift Table $\leftrightarrow$ Entity Mappers, Indexing.    |
| **Widgets, styling, colors, dark mode, responsive layout, shimmer, images**                 | `.agent/skills/ui-theming/SKILL.md`           | Zero-Hardcoding colors, `AppColorsExtension`, `flutter_screenutil` `.r`/`.w`/`.h`/`.sp`, `AppButton`, `AppTextField`.      |
| **Riverpod providers, notifiers, screen state, pagination, list view rebuilds**             | `.agent/skills/state-management/SKILL.md`     | `@riverpod` code-gen, Freezed UI State, Silent Pull-to-Refresh (`copyWithPrevious`), `.select()` selectors.                |

---

## 2. Non-Negotiable Architecture Guardrails (Universal Laws)

1. **Clean Architecture Isolation:**
   - **Domain Layer:** MUST be 100% pure Dart. Never import Flutter framework (`material.dart`), Dio, Drift, or Riverpod inside `domain/`.
   - **Model Leakage Ban:** Data models (`ProductModel`) and Drift table classes (`MessagesTableData`) MUST NEVER cross into the Domain or Presentation layers. They must be mapped to pure Domain Entities at the Repository boundary.
   - **DataSource Role:** DataSources call `ApiClient` methods (`_client.get(...)`). They do NOT re-initialize or configure Dio.

2. **UI & Theme Discipline:**
   - **Zero Hardcoded Colors:** Raw hex values (e.g., `Color(0xFF...)`) and raw palette colors (e.g., `Colors.blue`) are banned in feature screens. Always use `context.colorScheme` or `context.appColors`.
   - **Responsive Scaling:** Every numerical dimension, font size, and radius must use `flutter_screenutil` extensions (`.w`, `.h`, `.sp`, `.r`).
   - **Widget Structure:** Never write helper methods returning widgets (e.g., `Widget _buildItem()`). Extract them into dedicated `StatelessWidget` or `ConsumerWidget` classes with `const` constructors.

3. **State Management & Rebuild Isolation:**
   - **Code Generation Only:** Always use `@riverpod` annotations (`AsyncNotifier`, `Notifier`, `StreamNotifier`). Deprecated `StateNotifierProvider` or `ChangeNotifier` are strictly forbidden.
   - **Fine-Grained Selectors:** Never watch an entire list notifier inside a child list item. Always use `ref.watch(provider.select(...))` to prevent frame drops during scrolling and pagination.
   - **Non-Blocking Refresh:** Pull-to-refresh must use `.copyWithPrevious(state)` to avoid replacing current list data with full-screen shimmers.

---

## 3. End-to-End Feature Execution Workflow

When instructed to implement a new feature (e.g., _"Build the Cart feature"_), execute the steps in this strict sequence:

```text
[Step 1: Domain]  Define Pure Entity & Repository Interface
       │
[Step 2: Data]    Implement RemoteDataSource (Dio), Freezed Model + Mapper,
       │          (Optional: LocalDataSource + Drift DAO if caching required),
       │          and Repository Implementation.
       │
[Step 3: State]   Create Freezed Sealed UI State & Riverpod AsyncNotifier
       │          with pagination/refresh methods.
       │
[Step 4: UI]      Build Screen & atomic ConsumerWidgets using ScreenUtil,
                  ThemeExtensions, and isolated .select() listeners.
```

---

## 4. Pre-Commit Validation Checklist

Before finalizing any task, verify:

- [ ] No `package:flutter` or 3rd-party dependencies imported in `lib/features/*/domain/`.
- [ ] All API responses are parsed into Freezed models and mapped via `.toEntity()`.
- [ ] No hardcoded colors or raw dimensions used in `presentation/`.
- [ ] Code generation executed without errors (`dart run build_runner build -d`).
- [ ] UI states cleanly handle `hasValue`, `isLoading` (initial shimmer), and `hasError`.
