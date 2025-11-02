// lib/screens/login_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart'; // Import AuthService provider
import 'signup_screen.dart'; // Import màn hình Đăng ký

// CHÚ Ý: Đã thay đổi từ StatelessWidget sang ConsumerStatefulWidget
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  // Bộ điều khiển để lấy dữ liệu từ các ô nhập
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Trạng thái loading để ngăn chặn người dùng nhấn nút nhiều lần
  bool _isLoading = false;

  // Hàm xử lý logic Đăng nhập
  Future<void> _handleSignIn() async {
    // 1. Kích hoạt trạng thái loading
    setState(() => _isLoading = true);

    // 2. Lấy dịch vụ xác thực từ Riverpod
    final authService = ref.read(authServiceProvider);

    // 3. Gọi hàm đăng nhập
    final user = await authService.signIn(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    // 4. Xử lý kết quả
    if (user == null && mounted) {
      // Đăng nhập thất bại -> Hiển thị thông báo
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đăng nhập thất bại. Kiểm tra email/mật khẩu.'),
        ),
      );
    }

    // 5. Tắt trạng thái loading
    if (mounted) {
      setState(() => _isLoading = false);
    }
    // LƯU Ý: Nếu đăng nhập thành công, AuthCheckScreen sẽ tự động chuyển hướng sang HomeScreen.
  }

  // Luôn phải giải phóng bộ điều khiển khi Widget bị hủy
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Chào Mừng Trở Lại',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 40),

              // 1. Ô nhập Email
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 20),

              // 2. Ô nhập Mật khẩu
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Mật khẩu',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 30),

              // 3. Nút Đăng nhập
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _handleSignIn,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        minimumSize: const Size(
                          double.infinity,
                          0,
                        ), // Đầy đủ chiều rộng
                      ),
                      child: const Text(
                        'ĐĂNG NHẬP',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),

              const SizedBox(height: 20),

              // 4. Chuyển sang màn hình Đăng ký
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const SignupScreen(),
                    ),
                  );
                },
                child: const Text(
                  'Chưa có tài khoản? Đăng ký ngay',
                  style: TextStyle(color: Colors.blueAccent),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
