# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Huseni Hub is a Flutter e-commerce mobile app for "Huseni Stationery & Paper Mart" (Godhra, Gujarat). It covers the full shopping journey: onboarding → auth → browse → cart → checkout → orders → profile. Multi-platform (Android, iOS, Web, Desktop). Currently **presentation-layer only** with in-memory demo data — no backend or Firebase integration yet.

## Commands

```bash
flutter pub get          # Install/sync dependencies
flutter analyze          # Run linter (flutter_lints)
dart format .            # Format all Dart files
flutter run              # Run on connected device/emulator
flutter test             # Run all tests
flutter test test/path/to/test.dart   # Run a single test file

# Code generation (after adding @riverpod annotations or modifying annotated files)
dart run build_runner build --delete-conflicting-outputs
dart run build_runner watch           # Watch mode during development

# Build artifacts
flutter build apk        # Android APK
flutter build ios        # iOS (requires macOS)
flutter build web        # Web
```

## Architecture

**Pattern:** Feature-based with Riverpod state management. Only the `presentation/` layer exists — no `data/` or `domain/` layers yet. All data is in-memory.

```
lib/
├── main.dart            # Entry point — ProviderScope + orientation lock
├── app.dart             # ConsumerWidget with MaterialApp.router + AppTheme.light
├── core/
│   ├── constants/       # Demo product data (DemoProducts), asset paths, UI strings
│   ├── models/          # Product model with variants; DemoProducts static list
│   ├── router/          # GoRouter (56 routes), app_routes.dart for path constants
│   ├── theme/           # AppColors, AppTextStyles, AppSpacing, AppRadius, AppTheme
│   ├── utils/           # Validators, CurrencyFormatter, Responsive
│   └── widgets/         # 14 shared components (see Design System below)
└── features/
    ├── auth/            # Splash, onboarding, phone login, OTP, profile setup
    ├── shell/           # MainShell — bottom nav (mobile) / side rail (tablet+)
    ├── home/            # Home feed, search, notifications
    ├── categories/      # Category & subcategory browsing
    ├── products/        # Listing, detail, write review
    ├── cart/            # Cart, coupon application
    ├── checkout/        # Address select/add, payment, COD confirm, confirmation
    ├── orders/          # History, order detail, tracking, returns
    ├── profile/         # Edit profile, addresses, wishlist, help, about, bulk orders
    └── utility/         # Offers, no-internet, error screens
```

Each feature's `presentation/` folder contains `screens/`, `widgets/`, and `providers/` sub-folders.

## State Management

Riverpod v2 with **manual `NotifierProvider`** — the codebase does not currently use `@riverpod` codegen annotations, so no `.g.dart` files exist. Extend `Notifier<State>` or `AsyncNotifier<State>` and register with `NotifierProvider` directly.

If you introduce `@riverpod` annotations, run `build_runner` to generate `.g.dart` files before the code will compile.

Key provider files:
- `lib/features/auth/presentation/providers/auth_provider.dart` — `AuthNotifier` (isAuthenticated, phone, name) + `OnboardingNotifier`

Most feature screens currently manage local UI state with `setState()` inside `ConsumerStatefulWidget`.

## Navigation

GoRouter (`go_router: ^14`). All routes defined in `lib/core/router/app_router.dart`; path constants in `lib/core/router/app_routes.dart`. The `ShellRoute` wraps the 5 main tabs using `NoTransitionPage` (no animation between tabs). Non-tab transitions use `CustomTransitionPage` with a fade-slide: 320 ms forward / 240 ms reverse. Path parameters (e.g. `/product/:id`, `/order/:id`) are read via `GoRouterState.of(context).pathParameters['id']`.

## Design System

All tokens are in `lib/core/theme/` — never hardcode colors, text styles, or spacing.

**Colors (`AppColors`):**
- Primary Navy `#1C2951` / light `#2D4070`; Accent Gold `#E8A020`; Background Beige `#F5F3EF`
- Semantic: success `#2D9B4E`, warning `#F59E0B`, error `#E63946` (each has a surface variant)
- 8 pastel category tints: cream, mint, lilac, sky, peach, sage, sand, rose

**Typography (`AppTextStyles`):**
- Scale: `displayXl/Lg/Md`, `titleLg/Md`, `bodyLg/Md/Sm`, `labelLg/Md`, `priceLg/Md/Xl`, `priceStrikethrough`
- Font: Poppins (via `google_fonts`) for all styles; JetBrains Mono for `AppTextStyles.mono` (AWB/tracking codes)

**Spacing & Radius (`AppSpacing` / `AppRadius`):**
- `AppSpacing.xs(4)` → `AppSpacing.massive(64)`
- `AppRadius.xs(6)` → `AppRadius.full(100)`; `AppRadius.sheet(24)` for bottom sheets

**Shared widgets in `lib/core/widgets/`:**
`AppButton`, `AppTextField`, `HHBackButton`, `HHCard`, `HHCategoryTile`, `HHCheckoutStepper`, `HHChip`, `HHConfetti`, `HHProductPlaceholder` (shimmer), `HHSectionHeader`, `HHStatusBadge`, `HHStepper`, `NetworkImageWidget`, `ProductCard`

## Responsive Layout

`Responsive.isMobile(context)` / `Responsive.isDesktop(context)` in `lib/core/utils/responsive.dart`. `MainShell` renders `BottomNavigationBar` on mobile and a `SideNavigationRail` (88 px collapsed / 240 px expanded) on tablet+.

## Key Dependencies

| Purpose | Package |
|---|---|
| State | `flutter_riverpod ^2.5.1`, `riverpod_annotation`, `riverpod_generator` |
| Navigation | `go_router ^14` |
| HTTP | `dio ^5.4.3` + `pretty_dio_logger` |
| Local storage | `hive_flutter`, `flutter_secure_storage`, `shared_preferences` |
| Animations | `flutter_animate`, `lottie`, `shimmer` |
| Images | `cached_network_image`, `flutter_svg`, `image_picker` |
| Utilities | `intl`, `fpdart`, `equatable`, `uuid`, `url_launcher`, `share_plus` |
| Code gen | `build_runner`, `json_serializable`, `hive_generator` |

## Adding a New Feature

1. Create `lib/features/<name>/presentation/{screens,widgets,providers}/`
2. Add path constants to `lib/core/router/app_routes.dart` and routes to `app_router.dart`
3. For shared state, extend `Notifier<State>` and register with `NotifierProvider` — or use `@riverpod` annotation + `build_runner`
4. Reference `AppColors`, `AppTextStyles`, `AppSpacing` — never hardcode theme values
5. Wrap with `Responsive` checks if the layout differs on tablet
