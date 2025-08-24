import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';  // thêm thư viện fl_chart
// import '../models/todo.dart';
import '../models/status.dart';
import '../models/category.dart';
import '../models/reminder.dart';
import '../models/users.dart';

class ToDo {
  bool isCompleted;
  DateTime date;

  ToDo(this.isCompleted, this.date);
}

class ManageScreen extends StatefulWidget {
  const ManageScreen({super.key});
  @override
  _ManageScreenState createState() => _ManageScreenState();
}

enum FilterType { day, week, month, year }

class _ManageScreenState extends State<ManageScreen>{
  late List<ToDo> _todos;
  late List<Category> _categories;
  late List<Users> _users;
  
  FilterType _filter = FilterType.day;
  int? _selectedYear;

  @override
  void initState() {
    super.initState();
    _loadData();
    // Demo data ToDo, bạn thay thế bằng dữ liệu thật
    _todos = [
      ToDo(/*isCompleted=*/true, /*date=*/DateTime.now().subtract(Duration(days: 1))),
      ToDo(true, DateTime.now()),
      ToDo(false, DateTime.now()),
      ToDo(false, DateTime.now().subtract(Duration(days: 10))),
      ToDo(true, DateTime.now().subtract(Duration(days: 400))),
    ];
    _selectedYear = DateTime.now().year;
  }
  
  Future<void> _loadData() async {
    setState(() {
      _todos = [];
      _categories = [];
      _users = [];
    });
  }
  
  @override
  Widget build(BuildContext context) {
    final filteredTodos = _filterTodos();
    final completedCount = filteredTodos.where((t) => t.isCompleted).length;
    final pendingCount = filteredTodos.length - completedCount;

    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Screen'),
      ),
      drawer: Drawer(  
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blue,
              ),
              child: Text(
                'Manage',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.person),
              title: Text('Users'),
              onTap: () {
                // Navigate to Users screen
              },
            ),
            ListTile(
              leading: Icon(Icons.list),
              title: Text('Todos'),
              onTap: () {
                // Navigate to Todos screen
              },
            ),
            ListTile(
              leading: Icon(Icons.category),
              title: Text('Categories'),
              onTap: () {
                // Navigate to Categories screen
              },
            )
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.person,
                            color: Colors.blue,
                            value: '1,200',
                            percent: '+5%',
                            label: 'Users',
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.check_circle,
                            color: Colors.green,
                            value: '980',
                            percent: '+2%',
                            label: 'Active Users',
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.task,
                            color: Colors.orange,
                            value: '300',
                            percent: '-1%',
                            label: 'Todos',
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.attach_money,
                            color: Colors.purple,
                            value: '\$12K',
                            percent: '+8%',
                            label: 'Revenue',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            flex: 6,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Welcome to the Manage Screen',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),

                  SizedBox(height: 20),

                  // Bộ lọc ngày/tuần/tháng/năm
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildFilterButton(FilterType.day, 'Ngày'),
                      _buildFilterButton(FilterType.week, 'Tuần'),
                      _buildFilterButton(FilterType.month, 'Tháng'),
                      _buildFilterButton(FilterType.year, 'Năm'),
                    ],
                  ),

                  if (_filter == FilterType.year)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: ElevatedButton(
                        onPressed: () => _selectYear(context),
                        child: Text(_selectedYear?.toString() ?? 'Chọn năm'),
                      ),
                    ),

                  SizedBox(height: 10),

                  Expanded(
                    child: (completedCount + pendingCount) == 0
                        ? Center(child: Text('Không có dữ liệu'))
                        : PieChart(
                            PieChartData(
                              sections: [
                                PieChartSectionData(
                                  value: completedCount.toDouble(),
                                  color: Colors.green,
                                  title: 'Đã hoàn thành\n$completedCount',
                                  radius: 60,
                                  titleStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                                PieChartSectionData(
                                  value: pendingCount.toDouble(),
                                  color: Colors.red,
                                  title: 'Chưa hoàn thành\n$pendingCount',
                                  radius: 60,
                                  titleStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                              ],
                              sectionsSpace: 4,
                              centerSpaceRadius: 40,
                            ),
                          ),
                  ),

                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(FilterType type, String label) {
    final isGroup = _filter == type;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isGroup ? Colors.blue : Colors.grey[300],
          foregroundColor: isGroup ? Colors.white : Colors.black,
        ),
        onPressed: () {
          setState(() {
            _filter = type;
            if (type != FilterType.year) {
              _selectedYear = null;
            } else {
              _selectedYear = DateTime.now().year;
            }
          });
        },
        child: Text(label),
      ),
    );
  }

  List<ToDo> _filterTodos() {
    DateTime now = DateTime.now();
    switch (_filter) {
      case FilterType.day:
        return _todos.where((t) =>
            t.date.year == now.year &&
            t.date.month == now.month &&
            t.date.day == now.day).toList();
      case FilterType.week:
        int currentWeekday = now.weekday;
        DateTime weekStart = now.subtract(Duration(days: currentWeekday - 1));
        DateTime weekEnd = weekStart.add(Duration(days: 6));
        return _todos.where((t) =>
          t.date.isAfter(weekStart.subtract(Duration(seconds: 1))) &&
          t.date.isBefore(weekEnd.add(Duration(seconds: 1)))
        ).toList();
      case FilterType.month:
        return _todos.where((t) =>
            t.date.year == now.year &&
            t.date.month == now.month).toList();
      case FilterType.year:
        if (_selectedYear == null) return [];
        return _todos.where((t) => t.date.year == _selectedYear).toList();
    }
  }

  Future<void> _selectYear(BuildContext context) async {
    final currentYear = DateTime.now().year;
    final years = List.generate(10, (index) => currentYear - index);
    int? picked = await showDialog<int>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: Text('Chọn năm'),
          children: years.map((year) => SimpleDialogOption(
            onPressed: () => Navigator.pop(context, year),
            child: Text(year.toString()),
          )).toList(),
        );
      }
    );
    if (picked != null) {
      setState(() {
        _selectedYear = picked;
      });
    }
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color color,
    required String value,
    required String percent,
    required String label,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: color),
            SizedBox(height: 8),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text(
                  percent,
                  style: TextStyle(
                    fontSize: 16,
                    color: percent.startsWith('+') ? Colors.green : Colors.red,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ))
          ],
        ),
      ),
    );
  }
}
