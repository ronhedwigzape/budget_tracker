import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/expense.dart';
import 'package:flutter_application_1/providers/expense_provider.dart';

/// Shows the budget summary and quick actions.
class BudgetOverviewCard extends StatelessWidget {
  const BudgetOverviewCard({
    super.key,
    required this.provider,
    required this.onRefresh,
    required this.onSave,
    required this.onLoadSample,
  });

  final ExpenseProvider provider;
  final VoidCallback? onRefresh;
  final VoidCallback? onSave;
  final VoidCallback onLoadSample;

  /// Builds the summary card shown at the top of the screen.
  @override
  Widget build(BuildContext context) {
    final color = provider.remainingBudget < 0
        ? const Color(0xFF9C4A38)
        : const Color(0xFF2E5B66);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Budget Overview',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Track your spending, save new expenses, and pull down to refresh the list.',
            style: TextStyle(color: Colors.white70, height: 1.4),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _SummaryBox(
                label: 'Budget',
                value: '\$${provider.budgetLimit.toStringAsFixed(0)}',
              ),
              const SizedBox(width: 8),
              _SummaryBox(
                label: 'Spent',
                value: '\$${provider.totalSpent.toStringAsFixed(2)}',
              ),
              const SizedBox(width: 8),
              _SummaryBox(
                label: 'Left',
                value: '\$${provider.remainingBudget.toStringAsFixed(2)}',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: onRefresh,
                  child: Text(provider.isLoading ? 'Loading...' : 'Refresh'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: onSave,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white70),
                  ),
                  child: Text(provider.isSaving ? 'Saving...' : 'Save'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: onLoadSample,
            icon: const Icon(Icons.restart_alt),
            label: const Text('Load Sample Data'),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFFFE2B8),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shows the form fields used to create a new expense.
class ExpenseFormCard extends StatelessWidget {
  const ExpenseFormCard({
    super.key,
    required this.titleController,
    required this.categoryController,
    required this.amountController,
    required this.noteController,
  });

  final TextEditingController titleController;
  final TextEditingController categoryController;
  final TextEditingController amountController;
  final TextEditingController noteController;

  /// Builds the card that contains the expense input fields.
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add Expense',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const _GuideCard(),
            const SizedBox(height: 12),
            _ExpenseField(
              controller: titleController,
              label: 'Title',
              hintText: 'Groceries',
              icon: Icons.receipt_long_outlined,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ExpenseField(
                    controller: categoryController,
                    label: 'Category',
                    hintText: 'Food',
                    icon: Icons.category_outlined,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ExpenseField(
                    controller: amountController,
                    label: 'Amount',
                    hintText: '42.50',
                    icon: Icons.attach_money_outlined,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _ExpenseField(
              controller: noteController,
              label: 'Note',
              hintText: 'Short description',
              icon: Icons.note_alt_outlined,
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }
}

/// Displays one expense row with tap and swipe actions.
class ExpenseItemCard extends StatelessWidget {
  const ExpenseItemCard({
    super.key,
    required this.expense,
    required this.onDelete,
    required this.onTap,
  });

  final Expense expense;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  /// Builds a dismissible card for one expense item.
  @override
  Widget build(BuildContext context) {
    final id = expense.id ?? expense.createdAt.millisecondsSinceEpoch;

    return Dismissible(
      key: ValueKey(id),
      background: const _DeleteBackground(alignment: Alignment.centerLeft),
      secondaryBackground: const _DeleteBackground(
        alignment: Alignment.centerRight,
      ),
      onDismissed: (_) => onDelete(),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          onTap: onTap,
          title: Text(
            expense.title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '${expense.category} • ${formatExpenseDate(expense.createdAt)}\n${expense.note}',
            ),
          ),
          isThreeLine: true,
          trailing: Text(
            '- \$${expense.amount.toStringAsFixed(2)}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFFB24A35),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows the latest provider error in a small highlighted box.
class ErrorMessageCard extends StatelessWidget {
  const ErrorMessageCard({super.key, required this.message});

  final String message;

  /// Builds the error message container.
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1EC),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(message, style: const TextStyle(color: Color(0xFF7A3528))),
    );
  }
}

/// Opens a bottom sheet with the full details of one expense.
void showExpenseDetailsSheet(BuildContext context, Expense expense) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                expense.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text('Category: ${expense.category}'),
              Text('Amount: \$${expense.amount.toStringAsFixed(2)}'),
              Text('Created: ${formatExpenseDate(expense.createdAt)}'),
              const SizedBox(height: 12),
              const Text('Note', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(expense.note),
            ],
          ),
        ),
      );
    },
  );
}

/// Converts a date into a short readable label.
String formatExpenseDate(DateTime dateTime) {
  const monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  return '${monthNames[dateTime.month - 1]} ${dateTime.day}, ${dateTime.year}';
}

class _GuideCard extends StatelessWidget {
  const _GuideCard();

  /// Builds the short usage guide shown above the form.
  @override
  Widget build(BuildContext context) {
    return const Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Guide',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Pull down to refresh your expense list'),
            Text('Use Save to add a new expense'),
            Text('Swipe a card to remove it'),
          ],
        ),
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  const _SummaryBox({required this.label, required this.value});

  final String label;
  final String value;

  /// Builds one number box inside the budget summary row.
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpenseField extends StatelessWidget {
  const _ExpenseField({
    required this.controller,
    required this.label,
    required this.icon,
    this.hintText,
    this.keyboardType,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? hintText;
  final TextInputType? keyboardType;
  final int maxLines;

  /// Builds a reusable text field for the expense form.
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: const Color(0xFFF8F4ED),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground({required this.alignment});

  final Alignment alignment;

  /// Builds the red swipe background shown while deleting an item.
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.red.shade400,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Icons.delete, color: Colors.white),
    );
  }
}
