// coop_screen.dart
import 'package:doanltdd/screens/demo_attendance_page.dart';
import 'package:doanltdd/service/coop_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/todo.dart';
import '../database/firebase_db_service.dart';
import '../models/pending.dart';
import '../models/coop.dart';
import '../models/realtime_checkin.dart';
import '../models/role.dart';

class CoopScreen extends StatefulWidget {
  final ToDo todo;
  final Coop coop;
  final List<RealtimeCheckin> checkin;

  const CoopScreen({super.key, required this.todo, required this.coop, required this.checkin});

  @override
  _CoopScreenState createState() => _CoopScreenState();
}

class _CoopScreenState extends State<CoopScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> _options = [
      'Thông tin',
      'Thành viên',
      'Điểm danh',
      'Hàng chờ',
    ];

    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 48, 16, 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade800, Colors.blue.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row( 
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
                IconButton(
                  onPressed: () => _showExtractConfirmation(context, widget.coop),
                  icon: const Icon(Icons.document_scanner_rounded, color: Colors.white),
                ),
                IconButton(
                  onPressed: () {
                     Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => AttendancePage(c: widget.coop)),
                    );
                  },
                  icon: const Icon(Icons.verified_user_outlined, color: Colors.white),
                ),
                ]
                ),
                
                Center(
                  child: Text(
                    '${widget.todo.todoName} - ${widget.coop.coopID}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Danh mục: ${widget.todo.categoryID}",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                    ),
                    Text(
                      "Trạng thái: ${widget.todo.statusID == 1 ? "Chưa hoàn thành" : widget.todo.statusID == 2 ? "Đang thực hiện" : "Hoàn thành"}",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Bắt đầu: ${widget.todo.startDate != null ? DateFormat('dd/MM/yyyy').format(widget.todo.startDate!) : "Không rõ"}",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                    ),
                    Text(
                      "Hoàn thành: ${widget.todo.doneDate != null ? DateFormat('dd/MM/yyyy').format(widget.todo.doneDate!) : "Không rõ"}",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // TabBar
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: Colors.blue.shade600,
              unselectedLabelColor: Colors.grey,
              indicatorColor: Colors.blue.shade600,
              labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
              tabs: _options.map((option) => Tab(text: option)).toList(),
            ),
          ),
          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                DescriptionPage(todo: widget.todo),
                AcceptedMemberPage(coop: widget.coop),
                RealTimeEventCheckInPage(checkin: widget.checkin),
                PendingPage(coop: widget.coop),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DescriptionPage extends StatelessWidget {
  final ToDo todo;

  const DescriptionPage({super.key, required this.todo});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Nội dung công việc',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade600,
                    ),
              ),
              const SizedBox(height: 12),
              Text(
                todo.description ?? "Không có mô tả.",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

  void _showExtractConfirmation(BuildContext context, Coop coop) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Xác nhận tạo sự kiện điểm danh?"),
          content: Text("Bạn có chắc chắn muốn tạo sự kiện điểm danh cho công việc này?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("Hủy"),
            ),
            TextButton(
              onPressed: () async {
                List <RealtimeCheckin> li = CoopService.instance.toRealtimeCheckins(coop);
                await CoopService.instance.createCheckins('Checkin/${coop.coopID}', li);
                Navigator.of(context).pop();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.blue),
              child: Text("Xác nhận"),
            ),
          ],
        );
      },
    );
  }

class PendingPage extends StatefulWidget {
  final Coop coop;

  const PendingPage({super.key, required this.coop});

  @override
  _PendingPageState createState() => _PendingPageState();
}

class _PendingPageState extends State<PendingPage> {
  @override
  Widget build(BuildContext context) {
    final Pendings = widget.coop.pendingMembers.values.toList();

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: Pendings.length,
      itemBuilder: (context, index) {
        final member = Pendings[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue.shade100,
              child: Text(
                member.verifiedName[0].toUpperCase(),
                style: TextStyle(color: Colors.blue.shade600),
              ),
            ),
            title: Text(
              member.verifiedName,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            subtitle: Text(
              'Trạng thái: ${member.status}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.check_circle, color: Colors.green.shade600),
                  onPressed: () async {
                    try {
                      String keyName = await CoopService.instance
                          .approvePending(widget.coop, member);
                      widget.coop.pendingMembers.remove(member.key);
                      widget.coop.members[keyName] = Role.Member.name.toString();
                      setState(() {}); 
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Lỗi: $e')),
                      );
                    }
                  },
                ),
                IconButton(
                  icon: Icon(Icons.cancel, color: Colors.red.shade600),
                  onPressed: () async {
                    try {
                      widget.coop.pendingMembers.remove(member.key);
                      await CoopService.instance.saveCoop(widget.coop);
                      setState(() {}); // Refresh the UI
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Lỗi: $e')),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class AcceptedMemberPage extends StatefulWidget {
  final Coop coop;

  const AcceptedMemberPage({super.key, required this.coop});

  @override
  _AcceptedMemberPageState createState() => _AcceptedMemberPageState();
}

class _AcceptedMemberPageState extends State<AcceptedMemberPage> {
  @override
  Widget build(BuildContext context) {
    // Chuyển từ pendingMembers sang members
    final members = widget.coop.members.entries.toList();

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: members.length,
      itemBuilder: (context, index) {
        final member = members[index]; // member là MapEntry<String, String> (key: tên, value: role)
        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue.shade100,
              child: Text(
                member.key[0].toUpperCase(), // Sử dụng ký tự đầu của key (tên thành viên)
                style: TextStyle(color: Colors.blue.shade600),
              ),
            ),
            title: Text(
              member.key, // Hiển thị tên thành viên (key)
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            subtitle: Text(
              'Vai trò: ${member.value}', // Hiển thị role (value)
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
            ),
            trailing: Text(
              member.value, 
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: member.value == "Member" ? Colors.green.shade600 : Colors.orange.shade600, // Màu khác nhau cho role
              ),
            ),
          ),
        );
      },
    );
  }
}

class RealTimeEventCheckInPage extends StatefulWidget {
  final List<RealtimeCheckin> checkin;

  const RealTimeEventCheckInPage({super.key, required this.checkin});

  @override
  _RealTimeEventCheckInPageState createState() => _RealTimeEventCheckInPageState();
}

class _RealTimeEventCheckInPageState extends State<RealTimeEventCheckInPage> {
  @override
  Widget build(BuildContext context) {
    // Chuyển từ pendingMembers sang members
    final members = widget.checkin;

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: members.length,
      itemBuilder: (context, index) {
        final member = members[index]; 
        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue.shade100,
              child: Text(
                member.member[0].toUpperCase(), // Sử dụng ký tự đầu của key (tên thành viên)
                style: TextStyle(color: Colors.blue.shade600),
              ),
            ),
            title: Text(
              member.member, // Hiển thị tên thành viên (key)
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            subtitle: Text(
              'Trạng thái điểm danh: ${member.isChecked.toString()}', // Hiển thị role (value)
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
            ),
            trailing: Text(
              member.isChecked.toString(), 
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: member.isChecked == true ? Colors.green.shade600 : Colors.red, // Màu khác nhau cho role
              ),
            ),
          ),
        );
      },
    );
  }
}