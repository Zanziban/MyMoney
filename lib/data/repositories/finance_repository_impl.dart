import '../../core/utils/category_helper.dart';
import '../../domain/repositories/finance_repository.dart';
import '../datasources/local_database.dart';
import '../models/budget_model.dart';
import '../models/transaction_model.dart';
import '../models/wallet_model.dart';

typedef AmountMap = Map<String, double>;

class FinanceRepositoryImpl implements FinanceRepository {
  final LocalDatabase localDatabase;

  FinanceRepositoryImpl(this.localDatabase);

  String _nextMonthPrefix(String monthYear) {
    final parts = monthYear.split('-');
    if (parts.length != 2) return '$monthYear\uffff';
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    if (year == null || month == null) return '$monthYear\uffff';
    final nextDate = DateTime(year, month + 1, 1);
    return '${nextDate.year.toString().padLeft(4, '0')}-${nextDate.month.toString().padLeft(2, '0')}';
  }

  @override
  Future<double> getTotalBalance() async {
    final db = await localDatabase.database;
    final res = await db.rawQuery('SELECT SUM(balance) as total FROM wallets');
    final val = res.first['total'];
    return val == null ? 0.0 : (val as num).toDouble();
  }

  @override
  Future<List<WalletModel>> getWallets() async {
    final db = await localDatabase.database;
    final rows = await db.query('wallets', orderBy: 'id ASC');
    return rows.map((e) => WalletModel.fromMap(e)).toList();
  }

  @override
  Future<void> insertWallet({
    required String name,
    required double balance,
    String icon = 'account_balance_wallet',
  }) async {
    final db = await localDatabase.database;
    await db.insert('wallets', {
      'name': name.trim(),
      'balance': balance,
      'icon': icon,
    });
  }

