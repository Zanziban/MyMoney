import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class LocalDatabase {
  static final LocalDatabase instance = LocalDatabase._init();
  static Database? _database;

  static const String _customCategoryScope = '__custom_category__';

  LocalDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('my_money.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      await db.execute('DROP TABLE IF EXISTS transactions');
      await db.execute('DROP TABLE IF EXISTS budgets');
      await db.execute('DROP TABLE IF EXISTS wallets');
      await _createDB(db, newVersion);
    }
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE wallets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        balance REAL NOT NULL DEFAULT 0,
        icon TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        wallet_id INTEGER NOT NULL,
        target_wallet_id INTEGER,
        date TEXT NOT NULL,
        note TEXT,
        FOREIGN KEY (wallet_id) REFERENCES wallets (id),
        FOREIGN KEY (target_wallet_id) REFERENCES wallets (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT NOT NULL,
        limit_amount REAL NOT NULL,
        month_year TEXT NOT NULL
      )
    ''');
  }

  Future<void> saveCustomCategory(String name, IconData icon) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    final db = await database;
    final existing = await db.query(
      'budgets',
      columns: ['id'],
      where: 'month_year = ? AND LOWER(category) = LOWER(?)',
      whereArgs: [_customCategoryScope, trimmed],
      limit: 1,
    );

    final row = <String, Object?>{
      'category': trimmed,
      'limit_amount': icon.codePoint.toDouble(),
      'month_year': _customCategoryScope,
    };

    if (existing.isNotEmpty) {
      await db.update(
        'budgets',
        row,
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    } else {
      await db.insert('budgets', row);
    }
  }

  Future<Map<String, IconData>> getCustomCategories() async {
    final db = await database;
    final rows = await db.query(
      'budgets',
      columns: ['category', 'limit_amount'],
      where: 'month_year = ?',
      whereArgs: [_customCategoryScope],
      orderBy: 'id ASC',
    );

    final result = <String, IconData>{};
    for (final row in rows) {
      final name = (row['category'] as String?)?.trim() ?? '';
      final rawCode = row['limit_amount'];
      if (name.isEmpty || rawCode == null) continue;

      final codePoint = rawCode is int
          ? rawCode
          : (rawCode is num ? rawCode.toInt() : int.tryParse('$rawCode'));
      if (codePoint == null) continue;

      result[name] = IconData(codePoint, fontFamily: 'MaterialIcons');
    }
    return result;
  }

  Future<void> deleteCustomCategory(String name) async {
    final db = await database;
    await db.delete(
      'budgets',
      where: 'month_year = ? AND LOWER(category) = LOWER(?)',
      whereArgs: [_customCategoryScope, name.trim()],
    );
  }
}