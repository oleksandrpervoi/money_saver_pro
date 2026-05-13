# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
flutter pub get          # Install dependencies
flutter run              # Run on connected device/emulator
flutter run -d web       # Run in browser
flutter analyze          # Lint (uses flutter_lints via analysis_options.yaml)
flutter test             # Run all tests
flutter test test/widget_test.dart  # Run a single test file
flutter build web        # Build web output (goes to build/web/)
```

## Architecture

Feature-first structure under `lib/features/`. Each feature follows the same layer pattern:

```
features/<feature>/
  models/        # Plain Dart data classes with copyWith and computed properties
  cubit/         # BLoC Cubit + State (state file declared with `part of`)
  ui/
    pages/       # Screen widgets, wire up BlocProvider here
    widgets/     # Reusable sub-widgets
  logic/         # Pure calculation utilities (no Flutter/BLoC dependencies)
  repositories/  # Data persistence (currently stubbed with TODOs)
  screens/       # Legacy StatefulWidget screens (pre-BLoC refactor)
```

**State management**: `flutter_bloc` Cubit pattern. States extend `Equatable`. Cubits hold no Flutter imports — only `models/` and `logic/` are imported there.

## Features

**Navigation order**: Household (0) → Flips (1) → Loans (2) → Settings (3). History was removed from the nav bar; it's accessible via Settings → "View Flip History".

**Household Budget** (`household`): Monthly/annual household expense tracker with 5 sections (Housing, Utilities, Transportation, Food, Custom). Persists via untyped Hive box `'household'` using `toMap()`/`fromMap()` — no codegen. `HouseholdCubit` debounces saves (600ms). `HouseholdScreen` wraps a `_HouseholdBody` StatefulWidget that holds all TextEditingControllers and syncs to the cubit on change.

**Loans** (`credit_payoff`): Two-mode loan calculator — "Monthly Payment" (given a payment, compute payoff time) and "Payoff Time" (given a term, compute required payment). Uses `CreditCubit` + `CreditScreen` (BLoC). `PayoffCalculator` handles amortization math.

**Flips** (`flip_tracker`): Buy/resell profit calculator. `FlipRecord` stored in typed Hive box `flip_records` (typeId: 0, codegen via `flip_record.g.dart`). History screen (`FlipHistoryScreen`) accessible from Settings. `FlipDraftCubit` acts as message bus from History → Calculator ("Calculate Again").

## Key notes

- **Single Scaffold**: Only `MainScreen` owns a `Scaffold`. All child screens return plain widgets (no nested Scaffold) to avoid Flutter web NavigationBar hiding bug.
- **Hive boxes**: `flip_records` (typed, FlipRecord adapter), `settings` (untyped), `household` (untyped). All three must be opened in `main()` and in `setUpAll` of `widget_test.dart`.
- **`part of` pattern**: State files (e.g. `credit_state.dart`, `household_state.dart`) use `part of` — import the cubit file, never the state file directly.
- **Theme**: Material 3, dark, seeded from `Colors.blueGrey`. Applied globally in `main.dart`.
- **Web deployment**: GitHub Actions → GitHub Pages. URL: `https://oleksandrpervoi.github.io/money_severpro/`
