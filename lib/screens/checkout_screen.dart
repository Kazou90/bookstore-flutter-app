// lib/screens/checkout_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Cho FieldValue.serverTimestamp()

import '../model/cart_item.dart';
import '../providers/cart_provider.dart';
import '../providers/providers.dart';
import '../services/firestore_service.dart';
import 'edit_profile_screen.dart';
import 'order_success_screen.dart';

// ======================================================
// HÀM XỬ LÝ ĐẶT HÀNG (Logic Đơn giản - COD)
// ======================================================

Future<void> _handlePlaceOrder(
  BuildContext context,
  WidgetRef ref,
  List<CartItem> cartItems,
  double total,
) async {
  final userId = ref.read(userIdProvider);
  final profileData = ref.read(userProfileProvider).value;
  final firestoreService = ref.read(firestoreServiceProvider); // Lấy Service

  // 1. Kiểm tra điều kiện cần thiết
  if (userId == null ||
      profileData == null ||
      profileData['address'] == null ||
      profileData['address'].isEmpty) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Vui lòng cung cấp địa chỉ giao hàng trước.'),
      ),
    );
    return;
  }

  // 2. Chuẩn bị dữ liệu đơn hàng
  final orderData = {
    'userId': userId,
    'orderDate': FieldValue.serverTimestamp(),
    'totalAmount': total,
    'status': 'Pending',
    'shippingAddress': profileData['address'],
    'customerName': profileData['name'] ?? 'Khách hàng',
    'items': cartItems
        .map(
          (item) => {
            'bookId': item.book.id,
            'title': item.book.title,
            'quantity': item.quantity,
            'price': item.book.price,
          },
        )
        .toList(),
  };

  try {
    // 3. Gọi Service để ghi đơn hàng
    await firestoreService.placeOrderSimple(orderData);

    // 4. Xóa giỏ hàng cục bộ
    ref.read(cartProvider.notifier).clearCart();

    // 5. Điều hướng đến màn hình thành công
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const OrderSuccessScreen()),
    );
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Lỗi khi đặt hàng: ${e.toString()}')),
    );
  }
}

class CheckoutScreen extends ConsumerWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);
    final userProfileAsync = ref.watch(userProfileProvider);

    // Xử lý giỏ hàng rỗng
    if (cartItems.isEmpty) {
      // Có thể dùng một dialog hoặc chuyển hướng về CartScreen
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Thanh Toán')),
      body: userProfileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Lỗi tải hồ sơ: $e')),
        data: (profile) {
          final address =
              profile?['address'] ?? 'Chưa có địa chỉ. Vui lòng nhập.';
          final name = profile?['name'] ?? 'Chưa có tên';

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Thông tin giao hàng
                      const Text(
                        '1. Thông tin giao hàng',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          title: Text(name),
                          subtitle: Text(address),
                          trailing: IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const EditProfileScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),

                      // 2. Tổng quan đơn hàng
                      const Text(
                        '2. Tổng quan đơn hàng',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      // Tóm tắt các mặt hàng
                      ...cartItems.map(
                        (item) => ListTile(
                          title: Text(item.book.title),
                          trailing: Text(
                            '${item.quantity} x ${item.book.price} USD',
                          ),
                        ),
                      ),
                      const Divider(height: 30),

                      // Tổng tiền
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Tổng thanh toán:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${total.toStringAsFixed(2)} USD',
                            style: const TextStyle(
                              fontSize: 24,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // 3. Nút Đặt hàng (Luôn nằm ở dưới cùng)
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.grey.shade300)),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _handlePlaceOrder(context, ref, cartItems, total);
                    },
                    icon: const Icon(Icons.check_circle),
                    label: const Text(
                      'ĐẶT HÀNG VÀ THANH TOÁN KHI NHẬN HÀNG (COD)',
                      style: TextStyle(fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
