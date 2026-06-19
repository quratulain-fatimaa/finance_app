# Personal Finance Manager — Core Slice

A working Flutter app: **Dashboard + Add/Edit/Delete Expense**, built with
Riverpod (state) and Hive (local persistence), following clean
architecture. This is a deliberately scoped first slice of a much larger
finance-app spec — see "Scope" below for what's in and what's next.

## Quick start

```bash
flutter pub get
flutter run
```

No `build_runner` step is required to launch — the Hive `TypeAdapter` is
hand-written (see `lib/features/expenses/data/models/expense_model.dart`),
so the app runs immediately after `pub get`.

On first launch, the app seeds itself with ~28 sample expenses spread over
the last 60 days so the dashboard and charts aren't empty.

## Run tests

```bash
flutter test
```

Includes:
- Unit tests for `HiveExpenseRepository` (validation, CRUD, sort order) using an in-memory Hive test box.
- Unit tests for the `Result`/`Failure` utility type.
- Widget tests for the Add/Edit Expense form (validation + successful submit).

## Architecture

```
lib/
├── core/                  # Cross-feature concerns
│   ├── constants/          # ExpenseCategory, PaymentMethod enums + UI metadata
│   ├── theme/               # Material 3 light/dark ThemeData
│   ├── errors/               # Failure types (typed errors, not exceptions)
│   ├── utils/                  # Result<T>, date/currency formatters
│   └── providers/                # Theme mode toggle
├── features/
│   ├── expenses/
│   │   ├── domain/         # Expense entity, ExpenseRepository interface
│   │   │                     (pure Dart — no Hive or Flutter imports)
│   │   ├── data/            # ExpenseModel (Hive), datasource, repository impl
│   │   └── presentation/      # Riverpod providers, screens, widgets
│   └── dashboard/
│       └── presentation/    # Summary cards, pie/bar charts, dashboard screen
├── routes/                # RootShell (bottom-nav between Dashboard/Expenses)
└── main.dart               # Hive init + ProviderScope + MaterialApp
```

**Why it's structured this way:**
- The **domain layer** (`Expense` entity, `ExpenseRepository` abstract class)
  has zero Hive or Flutter imports. It's pure Dart, which is what makes it
  mockable/fakeable in tests (see `FakeExpenseRepository` in the widget test).
- The **data layer** implements the domain's repository interface against
  Hive, and converts low-level exceptions into typed `Failure`s. Validation
  (amount > 0, non-empty description) lives here, in the repository, not
  scattered across UI form validators and the data layer both.
- The **presentation layer** never touches Hive directly — it only calls
  methods on `ExpensesNotifier`, which depends on `ExpenseRepository`
  (the interface, not the Hive implementation) via
  `ref.read(expenseRepositoryProvider)`. Swapping in a remote API later
  means writing a new repository class and changing one provider.

## Scope

**Built in this slice:**
- Dashboard: summary cards (spent this month/today, transaction count, average), 7-day bar chart, category pie chart, recent transactions list.
- Expenses: add, edit, delete (swipe-to-delete), search by description, filter by category, grouped by date.
- Material 3 theming with light/dark mode toggle support (`themeModeProvider`; UI toggle not wired to a settings screen yet).
- Local persistence via Hive — data survives app restarts.
- Unit + widget test coverage for the expense feature.

**Explicitly not built** (from the original full spec — each is a natural
follow-up slice, and each fits the same `features/<name>/{domain,data,presentation}`
pattern already established):
- Authentication (sign up/login, biometrics, social login, OTP)
- Budgeting module (create budget, 50/75/90% alerts)
- Income tracking
- Savings goals
- Financial reports + PDF/Excel/CSV export
- Mock bank API integration
- Bills & reminders, push/local notifications
- AI-powered insights and forecasting
- Offline sync/conflict resolution beyond Hive's local-first storage
- Onboarding/splash screens, full settings screen

Trying to deliver all of the above as one generated artifact produces
code that looks complete but compiles into broken software — that's why
this was scoped down to one working vertical slice rather than stubbed
across twenty.

## Next steps, in order

1. **Budgeting module** — natural next feature; reuses `ExpenseCategory` and the same repository/provider pattern.
2. **Settings screen** — wire the existing `themeModeProvider` to a toggle UI, persist the choice in a Hive `settings_box`.
3. **Income tracking** — mirror the expenses feature structure.
4. **Auth** — add a `features/auth/` module; decide Firebase Auth vs JWT based on whether you want a real backend or to stay fully local-first.
5. **Reports + export** — once budgets/income exist, aggregate across features and add `pdf`/`csv` export packages.

## Notes on dependencies

- `fl_chart` powers both charts; swap for `syncfusion_flutter_charts` if you need more chart types later (gauge, heatmap) — the original spec mentions Syncfusion as an alternative.
- `hive_generator`/`build_runner` are listed as dev dependencies but unused in this slice (the one adapter is hand-written). Keep them if you plan to add more Hive models and want codegen for those instead of hand-writing adapters.
