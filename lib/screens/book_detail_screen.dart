// lib/screens/book_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../model/book.dart';
import '../providers/cart_provider.dart';

class BookDetailScreen extends ConsumerWidget {
  final Book book;
  const BookDetailScreen({super.key, required this.book});

  // Hàm xử lý logic Thêm vào Giỏ hàng
  void _addToCart(BuildContext context, WidgetRef ref) {
    // Đọc CartNotifier (không watch)
    ref.read(cartProvider.notifier).addItem(book);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${book.title} đã được thêm vào giỏ hàng!')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(book.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ảnh bìa sách
            Center(
              child: CachedNetworkImage(
                imageUrl: book.imageUrl,
                height: 300,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 20),

            // Tên sách và Tác giả
            Text(
              book.title,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              'Tác giả: ${book.author}',
              style: const TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 15),

            // Giá tiền
            Text(
              '${book.price} USD',
              style: const TextStyle(
                fontSize: 30,
                color: Colors.green,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 20),

            // Mô tả
            const Text(
              'Mô tả:',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(book.description),
            const SizedBox(height: 30),

            // Nút Thêm vào Giỏ hàng
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: book.stockCount > 0
                    ? () => _addToCart(context, ref)
                    : null, // Vô hiệu hóa nếu hết hàng
                icon: const Icon(Icons.shopping_cart),
                label: Text(
                  book.stockCount > 0 ? 'THÊM VÀO GIỎ HÀNG' : 'HẾT HÀNG',
                  style: const TextStyle(fontSize: 18),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
