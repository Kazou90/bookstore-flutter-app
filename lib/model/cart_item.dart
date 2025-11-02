// lib/models/cart_item.dart

import 'book.dart';

class CartItem {
  final Book book;
  int quantity;

  CartItem({required this.book, required this.quantity});

  // Helper function để tính tổng giá trị của mặt hàng này
  double get totalPrice => book.price * quantity;
}
