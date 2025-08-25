import '../models/coopSQLite.dart'; 
import '../database/database_helper.dart';
import 'package:sqflite/sqflite.dart';

class CoopSQLiteService {
  final dbHelper = DatabaseHelper.instance;
  static final CoopSQLiteService instance = CoopSQLiteService._init();
  CoopSQLiteService._init();

  Future<int> insertCoop(CoopSQLite coop) async {
    final db = await dbHelper.database;
    return await db.insert('coopSQLite', coop.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<CoopSQLite>> getAllCoops() async {
    final db = await dbHelper.database;
    final maps = await db.query('coopSQLite');
    return List.generate(maps.length, (i) => CoopSQLite.fromMap(maps[i]));
  }

  Future<int> updateCoop(CoopSQLite coop) async {
    final db = await dbHelper.database;
    return await db.update(
      'coopSQLite',
      coop.toMap(),
      where: 'coopID = ?',
      whereArgs: [coop.coopID],
    );
  }

  Future<int> deleteCoop(int coopID) async {
    final db = await dbHelper.database;
    return await db.delete(
      'coopSQLite',
      where: 'coopID = ?',
      whereArgs: [coopID],
    );
  }

  Future<CoopSQLite> getCoopById(int coopID) async {
    final db = await dbHelper.database;
    final maps = await db.query(
      'coopSQLite',
      where: 'coopID = ?',
      whereArgs: [coopID],
    );
    if (maps.isNotEmpty) {
      return CoopSQLite.fromMap(maps.first);
    } else {
      throw Exception('Coop not found');
    }
  }
}