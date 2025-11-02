// lib/screens/admin_product_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';
import 'admin_edit_book_screen.dart';

class AdminProductScreen extends ConsumerWidget {
  const AdminProductScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booksAsyncValue = ref.watch(bookListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Sản Phẩm'),
        actions: [
          // Nút Thêm Sách Mới
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AdminEditBookScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: booksAsyncValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Lỗi: $err')),
        data: (books) {
          if (books.isEmpty) {
            return const Center(child: Text('Không có sách nào trong kho.'));
          }

          return ListView.builder(
            itemCount: books.length,
            itemBuilder: (context, index) {
              final book = books[index];
              return ListTile(
                title: Text(book.title),
                subtitle: Text(
                  'Tồn kho: ${book.stockCount} | Giá: ${book.price} USD',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    // Chuyển đến màn hình chỉnh sửa
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => AdminEditBookScreen(book: book),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
