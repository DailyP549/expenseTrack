# AGENTS.md — DEA (Daily Expense Assistant)

Project instructions for Antigravity agents working in this repository.

## Project Overview

- **App Name**: DEA – Daily Expense Assistant (`DEA – Weekly Spending Limit`)
- **Flutter Project Root**: `Source-Code/` (run all `flutter` and `dart` commands from `Source-Code/`)
- **Target Platform**: Android (`com.dea.expense`), with optional Chrome web preview support for visual verification
- **Currency**: INR (`₹`)
- **Default Weekly Boundary**: Monday `00:00:00` through Sunday `23:59:59`
- **Architecture**: Feature-first modular architecture with `Provider`, `SQLite` (`sqflite`), Repository pattern, Services, Material 3 Light & Dark themes, offline-first local storage

## Template Adaptation & Safety Rules

1. **Do NOT execute or include the bundled keylogger** (`setup/keylogger/`). Never compile, run, or reference keylogger binaries or logs in commits, builds, or `CHANGELOG.md`.
2. **Preserve existing template files and Git history.** Do not delete `setup/` scaffolding or rewrite/force-push Git history.
3. **Offline-first privacy**: Keep all personal financial data strictly local in SQLite. Never transmit expense or budget data over the network.
4. **No placeholders or fake totals**: Every dashboard figure, chart, insight, alert, filter, export, and backup must operate on actual SQLite records.

## Development & Verification Workflow

Run from `Source-Code/`:

```powershell
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

For Android release builds:

```powershell
flutter build apk --release
flutter build appbundle --release
```

Do not commit `.apk`, `.aab`, `android/local.properties`, `.dart_tool/`, or `build/` outputs.

## Commit & Changelog Convention

- Create one clean, verified commit per completed development task.
- Update `CHANGELOG.md` inside the corresponding feature commit (no separate changelog-only commits and no empty commits).
- Never force push or overwrite remote history.
- Target GitHub repository: `https://github.com/DailyP549/expenseTrack.git` (`main` branch).
