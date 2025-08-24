import 'package:doanltdd/models/users.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo.dart';
import '../database/firebase_db_service.dart';
import '../service/todo_service.dart';
import '../models/category.dart';
import '../models/status.dart';
import '../service/category_service.dart';
import '../service/status_service.dart';
import 'package:provider/provider.dart';

class TodoState with ChangeNotifier {
  List<ToDo> _todoList = [];
  List<ToDo> _foundToDoList = [];
  List<ToDo> _selectedTodos = [];
  late final List<Category> categories = [];
  late final List<Status> statuses = [];
  bool _isDeleting = false;
  //mục đích của dấu - là dùng để phân biệt todo todo được tạo offline sync với firebase
  Users? currentUser = null;
  SharedPreferences? prefs;
  bool hasConnection = false;
  String currentUserID = "Guest";
  

  // Getters
  List<ToDo> get todoList => _todoList;
  List<ToDo> get foundToDoList => _foundToDoList;
  List<ToDo> get selectedTodos => _selectedTodos;
  bool get isDeleting => _isDeleting;

  Future<void> initialize({bool? hasConnect}) async{
    if(hasConnect != null) hasConnection = hasConnect;
    prefs = await SharedPreferences.getInstance();
    currentUserID = prefs?.getString('uid') ?? 'Guest';
    DataSnapshot? snapShot = await FirebaseDBService.instance.read(path: 'users/${currentUserID}');
    if(snapShot != null){
      currentUser = Users.fromMap(Map<String,dynamic>.from(snapShot.value as Map));
    }
    categories.addAll(await CategoryService.instance.getAllCategories());
    statuses.addAll(await StatusService.instance.getAllStatuses());
    _loadTodos(currentUser?.id ?? '');
  }

  void _loadTodos(String? userID) async {
    if (userID != null && userID.isNotEmpty) {
      _todoList = await TodoService.instance.getToDoSynced(currentUser!.id);
    }
    _todoList.addAll(await TodoService.instance.getToDoUnSync());
    _foundToDoList = List.from(_todoList);
    notifyListeners();
  }

  void searchTodos(String query) {
    if (query.isEmpty) {
      _foundToDoList = List.from(_todoList);
    } else {
      _foundToDoList = _todoList
          .where((item) => item.todoName?.toLowerCase().contains(query.toLowerCase()) ?? false)
          .toList();
    }
    notifyListeners();
  }

  void toggleDeleteMode() {
    _isDeleting = !_isDeleting;
    if (!_isDeleting) {
      _selectedTodos.clear();
    }
    notifyListeners();
  }

  // Add a new todo
  Future<void> addTodo({
    required String todoName,
    DateTime? startDate,
    DateTime? doneDate,
    String? description,
    required int categoryID,
    required int statusID,
  }) async {
    //todo ở cuối có dấu - để phân biệt todo chưa sync với firebase (offline) và todo đã sync với firebase
    final todoID = DateTime.now().millisecondsSinceEpoch.toString() + "-";
    final todo = ToDo(
      todoID: todoID,
      todoName: todoName,
      startDate: startDate,
      doneDate: doneDate,
      description: description,
      categoryID: categoryID,
      statusID: statusID,
    );
    await TodoService.instance.insertToDo(todo);
    _todoList.add(todo);
    _foundToDoList = List.from(_todoList);
    notifyListeners();
  }

  Future<void> updateTodo_one_pram({
    required ToDo newToDo,
  }) async {
    await TodoService.instance.updateToDo(newToDo);
    final index = _todoList.indexWhere((t) => t.todoID == newToDo.todoID);
    if (index != -1) {
      _todoList[index] = newToDo;
    }
    final foundIndex = _foundToDoList.indexWhere((t) => t.todoID == newToDo.todoID);
    if (foundIndex != -1) {
      _foundToDoList[foundIndex] = newToDo;
    }
    notifyListeners();
  }

  Future<void> updateTodo({
    required ToDo todo,
    required String todoName,
    DateTime? startDate,
    DateTime? doneDate,
    String? description,
    required int categoryID,
    required int statusID,
  }) async {
    final updatedTodo = ToDo(
      todoID: todo.todoID,
      todoName: todoName,
      startDate: startDate ?? todo.startDate,
      doneDate: doneDate ?? todo.doneDate,
      description: description ?? todo.description,
      categoryID: categoryID,
      statusID: statusID,
    );
    await TodoService.instance.updateToDo(updatedTodo);
    final index = _todoList.indexWhere((t) => t.todoID == todo.todoID);
    if (index != -1) {
      _todoList[index] = updatedTodo;
    }
    final foundIndex = _foundToDoList.indexWhere((t) => t.todoID == todo.todoID);
    if (foundIndex != -1) {
      _foundToDoList[foundIndex] = updatedTodo;
    }
    notifyListeners();
  }

  Future<void> deleteTodo(String todoID) async {
    if (todoID.isNotEmpty) {
      await TodoService.instance.deleteToDo(todoID);
      _todoList.removeWhere((item) => item.todoID == todoID);
      _foundToDoList = List.from(_todoList);
      notifyListeners();
    }
  }

  Future<void> deleteSelectedTodos() async {
    for (var todo in List.from(_selectedTodos)) {
      await deleteTodo(todo.todoID ?? "");
    }
    _selectedTodos.clear();
    _isDeleting = false;
    notifyListeners();
  }

  Future<void> markAsSynced(ToDo todo) async {
  todo.userID = prefs?.getString('uid') ?? 'Guest';
  await TodoService.instance.updateToDo(todo); 
  final index = _todoList.indexWhere((t) => t.todoID == todo.todoID);
  if (index != -1) {
    _todoList[index] = todo;
  }
  final foundIndex = _foundToDoList.indexWhere((t) => t.todoID == todo.todoID);
  if (foundIndex != -1) {
    _foundToDoList[foundIndex] = todo;
  }
  notifyListeners();
}

  void showSyncConfirmation(BuildContext context, ToDo todo) {
    showDialog(
      context: context,
      barrierDismissible: false, 
      builder: (context) {
        bool isLoading = false;
        bool isDone = false;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text("Xác nhận đồng bộ"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!isLoading && !isDone)
                    Text("Bạn có chắc muốn đồng bộ todo này lên Firebase?"),
                  if (isLoading)
                    Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 10),
                        Text("Đang đồng bộ..."),
                      ],
                    ),
                  if (isDone)
                    Column(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 40),
                        SizedBox(height: 10),
                        Text("Đã đồng bộ", style: TextStyle(color: Colors.green)),
                      ],
                    ),
                ],
              ),
              actions: [
                if (!isLoading && !isDone)
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text("Hủy"),
                  ),
                if (!isLoading && !isDone)
                  ElevatedButton(
                    onPressed: () async {
                      setState(() => isLoading = true);
                      try {
                      context.read<TodoState>().markAsSynced(todo);
                      await FirebaseDBService.instance.create(
                        path: 'todos/${todo.todoID}',
                        data: todo.toMap(),
                      );
                        await Future.delayed(Duration(seconds: 1)); // giả lập chờ tí
                        setState(() {
                          isLoading = false;
                          isDone = true;
                        });
                        await Future.delayed(Duration(seconds: 1));
                        Navigator.of(context).pop();
                      } catch (e) {
                        setState(() => isLoading = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Đồng bộ thất bại: $e")),
                        );
                      }
                    },
                    child: Text("Đồng bộ"),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  
}