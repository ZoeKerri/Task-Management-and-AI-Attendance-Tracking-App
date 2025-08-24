import '../models/category.dart';
import '../database/database_helper.dart';
import 'package:sqflite/sqflite.dart';

class CategoryService {
  final dbHelper = DatabaseHelper.instance;
  static final CategoryService instance = CategoryService._init();  
  CategoryService._init();

  Future<int> insertCategory(Category cat) async {
    final db = await dbHelper.database;
    return await db.insert('category', cat.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Category>> getAllCategories() async {
    final db = await dbHelper.database;
    final maps = await db.query('category');
    return List.generate(maps.length, (i) => Category.fromMap(maps[i]));
  }

  Future<int> updateCategory(Category cat) async {
    final db = await dbHelper.database;
    return await db.update('category', cat.toMap(), where: 'categoryID = ?', whereArgs: [cat.categoryID]);
  }

  Future<int> deleteCategory(int categoryID) async {
    final db = await dbHelper.database;
    return await db.delete('category', where: 'categoryID = ?', whereArgs: [categoryID]);
  }

  Future<Category> getCategoryById(int categoryID) async {
    final db = await dbHelper.database;
    final maps = await db.query('category', where: 'categoryID = ?', whereArgs: [categoryID]);
    if (maps.isNotEmpty) {
      return Category.fromMap(maps.first);
    } else {
      throw Exception('Category not found');
    }
  }
}
