// lib/screens/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';
import '../providers/cart_provider.dart'; // Để dọn dẹp giỏ hàng khi đăng xuất
import 'edit_profile_screen.dart';
import 'order_history_screen.dart';
import 'admin_dashboard_screen.dart'; // Import màn hình Admin

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Lắng nghe các provider ở ĐẦU HÀM BUILD
    final userProfileAsync = ref.watch(userProfileProvider);
    final isAdmin = ref.watch(isAdminProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Hồ Sơ Cá Nhân')),
      body: userProfileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Lỗi tải hồ sơ: $e')),
        data: (profile) {
          // Các biến local này phải ở bên trong 'data:'
          final email = ref.watch(authStateProvider).value?.email ?? 'N/A';
          final name = profile?['name'] ?? 'Chưa cập nhật tên';
          final address = profile?['address'] ?? 'Chưa có địa chỉ giao hàng';

          return SingleChildScrollView(
            child: Column(
              children: [
                // 1. Thông tin Chung (Card)
                Card(
                  margin: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const ListTile(
                        leading: Icon(Icons.account_circle, size: 40),
                        title: Text(
                          'Thông tin chung',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.person, color: Colors.blue),
                        title: Text(name),
                        subtitle: const Text('Tên người dùng'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.email, color: Colors.blue),
                        title: Text(email),
                        subtitle: const Text('Email'),
                      ),
                      ListTile(
                        leading: const Icon(
                          Icons.location_on,
                          color: Colors.blue,
                        ),
                        title: const Text('Địa chỉ giao hàng'),
                        subtitle: Text(address, maxLines: 2),
                      ),
                    ],
                  ),
                ),

                // 2. Các Tùy chọn Quản lý
                const SizedBox(height: 20),

                if (isAdmin) ...[
                  ListTile(
                    leading: Icon(
                      Icons.admin_panel_settings,
                      color: Colors.red[700],
                    ),
                    title: const Text('ADMIN DASHBOARD'),
                    subtitle: const Text('Truy cập khu vực quản trị'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const AdminDashboardScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(indent: 16, endIndent: 16),
                ],

                ListTile(
                  leading: const Icon(Icons.history),
                  title: const Text('Lịch Sử Đơn Hàng'),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const OrderHistoryScreen(),
                      ),
                    );
                  },
                ),
                const Divider(indent: 16, endIndent: 16),

                ListTile(
                  leading: const Icon(Icons.edit),
                  title: const Text('Cập nhật Thông tin & Địa chỉ'),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const EditProfileScreen(),
                      ),
                    );
                  },
                ),
                const Divider(indent: 16, endIndent: 16),

                // 3. Đăng xuất (ĐÃ SỬA LỖI)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton.icon(
                    // <<<--- BẮT ĐẦU SỬA LỖI ---
                    onPressed: () async {
                      // 1. Thêm 'async'
                      // Dọn dẹp trạng thái
                      ref.invalidate(cartProvider);
                      ref.invalidate(userProfileProvider);

                      // 2. Đợi đăng xuất hoàn tất
                      await ref.read(authServiceProvider).signOut();

                      // 3. Đóng (pop) màn hình ProfileScreen
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },

                    // <<<--- KẾT THÚC SỬA LỖI ---
                    icon: const Icon(Icons.logout),
                    label: const Text('ĐĂNG XUẤT'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
