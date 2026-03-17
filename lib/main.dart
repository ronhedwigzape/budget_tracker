import 'package:flutter/material.dart';
import 'package:flutter_application_1/providers/expense_provider.dart';
import 'package:flutter_application_1/screens/budget_screen.dart';
import 'package:provider/provider.dart';

/// Starts the budget tracker app.
void main() {
  runApp(const MyApp());
}

/// Root widget that provides app-wide state.
class MyApp extends StatelessWidget {
  const MyApp({super.key, this.expenseProvider});

  final ExpenseProvider? expenseProvider;

  /// Builds the app theme and injects the expense provider.
  @override
  Widget build(BuildContext context) {
    final app = MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E5B66),
          primary: const Color(0xFF2E5B66),
          secondary: const Color(0xFFF2A65A),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F1E6),
      ),
      home: const BudgetScreen(),
    );

    if (expenseProvider != null) {
      return ChangeNotifierProvider.value(value: expenseProvider!, child: app);
    }

    return ChangeNotifierProvider(create: (_) => ExpenseProvider(), child: app);
  }
}
