import '../models/reminder.dart';
import '../database/database_helper.dart';
import 'package:sqflite/sqflite.dart';

class ReminderService {
  final dbHelper = DatabaseHelper.instance;

  Future<int> insertReminder(Reminder rem) async {
    final db = await dbHelper.database;
    return await db.insert('reminder', rem.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Reminder>> getAllReminders() async {
    final db = await dbHelper.database;
    final maps = await db.query('reminder');
    return List.generate(maps.length, (i) => Reminder.fromMap(maps[i]));
  }

  Future<int> updateReminder(Reminder rem) async {
    final db = await dbHelper.database;
    return await db.update('reminder', rem.toMap(), where: 'reminderID = ?', whereArgs: [rem.reminderID]);
  }

  Future<int> deleteReminder(String reminderID) async {
    final db = await dbHelper.database;
    return await db.delete('reminder', where: 'reminderID = ?', whereArgs: [reminderID]);
  }

  Future<Reminder> getReminderById(String reminderID) async {
    final db = await dbHelper.database;
    final maps = await db.query('reminder', where: 'reminderID = ?', whereArgs: [reminderID]);
    if (maps.isNotEmpty) {
      return Reminder.fromMap(maps.first);
    } else {
      throw Exception('Reminder not found');
    }
  }
}
