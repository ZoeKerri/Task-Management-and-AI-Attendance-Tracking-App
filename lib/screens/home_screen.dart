import 'package:doanltdd/screens/TaskOverviewScreen.dart';
import 'package:doanltdd/screens/demo_attendance_page.dart';
import 'package:doanltdd/screens/donate_screen.dart';
import 'package:doanltdd/screens/setting_page.dart';
import 'package:doanltdd/service/todo_service.dart';
import 'package:flutter/material.dart';
import 'todo_screen.dart';
import '../widgets/dashboard_layout.dart';
import '../widgets/menu_card.dart';
import 'package:doanltdd/database/firebase_db_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo.dart';
import 'package:provider/provider.dart';
import '../provider/app_state.dart';
import '../screens/demo_attendance_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0; // Lưu trạng thái của tab hiện tại
  List<ToDo> allTodos = []; // Danh sách ToDo từ SQLite
  String _currentUsername = '';

  // Khởi tạo data từ firebase về hoặc từ sqlite lên
  @override
  void initState() {
    super.initState();
    initToDoData();
  }

  Future<void> initToDoData() async {
    await Provider.of<TodoState>(context, listen: false).initialize();
    List<ToDo> fetchedToDos = await TodoService.instance.getAllTodos(); // Tải dữ liệu ban đầu từ SQLite

    // Cập nhật trạng thái sau khi tải và đồng bộ dữ liệu
    setState(() {
      _currentUsername = context.read<TodoState>().currentUser?.name ?? "Guest";
      allTodos = fetchedToDos; // Cập nhật danh sách ToDo
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index; // Cập nhật index của tab
    });
  }

  // Danh sách các widget tương ứng với từng tab
  List<Widget> _widgetOptions() {
    return [
      HomeContent(todos: allTodos), // Tab Home
      SettingsPage(foundToDo: allTodos), // Tab Settings
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Xin chào ',
              ),
              TextSpan(
                text: _currentUsername.length > 10
                    ? '${_currentUsername.substring(0, 10)}...'
                    : _currentUsername,
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
              ),
            ],
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 4,
        actions: [
          IconButton(onPressed: () {}
          , icon: Icon(Icons.notifications))
        ],
      ),
      body: _widgetOptions()[_selectedIndex], // Hiển thị nội dung dựa trên tab được chọn
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped, // Xử lý khi nhấn vào tab
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Tài khoản',
          ),
        ],
      ),
    );
  }
}

class HomeContent extends StatelessWidget {
  final List<ToDo> todos;

  const HomeContent({super.key, required this.todos});

  @override
  Widget build(BuildContext context) {
    return DashboardLayout(
      createSchedule: MenuCard(
        title: 'Tạo lịch',
        color: Colors.blue[200]!,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => TodoScreen()),
          );
        },
      ),
      history: MenuCard(
        title: 'Demo điểm danh',
        color: Colors.green[200]!,
        onTap: () {
          //trien khai sau
        },
      ),
      statistics: MenuCard(
        title: 'Thống kê',
        color: Colors.orange[200]!,
        onTap: () {
          // Navigator.push(
          //   context,
          //   MaterialPageRoute(
          //     builder: (context) => StatisticsScreen(
          //       todos: todos,
          //     ),
          //   ),
          // );
        },
      ),
      donate: MenuCard(
        title: 'Đóng góp',
        color: Colors.purple[200]!,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DonateScreen()),
          );
        },
      ),
    );
  }
}