import 'package:doanltdd/service/coop_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/todo.dart';
import '../widgets/todo_items.dart';
import '../provider/app_state.dart';
import 'package:fab_circular_menu_plus/fab_circular_menu_plus.dart';
import '../widgets/custom_message_dialog.dart';

class TodoScreen extends StatelessWidget {
  const TodoScreen({super.key});
  

  @override
  Widget build(BuildContext context) {
    final todoState = context.watch<TodoState>();

    // Initialize todos, categories, and statuses when the screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (todoState.todoList.isEmpty) {
        todoState.initialize();
      }
    });

    return Scaffold(
      appBar: _buildAppBar(context, todoState),
      body: Column(
        children: [
          _searchBox(context, todoState),
          Expanded(child: _todoListView(context, todoState)),
        ],
      ),
      floatingActionButton: FabCircularMenuPlus(
        ringColor: Colors.blue.shade600, // Ring matches app's blue theme
        fabColor: Colors.blue.shade700, // FAB color when closed
        fabOpenColor: Colors.blue.shade900, // FAB color when open
        fabCloseColor: Colors.blue.shade700, // FAB color when closing
        ringDiameter: 200.0, // Adjust ring size for better visibility
        children: <Widget>[
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () {
             _showBottomSheet(context, null, todoState);
            },
          ),
          IconButton(
            icon: const Icon(Icons.group, color: Colors.white),
            onPressed: () {
              todoState.currentUser == null || todoState.currentUserID == "Guest"
                  ? showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return CustomMessageDialog(message: "đăng nhập");
                      },
                    )
                  : !todoState.currentUser!.isVerified
                      ? showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return CustomMessageDialog(message: "xác thực danh tính");
                          },
                        )
                      : !todoState.hasConnection
                          ? showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return CustomMessageDialog(message: "sử dụng kết nối mạng và reset app");
                              },
                            )
                          : _showJoinTodoDialog(context);
            },
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
    );
  }

  AppBar _buildAppBar(BuildContext context, TodoState todoState) {
    return AppBar(
      titleSpacing: 0,
      backgroundColor: Color.fromARGB(255, 0, 195, 255),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        'Danh sách ToDo',
        style: TextStyle(color: Colors.white, fontSize: 24),
      ),
      centerTitle: true,
      actions: [
        todoState.isDeleting
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () async {
                      if (todoState.selectedTodos.isNotEmpty) {
                        await todoState.deleteSelectedTodos();
                      }
                    },
                    child: Text(
                      "Xóa",
                      style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                    ),
                  ),
                  TextButton(
                    onPressed: () => todoState.toggleDeleteMode(),
                    child: Text("Hủy", style: TextStyle(color: Colors.white)),
                  ),
                ],
              )
            : IconButton(
                icon: Icon(Icons.delete, color: Colors.white),
                onPressed: () => todoState.toggleDeleteMode(),
              ),
      ],
    );
  }

  Widget _searchBox(BuildContext context, TodoState todoState) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      color: Colors.white,
      child: TextField(
        onChanged: (value) => todoState.searchTodos(value),
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(vertical: 10),
          prefixIcon: Icon(Icons.search, color: Colors.black, size: 22),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Color.fromARGB(255, 212, 209, 209),
          hintText: 'Tìm kiếm',
        ),
      ),
    );
  }

