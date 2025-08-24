import 'package:doanltdd/service/user_service.dart';
import 'package:flutter/material.dart';
import 'login_screen.dart';
import '../models/todo.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../provider/app_state.dart';
import 'package:provider/provider.dart';
import '../models/users.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../database/firebase_db_service.dart';

class SettingsPage extends StatefulWidget {
  final List<ToDo> foundToDo;

  const SettingsPage({
    required this.foundToDo,
    super.key,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  final String _serverUrl = 'http://172.31.98.144:8000';
  final TextEditingController _nameController = TextEditingController();
  String? currentImgUrl;
  TodoState? appState;
  SharedPreferences? prefs;

  @override
  void initState() {
    super.initState();
    // Khởi tạo và lấy dữ liệu ban đầu
    appState = Provider.of<TodoState>(context, listen: false);
  }

  Future<Map<String, String>> _initUserInfo(Users? u) async {
    prefs = await SharedPreferences.getInstance();
    if (u != null && u.imageUrl != null && u.imageUrl!.isNotEmpty) {
      final file = File(u.imageUrl!);
      _imageFile = file.existsSync() ? file : null;
    } else {
      _imageFile = null;
    }
    return {
      'name': u?.name ?? '',
      'gmail': u?.email ?? '',
      'id': u?.id ?? '',
      'imgUrl': u?.imageUrl ?? '',
    };
  }

  Future<void> _uploadImage(Users u) async {
    if (_imageFile == null || _nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chưa chọn ảnh hoặc chưa nhập tên!')),
      );
      return;
    }

    try {
      final mimeTypeData = lookupMimeType(_imageFile!.path)!.split('/');

      var request = http.MultipartRequest('POST', Uri.parse('$_serverUrl/uploadfile/'));

      // Thêm file
      request.files.add(await http.MultipartFile.fromPath(
        'file',
        _imageFile!.path,
        contentType: MediaType(mimeTypeData[0], mimeTypeData[1]),
      ));

      // Thêm text field
      request.fields['person_name'] = _nameController.text;

      var response = await request.send();
      final respStr = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final localPath = await saveImageLocally(_imageFile!);

        Users updatedUser = u.copyWith(
          imageUrl: localPath,
          isVerified: true,
          verifiedName: _nameController.text,
        );

        await UserService.instance.updateUser(updatedUser);
        await FirebaseDBService.instance.create(
          path: 'users/${updatedUser.id}',
          data: updatedUser.toMap(),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload thành công: $respStr')),
        );
        appState!.currentUser?.verifiedName = _nameController.text;
        appState!.currentUser?.isVerified = true;
        _nameController.clear();
        setState(() => _imageFile = null);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi ${response.statusCode}: $respStr')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Có lỗi xảy ra: $e')),
      );
    }
  }

  Future<String> saveImageLocally(File image) async {
    final directory = await getApplicationDocumentsDirectory();
    final fileName = 'user_avatar_${DateTime.now().millisecondsSinceEpoch}.png';
    final localFile = File('${directory.path}/$fileName');

    final newFile = await image.copy(localFile.path);
    return newFile.path;
  }

  void _showSyncConfirmationDialog(BuildContext context, Users u) {
    bool isLoading = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: const Text(
                "VUI LÒNG NHẬP TÊN CHÍNH THỨC CỦA BẠN!",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "THÔNG TIN NÀY SẼ DÙNG ĐỂ XÁC THỰC KHI ĐIỂM DANH.",
                    style: TextStyle(fontSize: 14),
                  ),
                  const Text(
                    "VÀ CHỈ CÓ THỂ XÁC THỰC MỘT LẦN.",
                    style: TextStyle(fontSize: 14, color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    "HÌNH ẢNH BẮT BUỘC PHẢI LÀ ẢNH MỘT KHUÔN MẶT DUY NHẤT VÀ KHÔNG CHE CHẮN GÌ.",
                    style: TextStyle(fontSize: 14, color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: "Nhập tên chính thức",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (isLoading) const Center(child: CircularProgressIndicator()),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text("Hủy"),
                ),
                ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          if (_nameController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Vui lòng nhập tên!")),
                            );
                            return;
                          }
                          setState(() => isLoading = true);
                          await _uploadImage(u);
                          setState(() => isLoading = false);
                          Navigator.of(dialogContext).pop(_nameController.text);
                        },
                  child: const Text("Xác nhận"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<File> _getLocalFile(String filename) async {
    String dir = (await getApplicationDocumentsDirectory()).path;
    File file = File('$dir/$filename');
    return file;
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Xác nhận đăng xuất'),
          content: const Text('Bạn có chắc chắn muốn đăng xuất không?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Hủy'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              child: const Text('Đăng xuất'),
              onPressed: () async {
                await SharedPreferences.getInstance().then((prefs) {
                  prefs.setBool('isLogin', false);
                  prefs.remove('uid');
                });
                appState?.currentUser = null;
                Navigator.of(dialogContext).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => LogInScreen()),
                  (Route<dynamic> route) => false,
                );
              },
            ),
          ],
        );
      },
    );
  }

  Map<String, Map<String, int>> _getToDoSummary() {
    int todayDoneCount = 0;
    int todayPendingCount = 0;
    int thisWeekDoneCount = 0;
    int thisWeekPendingCount = 0;
    int thisYearDoneCount = 0;
    int thisYearPendingCount = 0;
    int allDoneCount = 0;
    int allPendingCount = 0;

    final DateTime now = DateTime.now();
    final DateTime startOfToday = DateTime(now.year, now.month, now.day);
    final DateTime endOfToday = DateTime(now.year, now.month, now.day, 23, 59, 59);

    final DateTime startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final DateTime endOfWeek = startOfWeek.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));

    final DateTime startOfYear = DateTime(now.year, 1, 1);
    final DateTime endOfYear = DateTime(now.year, 12, 31, 23, 59, 59);

    for (var todo in widget.foundToDo) {
      if (todo.statusID == 3) {
        allDoneCount++;
      } else {
        allPendingCount++;
      }

      if (todo.doneDate != null) {
        final DateTime todoDate = todo.doneDate!;

        if (todoDate.isAfter(startOfToday) && todoDate.isBefore(endOfToday)) {
          if (todo.statusID == 3) {
            todayDoneCount++;
          } else {
            todayPendingCount++;
          }
        }

        if (todoDate.isAfter(startOfWeek.subtract(const Duration(milliseconds: 1))) &&
            todoDate.isBefore(endOfWeek.add(const Duration(milliseconds: 1)))) {
          if (todo.statusID == 3) {
            thisWeekDoneCount++;
          } else {
            thisWeekPendingCount++;
          }
        }

        if (todoDate.isAfter(startOfYear.subtract(const Duration(milliseconds: 1))) &&
            todoDate.isBefore(endOfYear.add(const Duration(milliseconds: 1)))) {
          if (todo.statusID == 3) {
            thisYearDoneCount++;
          } else {
            thisYearPendingCount++;
          }
        }
      }
    }

    return {
      'today': {'done': todayDoneCount, 'pending': todayPendingCount},
      'thisWeek': {'done': thisWeekDoneCount, 'pending': thisWeekPendingCount},
      'thisYear': {'done': thisYearDoneCount, 'pending': thisYearPendingCount},
      'all': {'done': allDoneCount, 'pending': allPendingCount},
    };
  }

  Future<void> _pickImage(Users u) async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;

    final tempImage = File(pickedFile.path);

    final directory = await getApplicationDocumentsDirectory();
    final imageDir = Directory('${directory.path}/userImage');
    if (!await imageDir.exists()) {
      await imageDir.create(recursive: true);
    }

    final fileName = 'avatar_${DateTime.now().millisecondsSinceEpoch}.png';
    final savedImage = await tempImage.copy('${imageDir.path}/$fileName');

    currentImgUrl = savedImage.path;

    Users newUser = u.copyWith(imageUrl: currentImgUrl);
    u.imageUrl = currentImgUrl;
    await UserService.instance.updateUser(newUser);

    setState(() {
      _imageFile = savedImage;
    });

    print('Ảnh đã lưu tại: ${savedImage.path}');
  }

  void _showSummaryDialog(BuildContext context) {
    final Map<String, Map<String, int>> summary = _getToDoSummary();

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Tóm Tắt Hoạt Động'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tổng số ToDo:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('  Đã hoàn thành: ${summary['all']!['done']}'),
              Text('  Chưa hoàn thành: ${summary['all']!['pending']}'),
              const SizedBox(height: 12),
              Text(
                'ToDo Hôm nay:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('  Đã hoàn thành: ${summary['today']!['done']}'),
              Text('  Chưa hoàn thành: ${summary['today']!['pending']}'),
              const SizedBox(height: 12),
              Text(
                'ToDo Tuần này:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('  Đã hoàn thành: ${summary['thisWeek']!['done']}'),
              Text('  Chưa hoàn thành: ${summary['thisWeek']!['pending']}'),
              const SizedBox(height: 12),
              Text(
                'ToDo Năm nay:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('  Đã hoàn thành: ${summary['thisYear']!['done']}'),
              Text('  Chưa hoàn thành: ${summary['thisYear']!['pending']}'),
              const SizedBox(height: 16),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Đóng'),
            ),
          ],
        );
      },
    );
  }

  String _shortenString(String text, int maxLength) {
    if (text.length > maxLength) {
      final int halfLength = (maxLength - 3) ~/ 2;
      return text.substring(0, halfLength) + '...' + text.substring(text.length - halfLength);
    }
    return text;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, String>>(
      future: _initUserInfo(appState!.currentUser),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final userInfo = snapshot.data!;
        final userID = _shortenString(userInfo['id']!, 30);
        final userName = _shortenString(userInfo['name']!, 30);
        final userGmail = _shortenString(userInfo['gmail']!, 30);
        String? imageUrl = userInfo['imgUrl'] ?? '';

        final bool hasConnection = context.read<TodoState>().hasConnection;
        final bool isLogin = prefs?.getBool('isLogin') ?? false;

        return Scaffold(
          body: !hasConnection || !isLogin
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "Vui lòng kết nối internet để sử dụng toàn bộ chức năng của ứng dụng.",
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Text("Hoặc"),
                        TextButton(
                          onPressed: () => Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (context) => const LogInScreen()),
                            (Route<dynamic> route) => false,
                          ),
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.blue,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            shadowColor: Colors.black,
                            elevation: 4,
                          ),
                          child: const Text(
                            'Đăng nhập',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Hình tròn hiển thị ảnh đại diện
                            GestureDetector(
                              onTap: () async {
                                await _pickImage(appState!.currentUser!);
                              },
                              child: CircleAvatar(
                                radius: 40,
                                backgroundColor: Colors.blueGrey,
                                backgroundImage: (imageUrl != null && imageUrl.isNotEmpty && File(imageUrl).existsSync())
                                    ? FileImage(File(imageUrl))
                                    : null,
                                child: (imageUrl == null || imageUrl.isEmpty || !File(imageUrl).existsSync())
                                    ? const Icon(Icons.person, size: 40, color: Colors.white)
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Icon Sync/Verified dưới hình ảnh
                            appState!.currentUser?.isVerified == true
                                ? const Icon(Icons.verified, color: Colors.green, size: 24)
                                : IconButton(
                                    icon: const Icon(Icons.sync, color: Colors.grey, size: 24),
                                    onPressed: appState!.currentUser != null
                                        ? () => _showSyncConfirmationDialog(context, appState!.currentUser!)
                                        : null,
                                  ),
                            const SizedBox(height: 16),
                            const Text(
                              'Thông tin người dùng',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (appState!.currentUser != null && appState!.currentUser!.isVerified) ...[
                              Text(
                                'Tên người dùng xác thực: ${appState!.currentUser!.verifiedName}',
                                style: TextStyle(color: Colors.green),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                            ],
                            Row(
                              children: [
                                const Text(
                                  'ID:',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    userID,
                                    style: const TextStyle(fontSize: 16, color: Colors.black),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Text(
                                  'Username:',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    userName,
                                    style: const TextStyle(fontSize: 16, color: Colors.black),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Text(
                                  'Gmail:',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    userGmail,
                                    style: const TextStyle(fontSize: 16, color: Colors.black),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                          backgroundColor: Colors.grey[100],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          _showSummaryDialog(context);
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: const [
                                Icon(Icons.summarize, color: Colors.deepOrange),
                                SizedBox(width: 12),
                                Text(
                                  'Tóm tắt hoạt động',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                          ],
                        ),
                      ),
                      const SizedBox(height: 2),
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                          backgroundColor: Colors.grey[100],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          _showLogoutConfirmationDialog(context);
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: const [
                                Icon(Icons.logout, color: Colors.deepOrange),
                                SizedBox(width: 12),
                                Text(
                                  'Đăng xuất',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}