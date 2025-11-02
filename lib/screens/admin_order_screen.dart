// lib/screens/admin_order_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/providers.dart';
import '../services/firestore_service.dart';

class AdminOrderScreen extends ConsumerWidget {
  const AdminOrderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(adminOrderListProvider);
    final firestoreService = ref.read(firestoreServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý Đơn Hàng')),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Lỗi tải đơn hàng: $e')),
        data: (orders) {
          if (orders.isEmpty) {
            return const Center(child: Text('Không có đơn hàng nào.'));
          }

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final date = (order['orderDate'] as dynamic)?.toDate();
              final status = order['status'] ?? 'Pending';
              final orderId = order['id'] as String;

              return Card(
                margin: const EdgeInsets.all(8),
                child: ExpansionTile(
                  title: Text(
                    'Đơn hàng từ User ID: ${order['userId'].substring(0, 5)}...',
                  ),
                  subtitle: Text(
                    date != null
                        ? DateFormat('dd/MM/yyyy HH:mm').format(date)
                        : 'N/A',
                  ),
                  trailing: DropdownButton<String>(
                    value: status,
                    items: ['Pending', 'Processing', 'Shipped', 'Delivered']
                        .map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(
                              value,
                              style: TextStyle(color: _getStatusColor(value)),
                            ),
                          );
                        })
                        .toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        firestoreService.updateOrderStatus(orderId, newValue);
                      }
                    },
                  ),
                  children: [
                    // Hiển thị chi tiết các sản phẩm
                    ...(order['items'] as List<dynamic>).map(
                      (item) => ListTile(
                        title: Text('${item['title']} (x${item['quantity']})'),
                        subtitle: Text('Giá lúc đặt: ${item['price']} USD'),
                      ),
                    ),
                    ListTile(
                      title: const Text(
                        'Tổng cộng',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: Text(
                        '${order['totalAmount']?.toStringAsFixed(2) ?? '0.00'} USD',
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

Color _getStatusColor(String status) {
  switch (status) {
    case 'Delivered':
      return Colors.green;
    case 'Shipped':
      return Colors.blue;
    case 'Processing':
      return Colors.orange;
    case 'Pending':
      return Colors.red;
    default:
      return Colors.grey;
  }
}
