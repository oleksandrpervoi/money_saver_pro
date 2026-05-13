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

**Debt & Credit** (`credit_payoff`): Calculates amortization schedules (monthly payment, total interest, per-month breakdown). Currently `main.dart` wires in `CreditPayoffScreen` (a self-contained `StatefulWidget` under `screens/` that calls `PayoffCalculator` directly — **not** the BLoC-based `CreditScreen` under `ui/pages/`). The BLoC version (`CreditCubit` + `CreditScreen`) is fully built but unused in the live app.

**Flips** (`flip_tracker`): Buy/resell profit calculator — tracks purchase price, expenses, sale price, and tax/fees to compute net profit, ROI, margin, and a deal rating. `FlipCubit` and `FlipInputForm` are built; the active `FlipScreen` currently shows a "Coming Soon" placeholder.

## Key notes

- **Dual credit implementations**: `screens/credit_payoff_screen.dart` (active, no BLoC) vs `ui/pages/credit_screen.dart` (BLoC, not wired). `lib_backup_20260512_162541/` preserves the previous `main.dart` that used the BLoC version.
- **Environment variables**: loaded via `flutter_dotenv`. See `.env.example` for required keys (`API_KEY`, `ENVIRONMENT`). The `.env` file must exist at the project root; it is gitignored.
- **Theme**: Material 3, dark, seeded from `Colors.blueGrey`. Applied globally in `main.dart`.
