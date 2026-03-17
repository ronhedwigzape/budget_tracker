import 'package:flutter/material.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/models/expense.dart';
import 'package:flutter_application_1/providers/expense_provider.dart';
import 'package:flutter_application_1/services/expense_api_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// Verifies that the main budget screen renders seeded expense data.
void main() {
  testWidgets('shows the SQLite lesson screen and seeded expense', (
    tester,
  ) async {
    final provider = ExpenseProvider(apiService: _FakeExpenseApiService());
    await provider.loadExpenses();

    await tester.pumpWidget(MyApp(expenseProvider: provider));
    await tester.pump();

    expect(find.text('Budget Tracker'), findsOneWidget);
    expect(find.text('Budget Overview'), findsOneWidget);
    expect(find.text('Refresh'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Quick Guide'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Lunch'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Lunch'), findsOneWidget);
  });
}

class _FakeExpenseApiService extends ExpenseApiService {
  /// Returns one fixed expense so the widget test stays predictable.
  @override
  Future<List<Expense>> loadExpenses() async {
    return [
      Expense(
        id: 1,
        title: 'Lunch',
        category: 'Food',
        note: 'Classroom sample expense',
        amount: 12.50,
        createdAt: DateTime(2026, 3, 16),
      ),
    ];
  }
}
