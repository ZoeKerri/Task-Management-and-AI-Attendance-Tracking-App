import '../models/status.dart';
import '../database/database_helper.dart';
import 'package:sqflite/sqflite.dart';

class StatusService {
  final dbHelper = DatabaseHelper.instance;
  static final StatusService instance = StatusService._init();
  StatusService._init();

  Future<int> insertStatus(Status st) async {
    final db = await dbHelper.database;
    return await db.insert('status', st.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Status>> getAllStatuses() async {
    final db = await dbHelper.database;
    final maps = await db.query('status');
    return List.generate(maps.length, (i) => Status.fromMap(maps[i]));
  }

  Future<int> updateStatus(Status st) async {
    final db = await dbHelper.database;
    return await db.update('status', st.toMap(), where: 'statusID = ?', whereArgs: [st.statusID]);
  }

  Future<int> deleteStatus(int statusID) async {
    final db = await dbHelper.database;
    return await db.delete('status', where: 'statusID = ?', whereArgs: [statusID]);
  }

  Future<Status> getStatusById(int statusID) async {
    final db = await dbHelper.database;
    final maps = await db.query('status', where: 'statusID = ?', whereArgs: [statusID]);
    if (maps.isNotEmpty) {
      return Status.fromMap(maps.first);
    } else {
      throw Exception('Status not found');
    }
  }
}
