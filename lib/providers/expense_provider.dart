import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/expense.dart';
import 'package:flutter_application_1/services/expense_api_service.dart';

/// Stores expense data and exposes actions for the UI.
class ExpenseProvider extends ChangeNotifier {
  ExpenseProvider({ExpenseApiService? apiService})
    : _apiService = apiService ?? ExpenseApiService();

  final ExpenseApiService _apiService;

  List<Expense> expenses = [];
  bool isLoading = false;
  bool isSaving = false;
  String? errorMessage;

  /// Returns the fixed demo budget limit.
  double get budgetLimit => 300;

  /// Adds the amount of every expense in the current list.
  double get totalSpent =>
      expenses.fold(0, (total, item) => total + item.amount);

  /// Subtracts the spending total from the budget limit.
  double get remainingBudget => budgetLimit - totalSpent;

  /// Loads all expenses from SQLite.
  Future<void> loadExpenses() =>
      _load(_apiService.loadExpenses, 'Could not load expenses.');

  /// Replaces the database content with the sample rows.
  Future<void> loadSampleData() =>
      _load(_apiService.resetSampleData, 'Could not load the sample data.');

  /// Saves one expense and inserts it at the top of the list.
  Future<bool> saveExpense({
    required String title,
    required String category,
    required String note,
    required double amount,
  }) async {
    try {
      errorMessage = null;
      isSaving = true;
      notifyListeners();

      final expense = await _apiService.saveExpense(
        title: title,
        category: category,
        note: note,
        amount: amount,
      );

      expenses = [expense, ...expenses];
      return true;
    } catch (_) {
      errorMessage = 'Could not save the expense.';
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  /// Deletes one expense and restores it if the delete fails.
  Future<bool> deleteExpense(Expense expense) async {
    if (expense.id == null) {
      return false;
    }

    final oldExpenses = expenses;
    expenses = expenses.where((item) => item.id != expense.id).toList();
    notifyListeners();

    try {
      await _apiService.deleteExpense(expense.id!);
      return true;
    } catch (_) {
      expenses = oldExpenses;
      errorMessage = 'Could not delete the expense.';
      notifyListeners();
      return false;
    }
  }

  /// Runs a list-loading action and updates loading and error state.
  Future<void> _load(
    Future<List<Expense>> Function() action,
    String error,
  ) async {
    errorMessage = null;
    isLoading = true;
    notifyListeners();

    try {
      expenses = await action();
    } catch (_) {
      errorMessage = error;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
