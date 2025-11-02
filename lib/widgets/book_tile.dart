// lib/widgets/book_tile.dart

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../model/book.dart';
import '../screens/book_detail_screen.dart'; // Import màn hình chi tiết

class BookTile extends StatelessWidget {
  final Book book;

  const BookTile({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => BookDetailScreen(book: book)),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Hình ảnh bìa sách
            ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: CachedNetworkImage(
                imageUrl: book.imageUrl,
                width: 80, // Chiều rộng cố định
                height: 120, // Chiều cao cố định
                fit: BoxFit.cover, // Đảm bảo ảnh bao phủ khung hình
                placeholder: (context, url) => Container(
                  width: 80,
                  height: 120,
                  color: Colors.grey.shade200,
                ),
                errorWidget: (context, url, error) =>
                    const Icon(Icons.book_outlined, size: 40),
              ),
            ),
            const SizedBox(width: 15),

            // 2. Thông tin và Giá
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tác giả: ${book.author}',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${book.price.toStringAsFixed(2)} USD',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 5),
                  // Nút nhỏ thêm nhanh vào giỏ hàng (Tùy chọn)
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
