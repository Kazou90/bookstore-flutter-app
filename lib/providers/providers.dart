// lib/providers/providers.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart'; // <<< THÊM IMPORT NÀY
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../model/book.dart';

// =======================================================
// 1. SERVICES PROVIDERS
// =======================================================

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

// =======================================================
// 2. STATE PROVIDERS (Quản lý trạng thái dữ liệu)
// =======================================================

// Provider theo dõi trạng thái đăng nhập (Đã sửa lỗi cú pháp User?)
final authStateProvider = StreamProvider<User?>((ref) {
  // <<< SỬA: Thêm <User?>
  return ref.watch(authServiceProvider).user;
});

// Provider để lấy UID của người dùng hiện tại
final userIdProvider = Provider<String?>((ref) {
  return ref.watch(authStateProvider).value?.uid;
});

// Provider lắng nghe hồ sơ người dùng
final userProfileProvider = StreamProvider<Map<String, dynamic>?>((ref) async* {
  final userId = ref.watch(userIdProvider);
  if (userId == null) {
    yield null;
    return;
  }
  yield* ref.watch(firestoreServiceProvider).getUserProfile(userId);
});

// Provider lắng nghe danh sách sách
final bookListProvider = StreamProvider<List<Book>>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getBooks();
});

// Provider lắng nghe lịch sử đơn hàng
final orderHistoryProvider = StreamProvider<List<Map<String, dynamic>>>((
  ref,
) async* {
  final userId = ref.watch(userIdProvider);
  if (userId == null) {
    yield [];
    return;
  }
  yield* ref.watch(firestoreServiceProvider).getOrderHistory(userId);
});

// Provider kiểm tra nếu người dùng là Admin
final isAdminProvider = Provider<bool>((ref) {
  final profile = ref.watch(userProfileProvider).value;
  return profile?['role'] == 'admin';
});

// Provider lắng nghe tất cả đơn hàng (Chỉ dành cho Admin)
final adminOrderListProvider = StreamProvider<List<Map<String, dynamic>>>((
  ref,
) async* {
  final isAdmin = ref.watch(isAdminProvider);
  if (!isAdmin) {
    yield [];
    return;
  }
  yield* ref.watch(firestoreServiceProvider).getAllOrders();
});

// <<< ĐÃ HOÀN TẤT: Provider lắng nghe danh sách danh mục (categories) >>>
final categoryListProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getCategories();
});
// <<< KẾT THÚC CẬP NHẬT >>>
