# Budget Tracker

A Flutter app for recording daily expenses with local SQLite storage.

## Overview

This project uses a simple `Provider + service` structure:

1. The screen collects input and handles UI events.
2. The provider manages state such as the expense list, loading flags, and totals.
3. The service reads and writes data in SQLite.

The app starts with sample expenses already stored in the database so the list is not empty on first launch.

## Features

- Save a new expense
- Load sample expense data
- Swipe to delete an expense
- Pull down to refresh the list
- Tap an expense to view details
- Track budget, spending, and remaining balance

## Storage

- Data is stored in a local SQLite database
- Expenses are saved in the `expenses` table
- Sample rows are inserted when the database is first created
- Sample rows can be restored with the `Load Sample Data` action

## Project Structure

- `lib/main.dart`  
  App entry point and provider setup.
- `lib/models/expense.dart`  
  Expense model used across the app.
- `lib/services/expense_api_service.dart`  
  SQLite setup and expense CRUD methods.
- `lib/providers/expense_provider.dart`  
  App state for loading, saving, deleting, and totals.
- `lib/screens/budget_screen.dart`  
  Main screen that connects the provider to the UI.
- `lib/widgets/budget_widgets.dart`  
  Reusable UI sections used by the budget screen.

## Data Flow

### Load expenses

1. `BudgetScreen` calls `provider.loadExpenses()`.
2. `ExpenseProvider` requests data from `ExpenseApiService`.
3. `ExpenseApiService` reads rows from SQLite.
4. The provider updates the UI.

### Save an expense

1. The form is validated in the screen.
2. The screen calls `provider.saveExpense(...)`.
3. The provider calls `ExpenseApiService.saveExpense(...)`.
4. The service inserts a new row into SQLite.
5. The updated list is shown on screen.

### Delete an expense

1. The user swipes an expense item.
2. The screen calls `provider.deleteExpense(expense)`.
3. The provider removes the item from memory.
4. The service removes the row from SQLite.

## Replacing SQLite With a Real API

If you want to connect this app to a backend later, the main changes belong in `lib/services/expense_api_service.dart`.

Typical replacements:

1. Change `loadExpenses()` to use `http.get(...)`.
2. Change `saveExpense()` to use `http.post(...)`.
3. Change `deleteExpense()` to use `http.delete(...)`.

The provider and most of the screen logic can stay the same.

## Run

```bash
flutter pub get
flutter run
```

## Verify

```bash
dart analyze
flutter test
```
