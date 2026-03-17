import 'package:flutter_application_1/models/expense.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

/// Starter rows inserted into SQLite for the first app run.
const _sampleRows = [
  {
    'title': 'Groceries',
    'category': 'Food',
    'note': 'Rice, eggs, vegetables, and milk for the week',
    'amount': 72.40,
    'created_at': '2026-03-12T18:15:00.000',
  },
  {
    'title': 'Bus Card Reload',
    'category': 'Transport',
    'note': 'Commute budget for school and errands',
    'amount': 25.00,
    'created_at': '2026-03-13T08:30:00.000',
  },
  {
    'title': 'Internet Bill',
    'category': 'Bills',
    'note': 'Monthly home internet payment',
    'amount': 49.99,
    'created_at': '2026-03-14T09:00:00.000',
  },
  {
    'title': 'Study Snacks',
    'category': 'Food',
    'note': 'Coffee and sandwiches for project work',
    'amount': 18.75,
    'created_at': '2026-03-15T14:10:00.000',
  },
];

/// Reads and writes expense data from the local SQLite database.
class ExpenseApiService {
  ExpenseApiService({String? databaseName})
    : _databaseName = databaseName ?? 'expense_classroom_demo.db';

  static const tableName = 'expenses';

  final String _databaseName;
  Database? _database;

  /// Opens the database once and reuses the same connection after that.
  Future<Database> get _db async {
    if (_database != null) {
      return _database!;
    }

    final databasePath = await getDatabasesPath();
    _database = await openDatabase(
      path.join(databasePath, _databaseName),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            category TEXT NOT NULL,
            note TEXT NOT NULL,
            amount REAL NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');

        await _seed(db);
      },
    );

    return _database!;
  }

  /// Returns all saved expenses sorted by newest first.
  Future<List<Expense>> loadExpenses() async {
    final db = await _db;
    final rows = await db.query(tableName, orderBy: 'created_at DESC, id DESC');

    return rows.map(Expense.fromMap).toList();
  }

  /// Saves a new expense row and returns the created expense object.
  Future<Expense> saveExpense({
    required String title,
    required String category,
    required String note,
    required double amount,
  }) async {
    final db = await _db;
    final createdAt = DateTime.now();

    final row = {
      'title': title,
      'category': category,
      'note': note,
      'amount': amount,
      'created_at': createdAt.toIso8601String(),
    };

    final id = await db.insert(tableName, row);

    return Expense(
      id: id,
      title: title,
      category: category,
      note: note,
      amount: amount,
      createdAt: createdAt,
    );
  }

  /// Deletes one expense row by its database id.
  Future<void> deleteExpense(int id) async {
    final db = await _db;
    await db.delete(tableName, where: 'id = ?', whereArgs: [id]);
  }

  /// Clears the table and inserts the sample rows again.
  Future<List<Expense>> resetSampleData() async {
    final db = await _db;

    await db.transaction((txn) async {
      await txn.delete(tableName);
      await _seed(txn);
    });

    return loadExpenses();
  }

  /// Inserts the predefined sample rows into the expense table.
  Future<void> _seed(DatabaseExecutor db) async {
    final batch = db.batch();

    for (final row in _sampleRows) {
      batch.insert(tableName, row);
    }

    await batch.commit(noResult: true);
  }
}
