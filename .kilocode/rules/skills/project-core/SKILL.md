---
name: project-core
description: Triggers whenever tasks involve project scaffolding, folder structure, Clean Architecture layers, naming conventions, typed Failures, BuildContext extensions, Model-to-Entity Mappers, or storage strategy (SecureStorage vs SharedPreferences).
globs: "lib/app/**,lib/core/**,lib/features/**"
---

# Project Core Standards & Architecture Guardrails

This skill governs foundational project architecture, directory conventions, failure handling, model-to-entity data mapping, context shortcuts, and local storage rules for enterprise-grade Flutter applications. The agent MUST strictly enforce these instructions for any foundational code creation.

---

## 1. Architecture Paradigm: Feature-First Clean Architecture

The codebase must follow a strict **Feature-First + Layer-First hybrid** architecture:

```text
lib/
├── app/
│   ├── app.dart                   # Root MaterialApp/App setup
│   ├── observer/                  # ProviderObserver for debugging
│   └── routes/                    # Declarative routing (e.g. go_router)
├── core/                          # Cross-cutting concerns & shared modules
│   ├── constants/                 # Endpoints, asset paths, global keys
│   ├── errors/                    # Strict typed Failures & Exceptions
│   ├── network/                   # Dio abstraction & WebSocket clients
│   ├── database/                  # Drift database tables & DAOs
│   ├── storage/                   # SharedPreferences & SecureStorage
│   ├── theme/                     # AppColorSchemes, ThemeData, ThemeExtensions
│   ├── utils/                     # Extensions, Formatters, Debouncers
│   └── widgets/                   # Universal Design System atomic components
└── features/                      # Domain-driven feature modules
    └── [feature_name]/
        ├── data/
        │   ├── datasources/       # Remote (calls ApiClient methods) & Local (calls Drift DAOs)
        │   ├── models/            # Freezed JSON serializable data models + Mappers
        │   └── repositories/      # Repository implementations (maps Models <-> Entities)
        ├── domain/
        │   ├── entities/          # Pure immutable business models (NO json_serializable)
        │   └── repositories/      # Abstract Repository contracts returning pure Entities
        └── presentation/
            ├── controllers/       # Riverpod Notifiers & States (consumes Entities)
            ├── screens/           # Scaffold screens (< 200 lines rule)
            └── widgets/           # Feature-scoped reusable class widgets
```

### Architectural Layer Boundaries:

1. **Domain Layer:** Pure Dart. Must NEVER import `json_annotation`, `freezed_annotation`, `dio`, or `drift`. Entities must only reflect business logic.
2. **Data Layer:** Owns JSON serialization, network requests, and database persistence.
3. **DataSource vs. Network Client:** DataSources NEVER configure or implement Dio directly. They accept `ApiClient` via constructor and call its methods (`get`, `post`, etc.).
4. **Boundary Rule:** Presentation and Domain layers must NEVER receive a `Model`. Repositories MUST transform `Model` $\rightarrow$ `Entity` before returning data outward, and `Entity` $\rightarrow$ `Model` when submitting payloads inward.

---

## 2. Freezed Model $\leftrightarrow$ Domain Entity Mapper Pattern

To decouple remote API contracts (which change frequently) from internal domain logic, data models and entities are kept strictly separate.

### A. Pure Domain Entity (No Serialization)

```dart
// lib/features/product/domain/entities/product.dart
class Product {
  final String id;
  final String title;
  final double price;
  final String? thumbnail;
  final DateTime createdAt;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    this.thumbnail,
    required this.createdAt,
  });
}
```

### B. Freezed Data Model with Integrated Two-Way Mapper

Models live in the `data` layer, handle JSON keys (snake_case conversion, defaults, null checks), and provide bidirectional transformation methods:

- `toEntity()`: Converts API DTO into clean business domain model.
- `fromEntity()`: Converts domain business entity into API payload model.

```dart
// lib/features/product/data/models/product_model.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/product.dart';

part 'product_model.freezed.dart';
part 'product_model.g.dart';

@freezed
sealed class ProductModel with _$ProductModel {
  const ProductModel._(); // Required for custom methods/getters

  const factory ProductModel({
    required String id,
    @JsonKey(name: 'product_title') required String title,
    @JsonKey(name: 'unit_price') required double price,
    @JsonKey(name: 'image_url') String? imageUrl,
    @JsonKey(name: 'created_at') required String createdAt,
  }) = _ProductModel;

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  /// Model -> Pure Domain Entity
  Product toEntity() {
    return Product(
      id: id,
      title: title,
      price: price,
      thumbnail: imageUrl,
      createdAt: DateTime.tryParse(createdAt) ?? DateTime.now(),
    );
  }

  /// Pure Domain Entity -> Model (for PUT/POST API payloads)
  factory ProductModel.fromEntity(Product entity) {
    return ProductModel(
      id: entity.id,
      title: entity.title,
      price: entity.price,
      imageUrl: entity.thumbnail,
      createdAt: entity.createdAt.toIso8601String(),
    );
  }
}
```

