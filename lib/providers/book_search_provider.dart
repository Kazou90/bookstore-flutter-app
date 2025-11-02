// lib/providers/book_search_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/book.dart';
import 'providers.dart'; // Import bookListProvider

// 1. Lớp quản lý trạng thái phức tạp (search query và selected category)
class SearchState {
  final String query;
  final String selectedCategorySlug;

  SearchState({required this.query, required this.selectedCategorySlug});

  // Hàm copy để cập nhật state không thay đổi object cũ
  SearchState copyWith({String? query, String? selectedCategorySlug}) {
    return SearchState(
      query: query ?? this.query,
      selectedCategorySlug: selectedCategorySlug ?? this.selectedCategorySlug,
    );
  }
}

// 2. StateNotifier quản lý SearchState
class BookSearchNotifier extends StateNotifier<SearchState> {
  // Khởi tạo: Query rỗng, Category mặc định là 'all'
  BookSearchNotifier()
    : super(SearchState(query: '', selectedCategorySlug: 'all'));

  void setSearchQuery(String query) {
    state = state.copyWith(query: query.toLowerCase());
  }

  void setSelectedCategory(String slug) {
    // Khi chọn danh mục mới, chúng ta thường reset query
    state = state.copyWith(selectedCategorySlug: slug, query: '');
  }
}

// 3. Provider chính để truy cập và thay đổi trạng thái tìm kiếm
final bookSearchProvider =
    StateNotifierProvider<BookSearchNotifier, SearchState>((ref) {
      return BookSearchNotifier();
    });

// 4. Provider kết hợp: Lọc danh sách sách dựa trên cả từ khóa và danh mục
final filteredBookListProvider = Provider<List<Book>>((ref) {
  final books = ref.watch(bookListProvider).value ?? []; // Danh sách sách gốc
  final searchState = ref.watch(bookSearchProvider); // Đọc trạng thái phức tạp

  // Khai báo biến tiện ích
  final query = searchState.query;
  final selectedCategory = searchState.selectedCategorySlug;

  // Lọc kép
  return books.where((book) {
    // YÊU CẦU 1: Kiểm tra Danh mục
    // ĐÃ SỬA: Dùng book.categorySlug
    final categoryMatch =
        selectedCategory == 'all' ||
        (book.categorySlug ?? '').toLowerCase() ==
            selectedCategory.toLowerCase();

    // YÊU CẦU 2: Kiểm tra Từ khóa (Search Query)
    final queryMatch =
        query.isEmpty ||
        book.title.toLowerCase().contains(query) ||
        book.author.toLowerCase().contains(query);

    // Chỉ trả về sách thỏa mãn CẢ HAI điều kiện
    return categoryMatch && queryMatch;
  }).toList();
});
