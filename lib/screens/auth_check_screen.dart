import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart'; // Import providers
import 'home_screen.dart';
import 'login_screen.dart';

class AuthCheckScreen extends ConsumerWidget {
  const AuthCheckScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Lắng nghe trạng thái người dùng
    final authState = ref.watch(authStateProvider);

    return authState.when(
      // Khi đang tải dữ liệu (loading)
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      // Khi có lỗi
      error: (err, stack) => Scaffold(body: Center(child: Text('Lỗi: $err'))),
      // Khi có dữ liệu (data)
      data: (user) {
        if (user == null) {
          // Chưa đăng nhập: Chuyển đến màn hình Login
          return const LoginScreen();
        } else {
          // Đã đăng nhập: Chuyển đến màn hình Home
          return const HomeScreen();
        }
      },
    );
  }
}
