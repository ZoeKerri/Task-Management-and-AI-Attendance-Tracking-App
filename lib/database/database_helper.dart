import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('todo_database.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    String dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE status (
        statusID INTEGER PRIMARY KEY AUTOINCREMENT,
        statusName TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE category (
        categoryID INTEGER PRIMARY KEY AUTOINCREMENT,
        categoryName TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE users (
        userID TEXT PRIMARY KEY,
        username TEXT NOT NULL,
        email TEXT NOT NULL,
        password TEXT,
        imageUrl TEXT,
        isVerified BOOLEAN NOT NULL DEFAULT 0,
        verifiedName TEXT
      )
    ''');

    //thay vì gọi là userID thì nên gọi nó là defaultID tại vì nó dùng cho load các bảng offline - sửa sau nếu nhớ
    // riêng các bảng online thì load bằng bảng coop
    await db.execute('''
      CREATE TABLE todo (
        todoID TEXT PRIMARY KEY,
        todoName TEXT NOT NULL,
        startDate TEXT,
        doneDate TEXT,
        description TEXT,
        isGroup BOOLEAN NOT NULL DEFAULT 0,
        categoryID INTEGER NOT NULL,
        statusID INTEGER NOT NULL,
        userID TEXT NOT NULL DEFAULT "Guest",
        FOREIGN KEY (categoryID) REFERENCES category(categoryID) ON DELETE CASCADE,
        FOREIGN KEY (statusID) REFERENCES status(statusID) ON DELETE CASCADE)
    ''');

    await db.execute('''
      CREATE TABLE coopSQLite (
        coopID INTEGER PRIMARY KEY AUTOINCREMENT,
        todoID TEXT NOT NULL,
        userID TEXT NOT NULL,
        role TEXT NOT NULL,
        FOREIGN KEY (todoID) REFERENCES todo(todoID),
        FOREIGN KEY (userID) REFERENCES users(userID)
      );
    ''');

    await db.execute('''
      CREATE TABLE reminder (
        reminderID TEXT PRIMARY KEY,
        todoID TEXT NOT NULL,
        reminderDate TEXT NOT NULL,
        FOREIGN KEY (todoID) REFERENCES todo(todoID) ON DELETE CASCADE
      )
    ''');

    await insertDefaultData(db);
  }

  Future<void> closeAndDeleteDatabase() async {
    // Kiểm tra xem database đã được khởi tạo chưa
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }

    try {
      String dbPath = await getDatabasesPath();
      final path = join(dbPath, 'todo_database.db');
      
      if (await databaseExists(path)) {
        await deleteDatabase(path);
        print('Đã xóa cơ sở dữ liệu thành công!');
      } else {
        print('Không tìm thấy cơ sở dữ liệu để xóa.');
      }
    } catch (e) {
      print('Lỗi khi xóa cơ sở dữ liệu: $e');
    }
  }

  Future<void> insertDefaultData(Database db) async {
    await db.insert('category', {'categoryName': 'Công việc'});
    await db.insert('category', {'categoryName': 'Cá nhân'});
    await db.insert('category', {'categoryName': 'Học tập'});
    await db.insert('category', {'categoryName': 'Rèn luyện'});
    await db.insert('category', {'categoryName': 'Sự kiện đặc biệt'});
    await db.insert('category', {'categoryName': 'Khác'});

    await db.insert('status', {'statusName': 'Pending'});
    await db.insert('status', {'statusName': 'Completed'});
    await db.insert('status', {'statusName': 'Uncompleted'});

    await db.insert('todo', {
      'todoID': '1',
      'todoName': 'Học Flutter',
      'startDate': DateTime.now().toIso8601String(),
      'doneDate': null,
      'description': 'Học về các widget cơ bản trong Flutter.',
      'categoryID': 1,
      'statusID': 1
    });

    await db.insert('todo', {
      'todoID': '2',
      'todoName': 'AA Flutter',
      'startDate': DateTime.now().toIso8601String(),
      'doneDate': null,
      'description': 'Học về các widget cơ bản trong Flutter.',
      'categoryID': 1,
      'statusID': 1
    });
  }
}
