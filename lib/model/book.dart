// lib/model/book.dart

class Book {
  final String id;
  final String title;
  final String author;
  final double price;
  final String description;
  final String imageUrl;
  final int stockCount;
  final String? categorySlug; // <<< ĐÃ THÊM: Trường category slug (nullable)

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.price,
    required this.description,
    required this.imageUrl,
    required this.stockCount,
    this.categorySlug, // <<< ĐÃ CẬP NHẬT: Thêm vào constructor
  });

  // Factory constructor để chuyển đổi Firestore Map sang đối tượng Book
  factory Book.fromFirestore(Map<String, dynamic> data, String documentId) {
    return Book(
      id: documentId,
      title: data['title'] ?? 'N/A',
      author: data['author'] ?? 'Unknown Author',
      // Sử dụng 'as num' và toDouble() để đảm bảo xử lý được cả int và double từ Firestore
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      description: data['description'] ?? 'No description available.',
      imageUrl: data['imageUrl'] ?? 'https://via.placeholder.com/150',
      stockCount: (data['stockCount'] as int?) ?? 0,
      categorySlug:
          data['category_slug'] as String?, // <<< ĐÃ CẬP NHẬT: Đọc từ Firestore
    );
  }

  // Hàm toMap để chuyển đổi Book thành Map (khi tạo hoặc update sách)
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'price': price,
      'description': description,
      'imageUrl': imageUrl,
      'stockCount': stockCount,
      'category_slug': categorySlug, // <<< ĐÃ CẬP NHẬT: Thêm vào toMap
    };
  }
}