  @override
  Future<void> updateWallet({
    required int id,
    required String name,
    required double balance,
    String? icon,
  }) async {
    final db = await localDatabase.database;
    final values = <String, dynamic>{
      'name': name.trim(),
      'balance': balance,
    };
    if (icon != null) {
      values['icon'] = icon;
    }
    await db.update(
      'wallets',
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> deleteWallet(int id) async {
    final db = await localDatabase.database;
    await db.transaction((txn) async {
      await txn.delete(
        'transactions',
        where: 'wallet_id = ? OR target_wallet_id = ?',
        whereArgs: [id, id],
      );
      await txn.delete(
        'wallets',
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  @override
  Future<List<TransactionModel>> getRecentTransactions({int limit = 4}) async {
    final db = await localDatabase.database;
    final rows = await db.rawQuery('''
      SELECT t.*, w1.name AS wallet_name, w2.name AS target_wallet_name
      FROM transactions t
      LEFT JOIN wallets w1 ON t.wallet_id = w1.id
      LEFT JOIN wallets w2 ON t.target_wallet_id = w2.id
      ORDER BY t.date DESC, t.id DESC
      LIMIT ?
    ''', [limit]);

    return rows.map((e) => TransactionModel.fromMap(e)).toList();
  }

  @override
  Future<List<TransactionModel>> getTransactionsByMonth({
    required String monthYear,
    String? typeFilter,
    String? searchQuery,
  }) async {
    final db = await localDatabase.database;
    final nextMonth = _nextMonthPrefix(monthYear);
    final whereClauses = <String>['t.date >= ?', 't.date < ?'];
    final whereArgs = <dynamic>['$monthYear-01', '$nextMonth-01'];

    if (typeFilter != null && typeFilter.isNotEmpty && typeFilter != 'all') {
      whereClauses.add('t.type = ?');
      whereArgs.add(typeFilter);
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      whereClauses.add('(LOWER(t.note) LIKE ? OR LOWER(t.category) LIKE ?)');
      final q = '%${searchQuery.trim().toLowerCase()}%';
      whereArgs.add(q);
      whereArgs.add(q);
    }

    final rows = await db.rawQuery('''
      SELECT t.*, w1.name AS wallet_name, w2.name AS target_wallet_name
      FROM transactions t
      LEFT JOIN wallets w1 ON t.wallet_id = w1.id
      LEFT JOIN wallets w2 ON t.target_wallet_id = w2.id
      WHERE ${whereClauses.join(' AND ')}
      ORDER BY t.date DESC, t.id DESC
    ''', whereArgs);

    return rows.map((e) => TransactionModel.fromMap(e)).toList();
  }

  @override
  Future<void> insertTransaction(TransactionModel tx) async {
    final db = await localDatabase.database;
    await db.transaction((txn) async {
      await txn.insert('transactions', tx.toMap());

      if (tx.type == 'expense') {
        await txn.rawUpdate(
          'UPDATE wallets SET balance = balance - ? WHERE id = ?',
          [tx.amount, tx.walletId],
        );
      } else if (tx.type == 'income') {
        await txn.rawUpdate(
          'UPDATE wallets SET balance = balance + ? WHERE id = ?',
          [tx.amount, tx.walletId],
        );
      } else if (tx.type == 'transfer' && tx.targetWalletId != null) {
        await txn.rawUpdate(
          'UPDATE wallets SET balance = balance - ? WHERE id = ?',
          [tx.amount, tx.walletId],
        );
        await txn.rawUpdate(
          'UPDATE wallets SET balance = balance + ? WHERE id = ?',
          [tx.amount, tx.targetWalletId],
        );
      }
    });
  }

  @override
  Future<void> deleteTransaction(TransactionModel tx) async {
    if (tx.id == null) return;
    final db = await localDatabase.database;
    await db.transaction((txn) async {
      final deletedCount = await txn.delete(
        'transactions',
        where: 'id = ?',
        whereArgs: [tx.id],
      );
      if (deletedCount == 0) return;

      if (tx.type == 'expense') {
        await txn.rawUpdate(
          'UPDATE wallets SET balance = balance + ? WHERE id = ?',
          [tx.amount, tx.walletId],
        );
      } else if (tx.type == 'income') {
        await txn.rawUpdate(
          'UPDATE wallets SET balance = balance - ? WHERE id = ?',
          [tx.amount, tx.walletId],
        );
      } else if (tx.type == 'transfer' && tx.targetWalletId != null) {
        await txn.rawUpdate(
          'UPDATE wallets SET balance = balance + ? WHERE id = ?',
          [tx.amount, tx.walletId],
        );
        await txn.rawUpdate(
          'UPDATE wallets SET balance = balance - ? WHERE id = ?',
          [tx.amount, tx.targetWalletId],
        );
      }
    });
  }

  @override
  Future<void> transferBetweenWallets({
    required int fromWalletId,
    required int toWalletId,
    required double amount,
    String? note,
  }) async {
    final db = await localDatabase.database;
    await db.transaction((txn) async {
      await txn.insert('transactions', {
        'type': 'transfer',
        'amount': amount,
        'category': 'Transfer',
        'wallet_id': fromWalletId,
        'target_wallet_id': toWalletId,
        'date': DateTime.now().toIso8601String(),
        'note': note?.trim().isEmpty == true
            ? 'Transfer antar dompet'
            : note?.trim(),
      });

      await txn.rawUpdate(
        'UPDATE wallets SET balance = balance - ? WHERE id = ?',
        [amount, fromWalletId],
      );
      await txn.rawUpdate(
        'UPDATE wallets SET balance = balance + ? WHERE id = ?',
        [amount, toWalletId],
      );
    });
  }

  @override
  Future<AmountMap> getMonthlyCashflowSummary(String monthYear) async {
    final db = await localDatabase.database;
    final nextMonth = _nextMonthPrefix(monthYear);

    final incomeRows = await db.rawQuery('''
      SELECT SUM(amount) as total
      FROM transactions
      WHERE type = 'income' AND date >= ? AND date < ?
    ''', ['$monthYear-01', '$nextMonth-01']);
    final expenseRows = await db.rawQuery('''
      SELECT SUM(amount) as total
      FROM transactions
      WHERE type = 'expense' AND date >= ? AND date < ?
    ''', ['$monthYear-01', '$nextMonth-01']);

    final income = incomeRows.first['total'] == null
        ? 0.0
        : (incomeRows.first['total'] as num).toDouble();
    final expense = expenseRows.first['total'] == null
        ? 0.0
        : (expenseRows.first['total'] as num).toDouble();

    return {
      'income': income,
      'expense': expense,
      'net': income - expense,
    };
  }

  @override
  Future<AmountMap> getExpenseBreakdownByCategory(String monthYear) async {
    final db = await localDatabase.database;
    final nextMonth = _nextMonthPrefix(monthYear);
    final rows = await db.rawQuery('''
      SELECT category, SUM(amount) as total
      FROM transactions
      WHERE type = 'expense' AND date >= ? AND date < ?
      GROUP BY category
      ORDER BY total DESC
    ''', ['$monthYear-01', '$nextMonth-01']);

    final result = AmountMap();
    for (final row in rows) {
      final cat = row['category'] as String;
      final total = (row['total'] as num).toDouble();
      result[cat] = total;
    }
    return result;
  }

  @override
  Future<AmountMap> getMonthlyBudgetSummary(String monthYear) async {
    final db = await localDatabase.database;
    final nextMonth = _nextMonthPrefix(monthYear);

    final budgetRows = await db.query(
      'budgets',
      where: 'category = ? AND month_year = ?',
      whereArgs: ['TOTAL', monthYear],
    );
    final limitAmount = budgetRows.isEmpty
        ? 0.0
        : (budgetRows.first['limit_amount'] as num).toDouble();

    final spentRows = await db.rawQuery('''
      SELECT SUM(amount) as spent
      FROM transactions
      WHERE type = 'expense' AND date >= ? AND date < ?
    ''', ['$monthYear-01', '$nextMonth-01']);
    final spentAmount = spentRows.first['spent'] == null
        ? 0.0
        : (spentRows.first['spent'] as num).toDouble();

    return {
      'limit': limitAmount,
      'spent': spentAmount,
      'remaining': (limitAmount - spentAmount).clamp(0.0, double.infinity),
    };
  }

  @override
  Future<List<BudgetModel>> getCategoryBudgets(String monthYear) async {
    final db = await localDatabase.database;

    final budgetRows = await db.query(
      'budgets',
      where: 'category != ? AND month_year = ?',
      whereArgs: ['TOTAL', monthYear],
    );

    final spentMap = await getExpenseBreakdownByCategory(monthYear);

    final existingByCat = <String, Map<String, dynamic>>{
      for (final row in budgetRows) row['category'] as String: row,
    };

    return CategoryHelper.expenseCategories.map((category) {
      final spent = spentMap[category] ?? 0.0;
      final row = existingByCat[category];
      if (row != null) {
        return BudgetModel.fromMap(row, spent: spent);
      }
      return BudgetModel(
        category: category,
        limitAmount: 0,
        monthYear: monthYear,
        spentAmount: spent,
      );
    }).toList();
  }

  @override
  Future<void> saveBudgets({
    required String monthYear,
    required double totalLimit,
    required AmountMap categoryLimits,
  }) async {
    if (monthYear == '__custom_category__') return;
    final db = await localDatabase.database;
    await db.transaction((txn) async {
      await txn.delete(
        'budgets',
        where: 'month_year = ?',
        whereArgs: [monthYear],
      );

      await txn.insert('budgets', {
        'category': 'TOTAL',
        'limit_amount': totalLimit,
        'month_year': monthYear,
      });

      for (final entry in categoryLimits.entries) {
        await txn.insert('budgets', {
          'category': entry.key,
          'limit_amount': entry.value,
          'month_year': monthYear,
        });
      }
    });
  }
}
