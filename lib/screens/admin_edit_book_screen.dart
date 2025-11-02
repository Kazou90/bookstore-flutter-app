// lib/screens/admin_edit_book_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart'; // <<< THÊM: Chọn ảnh
import 'package:cached_network_image/cached_network_image.dart'; // <<< THÊM: Hiển thị ảnh cũ
import 'package:flutter/foundation.dart'; // <<< THÊM: Cho Uint8List, kIsWeb

import '../model/book.dart';
import '../services/firestore_service.dart';
import '../providers/providers.dart';

class AdminEditBookScreen extends ConsumerStatefulWidget {
  final Book? book;
  const AdminEditBookScreen({super.key, this.book});

  @override
  ConsumerState<AdminEditBookScreen> createState() =>
      _AdminEditBookScreenState();
}

class _AdminEditBookScreenState extends ConsumerState<AdminEditBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _stockController = TextEditingController();

  bool _isLoading = false;

  Uint8List? _selectedImageBytes;
  String? _currentImageUrl;

  @override
  void initState() {
    super.initState();
    if (widget.book != null) {
      _titleController.text = widget.book!.title;
      _authorController.text = widget.book!.author;
      _descriptionController.text = widget.book!.description;
      _priceController.text = widget.book!.price.toString();
      _imageUrlController.text = widget.book!.imageUrl;
      _stockController.text = widget.book!.stockCount.toString();

      _currentImageUrl = widget.book!.imageUrl;
    }
  }

  // Hàm chọn ảnh
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _selectedImageBytes = bytes;
      });
    }
  }

  // HÀM SAVE BOOK (ĐÃ CẬP NHẬT LOGIC UPLOAD)
  Future<void> _saveBook() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final firestoreService = ref.read(firestoreServiceProvider);

    // Ưu tiên: 1. Ảnh upload mới, 2. URL nhập thủ công, 3. URL cũ
    String? finalImageUrl = _imageUrlController.text.isNotEmpty
        ? _imageUrlController.text
        : widget.book?.imageUrl;

    // 1. UPLOAD ẢNH MỚI (nếu Admin chọn file)
    if (_selectedImageBytes != null) {
      finalImageUrl = await firestoreService.uploadImage(
        _selectedImageBytes,
        // Nếu là sách cũ, đặt tên file theo ID sách để ghi đè (tối ưu)
        imagePath: widget.book != null ? 'books/${widget.book!.id}.jpg' : null,
      );
      if (finalImageUrl == null && mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Lỗi upload ảnh!')));
        return;
      }
    }

    final bookData = {
      'title': _titleController.text,
      'author': _authorController.text,
      'description': _descriptionController.text,
      'price': double.tryParse(_priceController.text) ?? 0.0,
      'imageUrl': finalImageUrl,
      'stockCount': int.tryParse(_stockController.text) ?? 0,
    };

    try {
      if (widget.book == null) {
        await firestoreService.addBook(bookData);
      } else {
        await firestoreService.updateBook(widget.book!.id, bookData);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.book == null ? 'Đã thêm sách mới!' : 'Đã cập nhật sách!',
            ),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi: ${e.toString()}')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book == null ? 'Thêm Sách Mới' : 'Chỉnh sửa Sách'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // 1. KHU VỰC CHỌN ẢNH VÀ HIỂN THỊ
              Container(
                height: 150,
                width: 150,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: InkWell(
                  onTap: _pickImage,
                  child: Center(
                    child: _selectedImageBytes != null
                        ? Image.memory(
                            _selectedImageBytes!,
                            fit: BoxFit.cover,
                            width: 150,
                            height: 150,
                          )
                        : _currentImageUrl != null &&
                              _currentImageUrl!.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: _currentImageUrl!,
                            fit: BoxFit.cover,
                            width: 150,
                            height: 150,
                            errorWidget: (c, u, e) =>
                                const Icon(Icons.broken_image, size: 40),
                          )
                        : const Icon(Icons.add_a_photo, size: 40),
                  ),
                ),
              ),
              TextButton(
                onPressed: _pickImage,
                child: Text(
                  _selectedImageBytes != null
                      ? 'Thay đổi Ảnh'
                      : 'Chọn Ảnh Bìa (Tùy chọn)',
                ),
              ),

              const SizedBox(height: 15),

              // Các TextFormField cho Title, Author, Description, Price, ImageUrl, Stock
              _buildTextField(_titleController, 'Tên Sách'),
              _buildTextField(_authorController, 'Tác Giả'),
              _buildTextField(_descriptionController, 'Mô Tả', maxLines: 3),
              _buildTextField(
                _priceController,
                'Giá (USD)',
                keyboardType: TextInputType.number,
              ),

              _buildTextField(
                _imageUrlController,
                'URL Ảnh Bìa (Dán link nếu không upload)',
              ),
              _buildTextField(
                _stockController,
                'Tồn Kho',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),

              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _saveBook,
                      child: Text(
                        widget.book == null ? 'THÊM SÁCH' : 'LƯU THAY ĐỔI',
                      ),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),

              if (widget.book != null)
                _buildDeleteButton(), // Nút xóa chỉ hiển thị khi chỉnh sửa
            ],
          ),
        ),
      ),
    );
  }

  // --- Hàm tiện ích _buildTextField và _buildDeleteButton ---
  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    // ... (code không thay đổi)
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (label != 'URL Ảnh Bìa (Dán link nếu không upload)' &&
              (value == null || value.isEmpty)) {
            return 'Vui lòng nhập $label';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDeleteButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 15.0),
      child: OutlinedButton.icon(
        icon: const Icon(Icons.delete_forever),
        label: const Text('XÓA SÁCH NÀY'),
        onPressed: _confirmDelete,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.red,
          side: const BorderSide(color: Colors.red),
          minimumSize: const Size(double.infinity, 50),
        ),
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text(
          'Bạn có chắc chắn muốn xóa sách "${widget.book!.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final firestoreService = ref.read(firestoreServiceProvider);
      try {
        await firestoreService.deleteBook(widget.book!.id);
        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã xóa sách thành công!')),
          );
        }
      } catch (e) {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Lỗi khi xóa: ${e.toString()}')),
          );
      }
    }
  }
}
