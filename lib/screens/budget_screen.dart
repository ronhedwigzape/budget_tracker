import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/expense.dart';
import 'package:flutter_application_1/providers/expense_provider.dart';
import 'package:flutter_application_1/widgets/budget_widgets.dart';
import 'package:provider/provider.dart';

/// Main screen for viewing, adding, and deleting expenses.
class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  /// Creates the mutable state used by the budget screen.
  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final _titleController = TextEditingController();
  final _categoryController = TextEditingController(text: 'Food');
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  /// Loads saved expenses after the first frame is shown.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExpenseProvider>().loadExpenses();
    });
  }

  /// Disposes the text controllers when the screen is removed.
  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  /// Validates the form fields and saves a new expense.
  Future<void> _saveExpense() async {
    final provider = context.read<ExpenseProvider>();
    final amount = double.tryParse(_amountController.text.trim());

    if (_titleController.text.trim().isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a title and a valid amount.')),
      );
      return;
    }

    final saved = await provider.saveExpense(
      title: _titleController.text.trim(),
      category: _categoryController.text.trim().isEmpty
          ? 'General'
          : _categoryController.text.trim(),
      note: _noteController.text.trim().isEmpty
          ? 'Added from the form'
          : _noteController.text.trim(),
      amount: amount,
    );

    if (!mounted) {
      return;
    }

    if (saved) {
      _titleController.clear();
      _categoryController.text = 'Food';
      _amountController.clear();
      _noteController.clear();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Expense saved.')));
    }
  }

  /// Deletes the selected expense and shows a result message.
  Future<void> _deleteExpense(Expense expense) async {
    final deleted = await context.read<ExpenseProvider>().deleteExpense(
      expense,
    );

    if (!mounted) {
      return;
    }

    if (deleted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Expense deleted.')));
    }
  }

  /// Builds the budget screen and listens to provider updates.
  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Budget Tracker')),
          body: RefreshIndicator(
            onRefresh: provider.loadExpenses,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                BudgetOverviewCard(
                  provider: provider,
                  onRefresh: provider.isLoading ? null : provider.loadExpenses,
                  onSave: provider.isSaving ? null : _saveExpense,
                  onLoadSample: provider.loadSampleData,
                ),
                const SizedBox(height: 16),
                ExpenseFormCard(
                  titleController: _titleController,
                  categoryController: _categoryController,
                  amountController: _amountController,
                  noteController: _noteController,
                ),
                if (provider.errorMessage != null) ...[
                  const SizedBox(height: 16),
                  ErrorMessageCard(message: provider.errorMessage!),
                ],
                const SizedBox(height: 20),
                const Text(
                  'Expenses',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tap a card for details. Swipe a card to delete it.',
                ),
                const SizedBox(height: 12),
                if (provider.isLoading && provider.expenses.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (provider.expenses.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No expenses found. Add one or load sample data.',
                      ),
                    ),
                  )
                else
                  ...provider.expenses.map(
                    (expense) => ExpenseItemCard(
                      expense: expense,
                      onDelete: () => _deleteExpense(expense),
                      onTap: () => showExpenseDetailsSheet(context, expense),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
