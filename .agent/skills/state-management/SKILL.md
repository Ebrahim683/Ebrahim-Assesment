---
name: state-management
description: Triggers whenever tasks involve Riverpod state management, code-gen (@riverpod), AsyncNotifier, StreamNotifier, Freezed sealed class UI states, infinite pagination, silent pull-to-refresh, or fine-grained widget rebuild selectors.
globs: "lib/features/**/presentation/controllers/**,lib/features/**/presentation/screens/**,lib/features/**/presentation/widgets/**,lib/core/providers/**"
---

# Riverpod State Management, Freezed Sealed States & Reactive Pagination

This skill governs state management using Riverpod 2.x/3.x code-generation (`@riverpod`), Freezed sealed immutable states, silent background synchronization, infinite pagination, and battery/CPU-efficient widget rebuild isolation.

---

## 1. Provider Selection Decision Matrix

Never use deprecated `StateNotifier` or `ChangeNotifier`. Always use code-generated Riverpod notifiers:

| State Scenario                  | Notifier Type                                            | Example Use Case                                         |
| :------------------------------ | :------------------------------------------------------- | :------------------------------------------------------- |
| **Sync Primitive/State**        | `@riverpod class ... extends _$...`                      | Bottom nav index, form input toggles, active filter IDs  |
| **Async Data / API Operations** | `@riverpod class ... extends _$...(FutureOr<T> build())` | Products list, user profile fetch, submit operations     |
| **Realtime Stream / Local DB**  | `@riverpod Stream<T> ...` or `StreamNotifier`            | Drift database message watcher, connectivity status      |
| **Read-Only DI**                | `@riverpod T ... (Functional Provider)`                  | Injecting `ApiClient`, `MessageDao`, `SharedPreferences` |

---

## 2. Granularity Rules: Single vs. Split Notifiers

- **Single Notifier Rule**: Keep state and actions in the same notifier if they mutate or filter the same collection (e.g., `ProductListController` manages items list, infinite scrolling, category filtering, and silent refresh).
- **Split Notifier Rule**: When a feature contains separate mutation workflows (e.g., submitting an "Add Review" form while reading the reviews list), create a separate notifier (`AddReviewController`). This isolates loading spinners and prevents full-screen rebuilds.

---

## 3. Freezed Sealed Class UI State Model

Pagination and async UI states must be modeled with immutable Freezed sealed classes containing metadata flags.

```dart
// lib/features/product/presentation/controllers/product_list_state.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/product.dart';

part 'product_list_state.freezed.dart';

@freezed
sealed class ProductListState with _$ProductListState {
  const factory ProductListState({
    @Default([]) List<Product> items,
    @Default(1) int page,
    @Default(true) bool hasMore,
    @Default(false) bool isPaginating,
  }) = _ProductListState;
}
```

---

## 4. Production AsyncNotifier: Silent Refresh & Pagination

This controller implementation ensures:

1. **Initial Load**: Returns `AsyncLoading` for shimmer display.
2. **Silent Refresh**: Keeps existing data visible using `copyWithPrevious(state)` while updating in the background.
3. **Infinite Pagination**: Prevents concurrent duplicate calls and appends items immutably.

```dart
// lib/features/product/presentation/controllers/product_list_controller.dart
import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import 'product_list_state.dart';

part 'product_list_controller.g.dart';

@riverpod
class ProductListController extends _$ProductListController {
  @override
  FutureOr<ProductListState> build() async {
    return _fetchPage(page: 1);
  }

  Future<ProductListState> _fetchPage({required int page}) async {
    final repository = ref.read(productRepositoryProvider);
    final items = await repository.getProducts(page: page);
    return ProductListState(
      items: items,
      page: page,
      hasMore: items.length >= 20,
      isPaginating: false,
    );
  }

  /// Non-blocking pull-to-refresh that preserves UI data without triggering shimmers
  Future<void> refreshSilently() async {
    state = const AsyncLoading<ProductListState>().copyWithPrevious(state);
    state = await AsyncValue.guard(() => _fetchPage(page: 1));
  }

  /// Appends next page items to the existing list
  Future<void> fetchNextPage() async {
    final currentState = state.valueOrNull;
    if (currentState == null || currentState.isPaginating || !currentState.hasMore) {
      return;
    }

    // Set pagination flag without clearing data
    state = AsyncData(currentState.copyWith(isPaginating: true));

    try {
      final repository = ref.read(productRepositoryProvider);
      final nextPage = currentState.page + 1;
      final newItems = await repository.getProducts(page: nextPage);

      state = AsyncData(
        currentState.copyWith(
          items: [...currentState.items, ...newItems],
          page: nextPage,
          hasMore: newItems.length >= 20,
          isPaginating: false,
        ),
      );
    } catch (e, st) {
      // Revert pagination flag and keep existing list intact
      state = AsyncData(currentState.copyWith(isPaginating: false));
      state = AsyncError(e, st).copyWithPrevious(state);
    }
  }
}
```

---

## 5. Presentation Layer Integration (Scroll Threshold & Rebuilds)

The screen listens for scroll thresholds to trigger pagination automatically, while isolating the pagination loading indicator to avoid rebuilding the entire list view.

```dart
// lib/features/product/presentation/screens/product_list_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/context_extensions.dart';
import '../controllers/product_list_controller.dart';
import '../widgets/product_card.dart';
import '../widgets/product_list_shimmer.dart';

class ProductListScreen extends ConsumerStatefulWidget {
  const ProductListScreen({super.key});

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 300) {
      ref.read(productListControllerProvider.notifier).fetchNextPage();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(productListControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: RefreshIndicator(
        onRefresh: () => ref.read(productListControllerProvider.notifier).refreshSilently(),
        child: Builder(
          builder: (context) {
            // Existing data remains visible during silent refresh
            if (asyncState.hasValue) {
              final state = asyncState.requireValue;
              if (state.items.isEmpty) {
                return const Center(child: Text('No products found.'));
              }

              return ListView.separated(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(16.r),
                itemCount: state.items.length + (state.hasMore ? 1 : 0),
                separatorBuilder: (_, __) => SizedBox(height: 12.h),
                itemBuilder: (context, index) {
                  if (index == state.items.length) {
                    return const _PaginationLoader();
                  }
                  return ProductCard(product: state.items[index]);
                },
              );
            }

            // Only display shimmer skeleton on cold initial fetch
            if (asyncState.isLoading) {
              return const ProductListShimmer();
            }

            if (asyncState.hasError) {
              return Center(
                child: ElevatedButton(
                  onPressed: () => ref.invalidate(productListControllerProvider),
                  child: const Text('Retry'),
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

/// Dedicated isolated widget observing ONLY the pagination flag
class _PaginationLoader extends ConsumerWidget {
  const _PaginationLoader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPaginating = ref.watch(
      productListControllerProvider.select((s) => s.valueOrNull?.isPaginating ?? false),
    );

    if (!isPaginating) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: const Center(child: CircularProgressIndicator.adaptive()),
    );
  }
}
```

---

## 6. Fine-Grained Widget Selectors Rule

To minimize CPU, battery, and GPU load:

- **DO NOT** watch the full controller inside list items or detail badges:

  ```dart
  // AVOID: Rebuilds every item when pagination or any metadata changes
  final state = ref.watch(productListControllerProvider);
  ```

- **ALWAYS** use `.select()` to scope rebuilds to specific fields:
  ```dart
  // PREFERRED: Rebuilds ONLY when the specific item property changes
  final isPaginating = ref.watch(
    productListControllerProvider.select((s) => s.valueOrNull?.isPaginating ?? false),
  );
  ```
