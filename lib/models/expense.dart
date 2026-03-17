/// Represents one saved expense item.
class Expense {
  const Expense({
    this.id,
    required this.title,
    required this.category,
    required this.note,
    required this.amount,
    required this.createdAt,
  });

  final int? id;
  final String title;
  final String category;
  final String note;
  final double amount;
  final DateTime createdAt;

  /// Creates an expense object from a SQLite row.
  factory Expense.fromMap(Map<String, Object?> map) {
    final amount = map['amount'];

    return Expense(
      id: map['id'] as int?,
      title: map['title'] as String? ?? 'Untitled expense',
      category: map['category'] as String? ?? 'General',
      note: map['note'] as String? ?? 'No note',
      amount: amount is num ? amount.toDouble() : 0,
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
