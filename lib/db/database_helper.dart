import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('attendance.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        email TEXT UNIQUE,
        phone TEXT UNIQUE,
        address TEXT,
        password TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE staff(
        staffId INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER,
        position TEXT,
        present INTEGER,
        FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');
  }

  // USERS CRUD
  Future<int> registerUser(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('users', row);
  }

  Future<Map<String, dynamic>?> loginUser(
    String emailOrPhone,
    String password,
  ) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: '(email = ? OR phone = ?) AND password = ?',
      whereArgs: [emailOrPhone, emailOrPhone, password],
    );
    if (result.isNotEmpty) return result.first;
    return null;
  }

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await instance.database;
    return await db.query('users', orderBy: 'id DESC');
  }

  // STAFF CRUD
  Future<int> addStaff(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('staff', row);
  }

  Future<List<Map<String, dynamic>>> getAllStaff() async {
    final db = await instance.database;
    return await db.query('staff');
  }

  Future<int> updateStaff(int staffId, Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.update(
      'staff',
      row,
      where: 'staffId = ?',
      whereArgs: [staffId],
    );
  }

  Future<int> deleteStaff(int staffId) async {
    final db = await instance.database;
    return await db.delete('staff', where: 'staffId = ?', whereArgs: [staffId]);
  }
}
