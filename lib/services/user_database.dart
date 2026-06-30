import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class UserDatabase {
  static final UserDatabase instance = UserDatabase._init();
  static Database? _database;

  UserDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'user.db');

    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE user(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            email TEXT,
            phone TEXT,
            address TEXT,
            avatar TEXT
          )
        ''');
  
        await db.insert('user', {
          'name': 'Nguyễn Nhựt Anh',
          'email': 'nhutanh@gmail.com',
          'phone': '0123 456 789',
          'address': 'Vĩnh Long',
          'avatar': 'assets/avatar.jpg',
        });
      },
    );
    return _database!;
  }

  Future<Map<String, dynamic>?> getUser() async {
    final db = await database;
    final result = await db.query('user', limit: 1);
    if (result.isNotEmpty) return result.first;
    return null;
  }

  Future<void> updateUser(Map<String, dynamic> data) async {
    final db = await database;
    await db.update('user', data, where: 'id = ?', whereArgs: [1]);
  }
}
