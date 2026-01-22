import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/menu_item_model.dart';
import '../../models/menu_category_model.dart';
import '../../services/menu_service.dart';
import 'menu_item_form_screen.dart';

class MenuItemsScreen extends StatefulWidget {
  const MenuItemsScreen({super.key});

  @override
  State<MenuItemsScreen> createState() => _MenuItemsScreenState();
}

class _MenuItemsScreenState extends State<MenuItemsScreen> {
  final MenuService _menuService = MenuService();
  List<MenuItemModel> _menuItems = [];
  List<MenuCategoryModel> _categories = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    final itemsResponse = await _menuService.getAllMenuItems();
    final categoriesResponse = await _menuService.getAllCategories();
    
    setState(() {
      _isLoading = false;
      if (itemsResponse['error'] == false && itemsResponse['data'] != null) {
        _menuItems = (itemsResponse['data'] as List)
            .map((json) => MenuItemModel.fromJson(json))
            .toList();
      }
      if (categoriesResponse['error'] == false &&
          categoriesResponse['data'] != null) {
        _categories = (categoriesResponse['data'] as List)
            .map((json) => MenuCategoryModel.fromJson(json))
            .toList();
      }
    });
  }

  Future<void> _deleteMenuItem(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final response = await _menuService.deleteMenuItem(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['error'] == false
                ? 'Item delete'
                : response['message'] ?? 'fail to delete item'),
          ),
        );
        if (response['error'] == false) {
          _loadData();
        }
      }
    }
  }

  String _getCategoryName(int categoryId) {
    final category = _categories.firstWhere(
      (c) => c.categoryId == categoryId,
      orElse: () => MenuCategoryModel(
        categoryName: 'Unknown',
        restaurantId: 0,
      ),
    );
    return category.categoryName;
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '\$');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Items'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MenuItemFormScreen(categories: _categories),
            ),
          );
          _loadData();
        },
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _menuItems.isEmpty
              ? const Center(child: Text('No menu items found'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _menuItems.length,
                  itemBuilder: (context, index) {
                    final item = _menuItems[index];
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.restaurant_menu),
                        ),
                        title: Text(item.itemName),
                        subtitle: Text(
                          '${_getCategoryName(item.categoryId)} | ${currencyFormat.format(item.itemPrice)}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MenuItemFormScreen(
                                      item: item,
                                      categories: _categories,
                                    ),
                                  ),
                                );
                                _loadData();
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => _deleteMenuItem(item.itemId!),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
