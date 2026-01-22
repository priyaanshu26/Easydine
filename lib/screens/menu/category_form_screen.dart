import 'package:flutter/material.dart';
import '../../models/menu_category_model.dart';
import '../../services/menu_service.dart';

class CategoryFormScreen extends StatefulWidget {
  final MenuCategoryModel? category;

  const CategoryFormScreen({super.key, this.category});

  @override
  State<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends State<CategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final MenuService _menuService = MenuService();
  
  late TextEditingController _nameController;
  late TextEditingController _imageController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.category?.categoryName ?? '',
    );
    _imageController = TextEditingController(
      text: widget.category?.categoryImagePath ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  Future<void> _saveCategory() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final category = MenuCategoryModel(
        categoryId: widget.category?.categoryId,
        categoryName: _nameController.text,
        categoryImagePath: _imageController.text.isEmpty
            ? null
            : _imageController.text,
        restaurantId: widget.category?.restaurantId ?? 0,
      );

      final response = widget.category == null
          ? await _menuService.createCategory(category)
          : await _menuService.updateCategory(
              widget.category!.categoryId!, category);

      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['error'] == false
                ? 'Category saved'
                : response['message'] ?? 'Fail to save'),
          ),
        );
        if (response['error'] == false) {
          Navigator.pop(context);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.category == null ? 'Add Category' : 'Edit Category'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Category Name*',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'enter category name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _imageController,
              decoration: const InputDecoration(
                labelText: 'Image Path',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _saveCategory,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Save Category'),
            ),
          ],
        ),
      ),
    );
  }
}
