// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Import các file cần thiết:
import '../providers/providers.dart'; // categoryListProvider
import '../providers/cart_provider.dart';
import '../providers/book_search_provider.dart'; // bookSearchProvider, filteredBookListProvider

import 'profile_screen.dart';
import 'cart_screen.dart';
import '../widgets/book_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Lắng nghe trạng thái ASYNC của danh sách sách gốc (Dùng để hiển thị Loading/Error)
    final booksAsyncValue = ref.watch(bookListProvider);

    // Lắng nghe danh sách danh mục (đã được tạo ở Bước 14.2)
    final categoriesAsync = ref.watch(categoryListProvider);

    // Lắng nghe trạng thái tìm kiếm/lọc hiện tại
    final searchState = ref.watch(bookSearchProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kho Sách'),
        actions: [
          // Nút Giỏ hàng (OK)
          Consumer(
            builder: (context, ref, child) {
              final itemCount = ref.watch(cartItemCountProvider);
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const CartScreen(),
                        ),
                      );
                    },
                  ),
                  if (itemCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 14,
                          minHeight: 14,
                        ),
                        child: Text(
                          '$itemCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),

          // Nút Profile
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),

      // 2. BODY CHÍNH
      body: Column(
        children: [
          // 1. THANH TÌM KIẾM
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              onChanged: (query) {
                // SỬA LỖI: Gọi Provider mới
                ref.read(bookSearchProvider.notifier).setSearchQuery(query);
              },
              decoration: const InputDecoration(
                labelText: 'Tìm kiếm sách hoặc tác giả',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),

          // 2. DANH MỤC LỌC (CATEGORY CHIPS)
          categoriesAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, s) => const Text('Lỗi tải danh mục.'),
            data: (categories) {
              // Thêm danh mục 'Tất cả' vào đầu (đã được định nghĩa trong dữ liệu mẫu)
              final allCategories = [
                {'name': 'Tất cả', 'slug': 'all'},
                ...categories,
              ];

              return SizedBox(
                height: 50, // Chiều cao cố định cho thanh danh mục
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: allCategories.length,
                  itemBuilder: (context, index) {
                    final cat = allCategories[index];
                    final slug = cat['slug']!;
                    final isSelected = searchState.selectedCategorySlug == slug;

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5.0),
                      child: FilterChip(
                        label: Text(cat['name']!),
                        selected: isSelected,
                        onSelected: (_) {
                          // Đặt category mới và reset query
                          ref
                              .read(bookSearchProvider.notifier)
                              .setSelectedCategory(slug);
                        },
                        selectedColor: Colors.blue.shade100,
                        backgroundColor: Colors.grey.shade200,
                      ),
                    );
                  },
                ),
              );
            },
          ),

          // 3. DANH SÁCH SÁCH (Sử dụng Expanded)
          Expanded(
            child: booksAsyncValue.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Lỗi tải dữ liệu. Kiểm tra Security Rules Firebase: $err',
                  ),
                ),
              ),
              data: (_) {
                // Lắng nghe danh sách đã được lọc/tìm kiếm TỪ filteredBookListProvider
                final filteredBooks = ref.watch(filteredBookListProvider);

                if (filteredBooks.isEmpty) {
                  // Kiểm tra xem lỗi là do không có sách hay do không khớp tìm kiếm
                  final isSearching =
                      searchState.query.isNotEmpty ||
                      searchState.selectedCategorySlug != 'all';
                  return Center(
                    child: Text(
                      isSearching
                          ? 'Không tìm thấy kết quả phù hợp.'
                          : 'Kho sách rỗng.',
                    ),
                  );
                }

                // Hiển thị danh sách đã lọc
                return ListView.separated(
                  itemCount: filteredBooks.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, indent: 16, endIndent: 16),
                  itemBuilder: (context, index) {
                    final book = filteredBooks[index];
                    return BookTile(book: book);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
