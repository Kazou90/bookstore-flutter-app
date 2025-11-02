// lib/services/auth_service.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'firestore_service.dart'; // Import FirestoreService (để tạo hồ sơ)
import 'package:cloud_firestore/cloud_firestore.dart'; // Import cho FieldValue.serverTimestamp()
import 'package:flutter/foundation.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // Khởi tạo instance của FirestoreService
  final FirestoreService _firestoreService = FirestoreService();

  // Stream để theo dõi trạng thái người dùng (rất hữu ích cho AuthCheckScreen)
  Stream<User?> get user {
    return _auth.authStateChanges();
  }

  // 1. Đăng ký người dùng (ĐÃ CẬP NHẬT LOGIC TẠO HỒ SƠ)
  Future<User?> signUp(String email, String password) async {
    try {
      // 1. Xử lý xác thực Firebase Auth
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2. Xử lý tạo Document hồ sơ trên Firestore
      if (result.user != null) {
        // Gọi hàm Service để tạo Document user với UID trùng khớp
        await _firestoreService.updateShippingAddress(
          result.user!.uid, // UID là Document ID
          {
            'email': email,
            'createdAt': FieldValue.serverTimestamp(),
            'name': '', // Khởi tạo tên trống
            'address': '', // Khởi tạo địa chỉ trống
          },
        );
      }

      return result.user;
    } on FirebaseAuthException catch (e) {
      // Sử dụng debugPrint thay vì print để tuân thủ Dart Linting Rules
      debugPrint('Sign Up Error: ${e.message}');
      return null;
    }
  }

  // 2. Đăng nhập người dùng (Đã sửa lỗi print)
  Future<User?> signIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      debugPrint('Sign In Error: ${e.message}'); // Đã sửa lỗi print
      return null;
    }
  }

  // 3. Đăng xuất
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
