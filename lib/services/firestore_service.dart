// lib/services/firestore_service.dart

import 'package:appbook/model/book.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_storage/firebase_storage.dart'; // <<< THÊM: Cho Storage

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage =
      FirebaseStorage.instance; // <<< KHỞI TẠO STORAGE

  // Lấy danh sách sách (Đã có)
  Stream<List<Book>> getBooks() {
    return _db.collection('books').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Book.fromFirestore(doc.data(), doc.id);
      }).toList();
    });
  }

  // Lấy thông tin hồ sơ người dùng (Đã có)
  Stream<Map<String, dynamic>?> getUserProfile(String userId) {
    return _db.collection('users').doc(userId).snapshots().map((snapshot) {
      return snapshot.data();
    });
  }

  // Lấy danh sách đơn hàng của người dùng hiện tại (Đã có)
  Stream<List<Map<String, dynamic>>> getOrderHistory(String userId) {
    return _db
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) => doc.data()).toList();
        });
  }

  // Cập nhật thông tin hồ sơ (Đã có)
  Future<void> updateShippingAddress(
    String userId,
    Map<String, dynamic> data,
  ) async {
    await _db
        .collection('users')
        .doc(userId)
        .set(data, SetOptions(merge: true));
  }

  // Hàm Đặt Hàng Đơn Giản (Đã có)
  Future<void> placeOrderSimple(Map<String, dynamic> orderData) async {
    await _db.collection('orders').add(orderData);
  }

  // Lấy TẤT CẢ đơn hàng (Pha 10 - Đã có)
  Stream<List<Map<String, dynamic>>> getAllOrders() {
    return _db
        .collection('orders')
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => {...doc.data(), 'id': doc.id})
              .toList();
        });
  }

  // Hàm cập nhật trạng thái đơn hàng (Pha 10 - Đã có)
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    await _db.collection('orders').doc(orderId).update({'status': newStatus});
  }

  // 1. Thêm sách mới (Đã có)
  Future<void> addBook(Map<String, dynamic> bookData) async {
    await _db.collection('books').add(bookData);
  }

  // 2. Cập nhật sách hiện có (Đã có)
  Future<void> updateBook(String bookId, Map<String, dynamic> bookData) async {
    await _db.collection('books').doc(bookId).update(bookData);
  }

  // 3. Xóa sách (Đã có)
  Future<void> deleteBook(String bookId) async {
    await _db.collection('books').doc(bookId).delete();
  }

  // <<<--- ĐÃ THÊM: HÀM UPLOAD ẢNH (PHA 11.2) ---

  // Hàm upload ảnh: Nhận bytes và trả về URL (Cross-Platform)
  Future<String?> uploadImage(
    Uint8List? imageBytes, {
    String? imagePath,
  }) async {
    if (imageBytes == null) return null;

    // Tạo đường dẫn dựa trên thời gian (hoặc ID sách nếu có)
    imagePath ??= 'books/${DateTime.now().millisecondsSinceEpoch}.jpg';

    try {
      final ref = _storage.ref().child(imagePath);

      // Sử dụng putData cho bytes (Hoạt động trên Web, Mobile, Desktop)
      final metadata = SettableMetadata(contentType: 'image/jpeg');
      UploadTask uploadTask = ref.putData(imageBytes, metadata);

      // Đợi upload hoàn tất
      final snapshot = await uploadTask.whenComplete(() => {});

      // Lấy URL công khai
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      debugPrint('Lỗi upload ảnh: $e');
      return null;
    }
  }

  Stream<List<Map<String, dynamic>>> getCategories() {
    return _db
        .collection('categories')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => {...doc.data(), 'id': doc.id})
              .toList(),
        );
  }
}

// Cần import foundation để debugPrint hoạt động mà không cần import material
// Đã có import 'package:flutter/foundation.dart'; ở trên
