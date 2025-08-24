import 'package:firebase_database/firebase_database.dart';
import '../service/todo_service.dart';
import '../models/role.dart';
import '../models/realtime_checkin.dart';

class FirebaseDBService {
  final FirebaseDatabase _firebaseDatabase = FirebaseDatabase.instance;
  static final FirebaseDBService instance = FirebaseDBService._init();
  
  // Private constructor để chỉ có thể tạo instance từ bên trong
  FirebaseDBService._init();

  //Create (update) - create cũng là update vì nếu mà không có dữ liệu thì nó sẽ tạo mới, còn nếu có rồi thì nó sẽ cập nhật
  Future <void> create ({
    required String path,
    required Map<String,dynamic> data,
    //khi mà ta tạo dữ liệu vào trong db firebase thì ta cần path để dẫn vào nơi mà dữ liệu sẽ được lưu vào 
    //ví dụ như dữ liệu lưu vào mấy cái data1 data2 mà mình đã tạo  
    //data là  dữ liệu mà mình muốn lưu vào path
  })  async {
    //_firebaseDatabase.ref() khá tương tự với dấu & lấy địa chỉ trong c++ .child(path) chính là địa chỉ db firebase cần lưu
    final DatabaseReference ref = _firebaseDatabase.ref().child(path);
    //ref.set(data) lưu dữ liệu vào địa chỉ tham chiếu đã được lấy
    await ref.set(data);
  }

  //Read
  Future<DataSnapshot?> read({required String path}) async {
    final DatabaseReference ref = _firebaseDatabase.ref().child(path);
    //snapshot là gì - snapshot là một đoạn dữ liệu trong path được cung cấp 
    final DataSnapshot snapshot = await ref.get();
    return snapshot.exists ? snapshot : null;
  }

  //update - mấy cái k biết đã được giải thích ở trên
  Future <void> update ({
    required String path,
    required Map<String,dynamic> data
  }) async {
    final DatabaseReference ref = _firebaseDatabase.ref().child(path);
    await ref.update(data);
  }

  Future <void> delete ({required String path}) async {
    final DatabaseReference ref = _firebaseDatabase.ref().child(path);
    await ref.remove();
  }
    Future<void> deleteTodo(String todoId) async {
    try {
      await delete(path: "todos/$todoId");
      print("ToDo with ID $todoId deleted from Firebase.");

      await TodoService.instance.deleteToDo(todoId);
      print("ToDo with ID $todoId deleted from local database.");
    } catch (e) {
      print("Error deleting ToDo with ID $todoId: $e");
    }
  }
}
