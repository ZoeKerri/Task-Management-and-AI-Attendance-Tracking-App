import 'package:doanltdd/models/users.dart';
import 'package:doanltdd/provider/app_state.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:doanltdd/screens/home_screen.dart'; 
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../service/user_service.dart';
import '../database/firebase_db_service.dart';
import '../provider/app_state.dart';
import 'package:provider/provider.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'dart:io';

// Chuyển LogInScreen thành StatefulWidget
class LogInScreen extends StatefulWidget {
  const LogInScreen({super.key});

  @override
  State<LogInScreen> createState() => _LogInScreenState();
}

class _LogInScreenState extends State<LogInScreen> {
  final String webClientId = '97435960842-trbvqnjv51mre1nuostmlkq2m44t5a2a.apps.googleusercontent.com';
  @override
  void initState() {
    super.initState();
     WidgetsBinding.instance.addPostFrameCallback((_) {
    _initialize(context); 
  });
  }

  // Hàm khởi tạo để kiểm tra trạng thái đăng nhập
  Future<void> _initialize(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool hasConnection = await hasNetworkConnection();
    if (!hasConnection && mounted) {
      context.read<TodoState>().hasConnection = false;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else if (mounted) {
      context.read<TodoState>().hasConnection = true;
    }
    // Lấy giá trị isLogin, mặc định là false nếu chưa có
    bool isLoggedIn = prefs.getBool('isLogin') ?? false;

    if (isLoggedIn) {
      String UID = prefs.getString('uid') ?? 'Guest';
      bool isUserExist = await UserService.instance.isUserExist(UID);
      if(!isUserExist)
      {
        await SharedPreferences.getInstance().then((prefs) {
                prefs.setBool('isLogin', false);
                prefs.remove('uid');
              });
      }
      else if(isUserExist && mounted)
      {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    }
  }
  Future<bool> hasNetworkConnection() async {
      try {
        return await InternetConnection().hasInternetAccess.timeout(
          const Duration(seconds: 5),
          onTimeout: () => false, // Trả về false nếu timeout
        );
      } catch (e) {
        print('Error checking network: $e');
        return false;
      }
    }


  Future<UserCredential?> loginWithGoogle(BuildContext context) async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        serverClientId: webClientId,
      );
      await googleSignIn.signOut();
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser != null) {
        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

        final AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        return await FirebaseAuth.instance.signInWithCredential(credential);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Bạn đã hủy đăng nhập")),
          );
        }
        print("Người dùng đã hủy đăng nhập.");
      }
    } on FirebaseAuthException catch (e) {
      print("Firebase Auth Error: ${e.code} - ${e.message}");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Authentication Error: ${e.message}")),
        );
      }
    } catch (e) {
      print("General Google Sign-In Error: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Sign-In Failed: $e")),
        );
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<TodoState>(context, listen: false);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        leading: IconButton(onPressed: () => {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          )}, 
        icon: Icon(Icons.arrow_back)),
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/login_screen.jpg"),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: InkWell(
            onTap: () async {
              await loginWithGoogle(context).then((userCredential) async {
                if (userCredential != null) {
                  SharedPreferences prefs = await SharedPreferences.getInstance();
                  await prefs.setString('uid', userCredential.user!.uid);
  
                  await prefs.setBool('isLogin', true);
                  
                  bool isUserExist =  await UserService.instance.isUserExist(userCredential.user!.uid);

                  if(!isUserExist)
                  {
                    Users u = Users(id: userCredential.user!.uid, 
                    name: userCredential.user!.displayName!, 
                    email: userCredential.user!.email!);
                    UserService.instance.insertUser(u);
                      try {
                      // Chuyển đổi đối tượng Users thành Map<String, dynamic>
                      // Đảm bảo lớp Users của bạn có phương thức toMap()
                      await FirebaseDBService.instance.create(
                        path: 'users/${u.id}', 
                        data: u.toMap(), 
                      );
                      print('Dữ liệu người dùng đã được upload lên Firebase thành công!');
                    } catch (e) {
                      print('Lỗi khi upload dữ liệu người dùng lên Firebase: $e');
                    }
                  }

                  if (context.mounted) {
                    appState.initialize(hasConnect: true);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Đăng nhập thành công")),
                    );
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const HomeScreen()),
                    );
                  }
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Đăng nhập thất bại")),
                    );
                  }
                }
              });
            },
            borderRadius: BorderRadius.circular(30),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(30),
                color: Colors.black.withOpacity(0.7),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  FaIcon(FontAwesomeIcons.google, color: Colors.red, size: 20),
                  SizedBox(width: 12),
                  Text(
                    "Đăng nhập với Google",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}