import '../models/users.dart';
import '../database/database_helper.dart';
import 'package:sqflite/sqflite.dart';

class UserService {
  final dbHelper = DatabaseHelper.instance;
  static final UserService instance = UserService._init();
  UserService._init();

  Future<int> insertUser(Users u) async {
    final db = await dbHelper.database;
    return await db.insert('users', u.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Users>> getAllUser() async {
    final db = await dbHelper.database;
    final maps = await db.query('users');
    return List.generate(maps.length, (i) => Users.fromMap(maps[i]));
  }

  Future<int> updateUser(Users u) async {
    final db = await dbHelper.database;
    return await db.update('users', u.toMap(), where: 'userID = ?', whereArgs: [u.id]);
  }

  Future<int> deleteUser(String UID) async {
    final db = await dbHelper.database;
    return await db.delete('users', where: 'userID = ?', whereArgs: [UID]);
  }

  Future<bool> isUserExist(String UID) async {
    final db = await dbHelper.database;
    final result = await db.query(
      'users',
      where: 'userID = ?',
      whereArgs: [UID],
      limit: 1, 
    );
    return result.isNotEmpty;
  }
  Future<Users?> getUser(String UID) async {
  final db = await dbHelper.database;
  final maps = await db.query(
    'users',
    where: 'userID = ?',
    whereArgs: [UID],
    limit: 1, 
  );

  if (maps.isNotEmpty) {
    return Users.fromMap(maps.first);
  }
  return null;
}

  Future<bool> checkIsVerified(String UID) async {
    final db = await dbHelper.database;
    final result = await db.rawQuery(
      'SELECT EXISTS(SELECT 1 FROM users WHERE userID = ? AND isVerified = 1) as exists',
      [UID],
    );
    final exists = result.first['exists'] as int;
    return exists == 1;
  }

}
