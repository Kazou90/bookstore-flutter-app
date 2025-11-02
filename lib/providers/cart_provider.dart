// lib/providers/cart_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/book.dart';
import '../model/cart_item.dart';

// StateNotifier quản lý trạng thái giỏ hàng (một List<CartItem>)
class CartNotifier extends StateNotifier<List<CartItem>> {
  // Khởi tạo trạng thái ban đầu là một list rỗng
  CartNotifier() : super([]);

  // 1. Thêm sản phẩm vào giỏ hàng
  void addItem(Book book) {
    // Kiểm tra xem sách đã có trong giỏ hàng chưa
    CartItem? existingItem;

    // SỬA LỖI NULL SAFETY:
    // Sử dụng try-catch để bắt ngoại lệ nếu item không tồn tại
    try {
      existingItem = state.firstWhere(
        (item) => item.book.id == book.id,
        // Bỏ orElse: () => null! vì nó gây ra lỗi runtime
      );
    } catch (_) {
      // Nếu không tìm thấy, existingItem vẫn là null
      existingItem = null;
    }

    if (existingItem != null) {
      // Nếu đã có: Tăng số lượng
      existingItem.quantity++;
      // Cập nhật lại trạng thái (quan trọng: Riverpod cần một đối tượng List mới)
      // Chúng ta phải tạo List mới để báo hiệu trạng thái thay đổi, ngay cả khi chỉ có nội dung bên trong thay đổi
      state = [...state];
    } else {
      // Nếu chưa có: Thêm mặt hàng mới
      final newItem = CartItem(book: book, quantity: 1);
      // Tạo List mới với item mới
      state = [...state, newItem];
    }
  }

  // 2. Xóa một mặt hàng khỏi giỏ hàng
  void removeItem(String bookId) {
    // Phương pháp tạo List mới bằng cách lọc
    state = state.where((item) => item.book.id != bookId).toList();
  }

  // 3. Tăng/Giảm số lượng
  void updateQuantity(String bookId, int newQuantity) {
    if (newQuantity <= 0) {
      removeItem(bookId);
      return;
    }

    state = [
      for (final item in state)
        if (item.book.id == bookId)
          CartItem(
            book: item.book,
            quantity: newQuantity,
          ) // Thay đổi số lượng và tạo object mới
        else
          item,
    ];
  }

  // 4. Xóa toàn bộ giỏ hàng
  void clearCart() {
    state = [];
  }
}

// Provider chính để truy cập CartNotifier
final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

// Provider tính tổng giá trị giỏ hàng (ReadOnlyProvider)
final cartTotalProvider = Provider<double>((ref) {
  // Lắng nghe trạng thái giỏ hàng
  final cartItems = ref.watch(cartProvider);
  double total = 0.0;
  for (var item in cartItems) {
    total += item.totalPrice;
  }
  return total;
});

// Provider tính tổng số loại mặt hàng khác nhau (không phải tổng số lượng)
final cartItemCountProvider = Provider<int>((ref) {
  final cartItems = ref.watch(cartProvider);
  return cartItems.length;
});
