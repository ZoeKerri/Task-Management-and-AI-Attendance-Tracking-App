import 'package:doanltdd/models/coop.dart';
import 'package:doanltdd/models/realtime_checkin.dart';
import 'package:doanltdd/provider/app_state.dart';
import 'package:doanltdd/screens/coop_screen.dart';
import 'package:doanltdd/service/coop_service.dart';
import 'package:doanltdd/service/todo_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/todo.dart';
import '../database/firebase_db_service.dart';
import '../models/users.dart';
import '../widgets/custom_message_dialog.dart';

class TodoItems extends StatefulWidget {
  final ToDo todo;
  final Function(String) onDelete;
  final Function(ToDo) onClick;
  final Function(BuildContext, ToDo) onSync;

  const TodoItems({
    super.key,
    required this.todo,
    required this.onDelete,
    required this.onClick,
    required this.onSync,
  });

  @override
  _TodoItemsState createState() => _TodoItemsState();
}

class _TodoItemsState extends State<TodoItems> {
  Coop? coop;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        widget.onClick(widget.todo);
      },
      child: Card(
        margin: EdgeInsets.symmetric(vertical: 5, horizontal: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 3,
        color: const Color.fromARGB(255, 245, 245, 245),
        child: Container(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ==== PHẦN TIÊU ĐỀ ====
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color:
                      widget.todo.isGroup
                          ? Colors.blue
                          : widget.todo.userID == 'Guest'
                          ? Colors.yellow
                          : Colors.green,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Text(
                  widget.todo.todoName ?? "",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    decoration:
                        widget.todo.statusID == 3
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                  ),
                ),
              ),
              // ==== PHẦN NỘI DUNG ====
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Container(
                  height: 80,
                  child: RichText(
                    maxLines: 5,
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "Nội dung: ",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[700],
                          ),
                        ),
                        TextSpan(
                          text: widget.todo.description ?? "",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.normal,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Spacer(),
              // Container gộp ngày + nút chức năng
              Container(
                padding: EdgeInsets.symmetric(vertical: 5, horizontal: 0),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  ), // Bo góc cho hiệu ứng gợn sóng
                ),
                child: Column(
                  children: [
                    // Row hiển thị ngày
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "${widget.todo.startDate?.toLocal().toString().split(' ')[0] ?? 'Chưa xác định'}",
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[700],
                            ),
                          ),
                          Text('-'),
                          Text(
                            "${widget.todo.doneDate?.toLocal().toString().split(' ')[0] ?? 'Chưa xác định'}",
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 8, color: Colors.grey),
                    // ==== Row nút chức năng đã được chuyển sang InkWell ====
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        // Nút refresh
                        InkWell(
                          onTap: () => widget.onSync(context, widget.todo),
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Icon(Icons.sync, size: 20),
                          ),
                        ),
                        // Nút thêm nhóm
                        InkWell(
                          onTap: () async {
                            TodoState todoState = context.read<TodoState>();

                            if (todoState.currentUser == null ||
                                todoState.currentUserID == "Guest") {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return CustomMessageDialog(
                                    message: "đăng nhập",
                                  );
                                },
                              );
                            } else if (!todoState.currentUser!.isVerified) {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return CustomMessageDialog(
                                    message: "xác thực danh tính",
                                  );
                                },
                              );
                            } else if (!todoState.hasConnection) {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return CustomMessageDialog(
                                    message:
                                        "sử dụng kết nối mạng và reset app",
                                  );
                                },
                              );
                            } else if (!widget.todo.isGroup) {
                              _showGroupConfirmation();
                            } else {
                              try {
                                Coop? coop = await CoopService.instance
                                    .loadCoopByTodoId(widget.todo.todoID);
                                List <RealtimeCheckin> checkin = await CoopService.instance.getCheckinsByTodoId(widget.todo.todoID);
                                if (coop == null) {
                                  throw Exception('Lỗi không có coop');
                                }
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => CoopScreen(
                                          todo: widget.todo,
                                          coop: coop!,
                                          checkin: checkin,
                                        ),
                                  ),
                                );
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Lỗi: $e')),
                                );
                              }
                            }
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Icon(Icons.group_add, size: 20),
                          ),
                        ),
                        // Nút tùy chọn (PopupMenuButton)
                        PopupMenuButton<int>(
                          tooltip: "Tùy chọn",
                          icon: Icon(
                            Icons.more_vert,
                            color: Colors.green,
                            size: 20,
                          ),
                          onSelected: (value) {
                            // Gọi hàm showDialog để hiển thị trạng thái
                            _showDialog(value);
                          },
                          itemBuilder:
                              (BuildContext context) => <PopupMenuEntry<int>>[
                                PopupMenuItem<int>(
                                  value: 1,
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                      ),
                                      SizedBox(width: 8),
                                      Text('Hoàn thành'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem<int>(
                                  value: 2,
                                  child: Row(
                                    children: [
                                      Icon(Icons.pending, color: Colors.blue),
                                      SizedBox(width: 8),
                                      Text('Đang thực hiện'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem<int>(
                                  value: 3,
                                  child: Row(
                                    children: [
                                      Icon(Icons.cancel, color: Colors.red),
                                      SizedBox(width: 8),
                                      Text('Chưa hoàn thành'),
                                    ],
                                  ),
                                ),
                              ],
                        ),
                        // Nút xóa
                        InkWell(
                          onTap: _showDeleteConfirmation,
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Icon(
                              Icons.delete,
                              color: Colors.red,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDialog(int status) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Thông báo",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text(switch (status) {
                  1 => "Công việc đã chưa hoàn thành.",
                  2 => "Công việc đang được thực hiện.",
                  3 => "Công việc đã hoàn thành.",
                  _ => "Trạng thái không hợp lệ.",
                }, textAlign: TextAlign.center),
                SizedBox(height: 20),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text("OK"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  int getRemainingDays(DateTime targetDate) {
    DateTime now = DateTime.now();
    return (targetDate.difference(now).inDays) < 0
        ? 0
        : targetDate.difference(now).inDays;
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Xác nhận xóa?"),
          content: Text("Bạn có chắc chắn muốn xóa công việc này không?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("Hủy"),
            ),
            TextButton(
              onPressed: () {
                widget.onDelete(widget.todo.todoID ?? "");
                Navigator.of(context).pop();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: Text("Xóa"),
            ),
          ],
        );
      },
    );
  }

  void _showGroupConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text("Tạo Coop?"),
          content: Text("Bạn muốn tạo sự kiện coop với người khác?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text("Hủy"),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                if (!mounted) return;

                // Thực hiện logic tạo coop
                await _handleCoopCreation();

                if (mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) =>
                              CoopScreen(todo: widget.todo, coop: coop!, checkin: []),
                    ),
                  );
                }
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: Text("Đồng ý"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleCoopCreation() async {
    if (!widget.todo.isGroup) {
      widget.todo.isGroup = true;
      Users? u = context.read<TodoState>().currentUser;
      widget.todo.userID = u?.id ?? 'Guest';
      await FirebaseDBService.instance.create(
        path: 'todos/${widget.todo.todoID}',
        data: widget.todo.toMap(),
      );
      Coop c = CoopService.instance.createCoop(widget.todo, u);
      coop = c;
      await FirebaseDBService.instance.create(
        path: 'coop/${c.coopID}',
        data: c.toMap(),
      );
    }

    // Cập nhật state sau khi tạo xong
    if (mounted) {
      await Provider.of<TodoState>(
        context,
        listen: false,
      ).updateTodo_one_pram(newToDo: widget.todo);
    }
  }
}
