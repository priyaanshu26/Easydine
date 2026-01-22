import 'package:flutter/material.dart';
import '../../models/menu_item_model.dart';
import '../../models/menu_category_model.dart';
import '../../services/menu_service.dart';

class MenuItemFormScreen extends StatefulWidget {
  final MenuItemModel? item;
  final List<MenuCategoryModel> categories;

  const MenuItemFormScreen({
    super.key,
    this.item,
    required this.categories,
  });

  @override
  State<MenuItemFormScreen> createState() => _MenuItemFormScreenState();
}

class _MenuItemFormScreenState extends State<MenuItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final MenuService _menuService = MenuService();
  
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _imageController;
  int? _selectedCategoryId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.item?.itemName ?? '',
    );
    _priceController = TextEditingController(
      text: widget.item?.itemPrice.toString() ?? '',
    );
    _imageController = TextEditingController(
      text: widget.item?.itemImagePath ?? '',
    );
    _selectedCategoryId = widget.item?.categoryId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  Future<void> _saveMenuItem() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedCategoryId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Select category')),
        );
        return;
      }

      setState(() => _isLoading = true);

      final item = MenuItemModel(
        itemId: widget.item?.itemId,
        itemName: _nameController.text,
        itemPrice: double.parse(_priceController.text),
        categoryId: _selectedCategoryId!,
        itemImagePath:
            _imageController.text.isEmpty ? null : _imageController.text,
        restaurantId: widget.item?.restaurantId ?? 0,
      );

      final response = widget.item == null
          ? await _menuService.createMenuItem(item)
          : await _menuService.updateMenuItem(widget.item!.itemId!, item);

      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['error'] == false
                ? 'Menu item saved'
                : response['message'] ?? 'Fail to save menu item'),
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
        title: Text(widget.item == null ? 'Add Menu Item' : 'Edit Menu Item'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Item Name*',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '  enter item name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Price*',
                border: OutlineInputBorder(),
                prefixText: '\$ ',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'enter price';
                }
                if (double.tryParse(value) == null) {
                  return 'enter a valid number';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              value: _selectedCategoryId,
              decoration: const InputDecoration(
                labelText: 'Category*',
                border: OutlineInputBorder(),
              ),
              items: widget.categories.map((category) {
                return DropdownMenuItem(
                  value: category.categoryId,
                  child: Text(category.categoryName),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedCategoryId = value);
              },
              validator: (value) {
                if (value == null) {
                  return 'selectcategory';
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
              onPressed: _isLoading ? null : _saveMenuItem,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Save Menu Item'),
            ),
          ],
        ),
      ),
    );
  }
}
