# Implementation Plan — DEA (Daily Expense Assistant)

## Goal

Build **DEA – Daily Expense Assistant**, an offline-first Android personal finance application focused on controlling weekly spending limits (Monday–Sunday default), monitoring daily allowances, flagging unnecessary expenses, visualizing spending habits, and keeping sensitive INR financial records strictly local on device.

## Technology Stack

- **Framework**: Flutter 3.50.4 / Dart 3.14.4 (Material 3, Light & Dark themes)
- **State Management**: `provider`
- **Local Persistence**: `sqflite` (Android), `sqflite_common_ffi` (unit/widget tests), `sqflite_common_ffi_web` (optional Chrome verification)
- **Analytics Charts**: `fl_chart`
- **Notifications & Permissions**: `flutter_local_notifications`, `timezone`, `permission_handler`
- **Formatting & Export**: `intl` (`en_IN` INR currency formatting), `csv`, `path_provider`, `share_plus`, `file_picker`

## Screens & Navigation

Bottom `NavigationBar` with 4 primary destinations + quick-add FAB:
1. **Dashboard** (`DashboardScreen`): Weekly limit hero card, daily allowance card, threshold warning banner, quick stats, recent transactions, quick actions.
2. **Transactions** (`TransactionsScreen`): Date-grouped transaction history, live search, multi-criteria filters, edit & delete with undo.
3. **Analytics** (`AnalyticsScreen`): Interactive daily spend bar chart, category donut chart, multi-week trend chart, weekly budget history link, spending insights.
4. **Settings** (`SettingsScreen`): Theme mode, weekly/daily limits, notification preferences & permission status, categories, recurring rules, CSV export, JSON backup/restore.

Modal / Sub-routes:
- **Add / Edit Expense** (`AddEditExpenseScreen`)
- **Categories Manager** (`CategoriesScreen`)
- **Weekly Budget History** (`WeeklyHistoryScreen` + week detail view)
- **Recurring Expenses** (`RecurringExpensesScreen`)
- **Budget Configuration** (`BudgetSettingsScreen`)

## Feature-First Architecture (`Source-Code/lib/`)

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   └── routes.dart
├── core/
│   ├── constants/
│   ├── database/
│   ├── errors/
│   ├── services/
│   ├── theme/
│   ├── utils/
│   └── widgets/
└── features/
    ├── analytics/
    ├── budgets/
    ├── categories/
    ├── dashboard/
    ├── expenses/
    ├── recurring/
    └── settings/
```

## SQLite Schema & Migration Plan

- **v1**: `categories`, `expenses` (storing `amount_paise` integer for exact INR math, `is_unnecessary`, indexes on `spent_at` and `category_id`) + 8 default categories.
- **v2**: `budget_settings`, `weekly_budget_snapshots` (preserves v1 user data).
- **v3**: `budget_alert_logs` (per-week threshold alert deduplication, preserves v1–v2 data).
- **v4**: `daily_limit_paise` & `daily_warning_enabled` columns on `budget_settings` (preserves v1–v3 data).
- **v5**: `recurring_rules` table + `recurring_rule_id` & `occurrence_date` columns on `expenses` with partial unique index `(recurring_rule_id, occurrence_date)` to prevent duplicate recurring entries (preserves v1–v4 data).
- **v6**: `app_settings` table for theme, reminder time, week start day, and alert toggles (preserves v1–v5 data).

## 25 Sequential Development Tasks

1. Initialize Flutter Android application.
2. Establish feature-first architecture.
3. Create reusable finance design system.
4. Implement bottom navigation.
5. Build spending dashboard.
6. Create expense models and SQLite persistence.
7. Implement add expense functionality.
8. Implement expense categories.
9. Build transaction history.
10. Add edit and delete transactions.
11. Implement weekly spending limit.
12. Implement weekly spending calculations.
13. Add budget threshold notifications.
14. Implement daily spending limits.
15. Build weekly budget history.
16. Add interactive analytics charts.
17. Build spending insights.
18. Add transaction search and filters.
19. Implement recurring expenses.
20. Add local notifications.
21. Implement settings.
22. Add CSV export.
23. Add JSON backup and restore.
24. Complete testing, accessibility and performance optimization.
25. Finalize release, documentation and CI workflow.
