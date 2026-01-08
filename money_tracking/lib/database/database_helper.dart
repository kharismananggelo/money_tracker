import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/expense.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'money_tracker.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE expenses(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        date TEXT NOT NULL,
        time TEXT NOT NULL
      )
    ''');
  }

  // CREATE - Tambah pengeluaran baru
  Future<int> insertExpense(Expense expense) async {
    Database db = await database;
    
    // Jangan sertakan id jika 0
    Map<String, dynamic> expenseMap = {
      'amount': expense.amount,
      'category': expense.category,
      'description': expense.description,
      'date': expense.date,
      'time': expense.time,
    };
    
    // Hanya tambah id jika bukan 0 (untuk update/restore)
    if (expense.id != 0) {
      expenseMap['id'] = expense.id;
    }
    
    return await db.insert('expenses', expenseMap);
  }

  // READ - Ambil semua pengeluaran
  Future<List<Expense>> getAllExpenses() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query(
      'expenses',
      orderBy: 'date DESC, time DESC',
    );
    return List.generate(maps.length, (i) {
      return Expense.fromMap(maps[i]);
    });
  }

  // READ - Ambil pengeluaran by ID
  Future<Expense?> getExpenseById(int id) async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Expense.fromMap(maps.first);
    }
    return null;
  }

  // UPDATE - Update pengeluaran
  Future<int> updateExpense(Expense expense) async {
    Database db = await database;
    return await db.update(
      'expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  // DELETE - Hapus pengeluaran
  Future<int> deleteExpense(int id) async {
    Database db = await database;
    return await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE - Hapus semua pengeluaran
  Future<int> deleteAllExpenses() async {
    Database db = await database;
    return await db.delete('expenses');
  }

  // READ - Total pengeluaran bulan ini
  Future<double> getMonthlyTotal() async {
    Database db = await database;
    
    final now = DateTime.now();
    final currentMonth = now.month;
    final currentYear = now.year;
    
    // Ambil semua data
    List<Map<String, dynamic>> allData = await db.query('expenses');
    
    double total = 0;
    for (var expense in allData) {
      final dateStr = expense['date'] as String;
      final dateParts = dateStr.split('/');
      
      if (dateParts.length == 3) {
        final month = int.tryParse(dateParts[1]) ?? 0;
        final year = int.tryParse(dateParts[2]) ?? 0;
        
        if (month == currentMonth && year == currentYear) {
          final amount = expense['amount'] as double? ?? 0.0;
          total += amount;
        }
      }
    }
    
    return total;
  }

  // Debug: Reset database (jika diperlukan)
  Future<void> resetDatabase() async {
    Database db = await database;
    await db.delete('expenses');
    print('Database telah direset');
  }
}