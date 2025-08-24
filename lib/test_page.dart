// // main.dart
// import 'package:doanltdd/screens/login_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:firebase_core/firebase_core.dart'; // Import this

// // Import các màn hình/widget chính của bạn
// // import 'package:doanltdd/screens/home_screen.dart';
// // import 'package:doanltdd/screens/login_screen.dart';

// void main() async {
//   // Đảm bảo rằng Flutter binding đã được khởi tạo.
//   // Điều này là cần thiết để gọi các native code (như Firebase) trước khi runApp.
//   WidgetsFlutterBinding.ensureInitialized();

//   // Khởi tạo Firebase
//   await Firebase.initializeApp(
//     // options: DefaultFirebaseOptions.currentPlatform, // Có thể cần nếu bạn dùng FlutterFire CLI
//   );

//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Your App Title',
//       theme: ThemeData(
//         primarySwatch: Colors.blue,
//       ),
//       home: const LogInScreen(), // Hoặc màn hình bắt đầu của bạn
//     );
//   }
// }