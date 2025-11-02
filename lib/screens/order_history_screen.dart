// lib/screens/order_history_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';
import 'package:intl/intl.dart'; // Dùng cho định dạng ngày tháng

class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(orderHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Lịch Sử Đơn Hàng')),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Lỗi tải lịch sử đơn hàng: $e')),
        data: (orders) {
          if (orders.isEmpty) {
            return const Center(child: Text('Bạn chưa có đơn hàng nào.'));
          }

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              // Chuyển đổi Timestamp sang DateTime
              final date = (order['orderDate'] as dynamic).toDate();
              final total = order['totalAmount']?.toStringAsFixed(2) ?? '0.00';
              final status = order['status'] ?? 'Pending';

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ExpansionTile(
                  // Cho phép mở rộng để xem chi tiết các item
                  title: Text(
                    'Mã đơn hàng: #${index + 1}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Ngày: ${DateFormat('dd/MM/yyyy HH:mm').format(date)}',
                  ),
                  trailing: Chip(
                    label: Text(status),
                    backgroundColor:
                        status == 'Pending' || status == 'Processing'
                        ? Colors.orange.shade100
                        : Colors.green.shade100,
                  ),
                  children: [
                    // Hiển thị chi tiết các sản phẩm
                    ...(order['items'] as List<dynamic>).map(
                      (item) => ListTile(
                        dense: true,
                        title: Text('${item['title']}'),
                        trailing: Text(
                          '${item['quantity']} x ${item['price']} USD',
                        ),
                      ),
                    ),
                    ListTile(
                      title: const Text(
                        'Tổng thanh toán',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: Text(
                        '$total USD',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
