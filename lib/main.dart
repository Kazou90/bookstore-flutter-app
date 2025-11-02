import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // Đã được tạo tự động bởi FlutterFire CLI
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Nếu bạn dùng Riverpod

// >>> BƯỚC QUAN TRỌNG: Import phiên bản AuthCheckScreen CÓ LOGIC từ thư mục screens
import 'package:appbook/screens/auth_check_screen.dart';

void main() async {
  // Đảm bảo Flutter Widgets đã được khởi tạo
  WidgetsFlutterBinding.ensureInitialized();

  // Khởi tạo Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Bọc ứng dụng bằng ProviderScope nếu dùng Riverpod
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Book Store App',
      theme: ThemeData(primarySwatch: Colors.blue),

      // Bắt đầu với màn hình kiểm tra trạng thái đăng nhập
      // Lớp AuthCheckScreen này là lớp được import từ dòng 8
      home: const AuthCheckScreen(),
    );
  }
}
