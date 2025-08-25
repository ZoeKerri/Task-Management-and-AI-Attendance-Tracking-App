import '../models/todo.dart';
import '../database/database_helper.dart';
import 'package:sqflite/sqflite.dart';

class TodoService {
  final dbHelper = DatabaseHelper.instance;
  static final TodoService instance = TodoService._init();
  TodoService._init();

  Future<int> insertToDo(ToDo td) async {
    final db = await dbHelper.database;
    return await db.insert('todo', td.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<ToDo>> getAllTodos() async {
    final db = await dbHelper.database;
    final maps = await db.query('todo');
    return List.generate(maps.length, (i) => ToDo.fromMap(maps[i]));
  }

  Future<int> updateToDo(ToDo td) async {
    final db = await dbHelper.database;
    return await db.update('todo', td.toMap(), where: 'todoID = ?', whereArgs: [td.todoID]);
  }

  Future<int> deleteToDo(String todoID) async {
    final db = await dbHelper.database;
    return await db.delete('todo', where: 'todoID = ?', whereArgs: [todoID]);
  }

  Future<List<ToDo>> getToDoSynced(String currentUserId) async {
    final db = await dbHelper.database;
    final maps = await db.rawQuery('''
      SELECT t.* FROM todo t
      INNER JOIN coopSQLite c 
      ON c.todoID = t.todoID
      WHERE c.userID = ?
    ''', [currentUserId]);
    return List.generate(maps.length, (i) => ToDo.fromMap(maps[i]));
  }

  Future<List<ToDo>> getToDoUnSync() async {
    final db = await dbHelper.database;
    final maps = await db.rawQuery('''
      SELECT t.* FROM todo t
      WHERE t.userID = 'Guest'
    ''');
    return List.generate(maps.length, (i) => ToDo.fromMap(maps[i]));
  }
}