### C. Repository Transformation Enforcement

The repository implementation acts as the security border: it executes the mapper calls so presentation controllers only handle pure Entities.

```dart
// lib/features/product/data/repositories/product_repository_impl.dart
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_data_source.dart';
import '../models/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource _remoteDataSource;

  ProductRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Product>> getProducts({required int page}) async {
    final models = await _remoteDataSource.fetchProducts(page: page);
    // Maps Model list to Entity list
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> createProduct(Product product) async {
    // Maps incoming Domain Entity back to Data Model before network transfer
    final model = ProductModel.fromEntity(product);
    await _remoteDataSource.createProduct(model);
  }
}
```

---

## 3. Naming & Coding Conventions

- **Filenames:** `snake_case.dart` (e.g., `product_remote_data_source.dart`).
- **Classes:** `PascalCase` matching file purpose (e.g., `ProductRemoteDataSourceImpl`).
- **Providers:** `lowerCamelCase` with suffix `Provider` (e.g., `productRepositoryProvider`).
- **No UseCase Over-Engineering:** Do NOT create single-method UseCase classes for basic CRUD. Call the Repository directly from Presentation Controllers. Create UseCases ONLY when combining multiple repositories or executing heavy multi-step business logic.
- **Never Use Function Widgets:** Do NOT write `Widget _buildItem()`. Always extract to dedicated, private or public `StatelessWidget` / `ConsumerWidget` classes with `const` constructors.
- **File Length Limit:** Keep screen files under 200 lines. Extract child sections into dedicated class widgets under `features/<feature>/presentation/widgets/`.

---

## 4. Strict Compile-Time Failure Hierarchy

Never pass raw strings, untyped dynamic errors, or raw exceptions to presentation layers. Use Freezed-based sealed failure unions.

```dart
// lib/core/errors/failures.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

@freezed
sealed class Failure with _$Failure {
  const factory Failure.network({
    @Default('No internet connection. Check network settings.') String message,
  }) = NetworkFailure;

  const factory Failure.server({
    required int statusCode,
    required String message,
  }) = ServerFailure;

  const factory Failure.unauthorized({
    @Default('Session expired. Please log in again.') String message,
  }) = UnauthorizedFailure;

  const factory Failure.cache({
    @Default('Failed to read or write local data.') String message,
  }) = CacheFailure;

  const factory Failure.unknown({
    @Default('An unexpected error occurred.') String message,
  }) = UnknownFailure;
}
```

---

## 5. Production Context Extensions

Centralize context lookups with automatic mounted guards for snackbars, screen dimensions, and theming.

```dart
// lib/core/utils/context_extensions.dart
import 'package:flutter/material.dart';

extension BuildContextCoreX on BuildContext {
  // Theme & Typography Shortcuts
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;

  // Responsive Breakpoints
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;
  bool get isMobile => screenWidth < 600;
  bool get isTablet => screenWidth >= 600;

  // Safe UI Feedback with automatic mounted guard
  void showSnackBar({
    required String message,
    bool isError = false,
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: textTheme.bodyMedium?.copyWith(
              color: isError ? colorScheme.onError : colorScheme.onInverseSurface,
            ),
          ),
          backgroundColor: isError ? colorScheme.error : colorScheme.inverseSurface,
          behavior: SnackBarBehavior.floating,
          duration: duration,
          action: action,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
  }

  void showErrorSnackBar(String message) => showSnackBar(message: message, isError: true);
  void showSuccessSnackBar(String message) => showSnackBar(message: message, isError: false);
}
```

---

## 6. Storage Division of Concerns

1. **`flutter_secure_storage`:** MUST be used for sensitive credentials (JWT Access Tokens, Refresh Tokens, Encryption Keys).
2. **`SharedPreferencesWithCache`:** MUST be used ONLY for non-sensitive, primitive settings (App theme index, Locale/language code, Onboarding finished flag).
3. **DO NOT** store raw complex JSON strings or large arrays in SharedPreferences. Complex entities belong in Drift (SQLite).