Widget _todoListView(BuildContext context, TodoState todoState) {
  List<ToDo> todos = todoState.foundToDoList;

  if (todos.isEmpty) {
    return Center(child: Text('No todos found'));
  }

  return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Danh sách ToDo',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w500),
        ),
        SizedBox(height: 20),
        // GridView bên trong Expanded hoặc SizedBox để tránh lỗi vô hạn chiều cao
        Expanded(
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // 2 cột
              childAspectRatio: 0.7, // tỉ lệ width / height, tùy chỉnh
            ),
            itemCount: todos.length,
            itemBuilder: (context, index) {
              final todo = todos[index];
              return TodoItems(
                todo: todo,
                onDelete: (id) => todoState.deleteTodo(id),
                onClick: (todo) => _showBottomSheet(context, todo, todoState),
                onSync: (context, todo) => todoState.showSyncConfirmation(context,todo)
              );
            },
          ),
        ),
      ],
    );
}

 void _showJoinTodoDialog(BuildContext context){
  final TextEditingController _todoIdController = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: Colors.white,
          title: Text(
            'Tham gia Todo',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.blue.shade600,
                  fontWeight: FontWeight.bold,
                ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _todoIdController,
                decoration: InputDecoration(
                  labelText: 'Nhập Todo ID',
                  labelStyle: TextStyle(color: Colors.blue.shade600),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); 
              },
              child: Text(
                'Hủy',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
            ElevatedButton(
              onPressed: () async{
                await CoopService.instance.addPending(_todoIdController.text, context);
                Navigator.of(context).pop(); 
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Xác nhận'),
            ),
          ],
        );
      },
    );
  }

  void _showBottomSheet(BuildContext context, ToDo? t, TodoState todoState) {
    final TextEditingController nameController = TextEditingController(text: t?.todoName ?? "");
    final TextEditingController descriptionController = TextEditingController(text: t?.description ?? "");
    int? selectedCategoryId = t?.categoryID ?? 1;
    int? selectedStatusId = t?.statusID ?? 1;
    DateTime selectedStartDate = t?.startDate ?? DateTime.now();
    TimeOfDay selectedStartTime = TimeOfDay(hour: selectedStartDate.hour, minute: selectedStartDate.minute);
    DateTime? selectedDoneDate = t?.doneDate;
    TimeOfDay? selectedDoneTime = selectedDoneDate != null
        ? TimeOfDay(hour: selectedDoneDate.hour, minute: selectedDoneDate.minute)
        : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.0)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 32),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(hintText: "Tên công việc"),
                    ),
                    SizedBox(height: 16),
                    TextField(
                      controller: descriptionController,
                      decoration: InputDecoration(hintText: "Mô tả"),
                      maxLines: 3,
                    ),
                    SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: selectedCategoryId,
                      decoration: InputDecoration(labelText: "Danh mục"),
                      items: todoState.categories.map((category) {
                        return DropdownMenuItem<int>(
                          value: category.categoryID,
                          child: Text(category.categoryName),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => selectedCategoryId = value),
                    ),
                    SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: selectedStatusId,
                      decoration: InputDecoration(labelText: "Trạng thái"),
                      items: todoState.statuses.map((status) {
                        return DropdownMenuItem<int>(
                          value: status.statusID,
                          child: Text(status.statusName),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => selectedStatusId = value),
                    ),
                    SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Ngày bắt đầu: ${DateFormat('dd/MM/yyyy').format(selectedStartDate)}",
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: selectedStartDate,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (pickedDate != null) {
                              setState(() => selectedStartDate = pickedDate);
                            }
                          },
                          child: Icon(Icons.calendar_today, color: Colors.black, size: 22)
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Giờ bắt đầu: ${selectedStartTime.format(context)}",
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            TimeOfDay? pickedTime = await showTimePicker(
                              context: context,
                              initialTime: selectedStartTime,
                            );
                            if (pickedTime != null) {
                              setState(() => selectedStartTime = pickedTime);
                            }
                          },
                          child: Icon(Icons.access_time, color: Colors.black, size: 22,),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          selectedDoneDate != null
                              ? "Ngày hoàn thành: ${DateFormat('dd/MM/yyyy').format(selectedDoneDate!)}"
                              : "Ngày hoàn thành: Chưa chọn",
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: selectedDoneDate ?? DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (pickedDate != null) {
                              setState(() {
                                selectedDoneDate = pickedDate;
                                selectedDoneTime = TimeOfDay(
                                  hour: pickedDate.hour,
                                  minute: pickedDate.minute,
                                );
                              });
                            }
                          },
                          child: Icon(Icons.calendar_today, color: Colors.black, size: 22),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          selectedDoneTime != null
                              ? "Giờ hoàn thành: ${selectedDoneTime!.format(context)}"
                              : "Giờ hoàn thành: Chưa chọn",
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            TimeOfDay? pickedTime = await showTimePicker(
                              context: context,
                              initialTime: selectedDoneTime ?? TimeOfDay.now(),
                            );
                            if (pickedTime != null) {
                              setState(() => selectedDoneTime = pickedTime);
                            }
                          },
                          child:Icon(Icons.access_time, color: Colors.black, size: 22,),
                        ),
                      ],
                    ),
                    SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text("Hủy"),
                        ),
                        SizedBox(width: 8),
                        !todoState.hasConnection && t != null && t.isGroup? 
                        ElevatedButton(
                            onPressed: null, 
                            child: Text("Cần mạng!"),
                          ):
                        ElevatedButton(
                          onPressed: () async {
                            Navigator.of(context).pop();
                            DateTime selectedStartDateTime = DateTime(
                              selectedStartDate.year,
                              selectedStartDate.month,
                              selectedStartDate.day,
                              selectedStartTime.hour,
                              selectedStartTime.minute,
                            );
                            DateTime? selectedDoneDateTime = selectedDoneDate != null && selectedDoneTime != null
                                ? DateTime(
                                    selectedDoneDate!.year,
                                    selectedDoneDate!.month,
                                    selectedDoneDate!.day,
                                    selectedDoneTime!.hour,
                                    selectedDoneTime!.minute,
                                  )
                                : null;
                            if (t != null) {
                              await todoState.updateTodo(
                                todo: t,
                                todoName: nameController.text,
                                startDate: selectedStartDateTime,
                                doneDate: selectedDoneDateTime,
                                description: descriptionController.text,
                                categoryID: selectedCategoryId!,
                                statusID: selectedStatusId!,
                              );
                            } else {
                              await todoState.addTodo(
                                todoName: nameController.text,
                                startDate: selectedStartDateTime,
                                doneDate: selectedDoneDateTime,
                                description: descriptionController.text,
                                categoryID: selectedCategoryId!,
                                statusID: selectedStatusId!,
                              );
                            }
                          },
                          child: Text(t != null ? "Lưu" : "OK"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}