import 'package:flutter/material.dart';
import '../../models/order_item_model.dart';
import '../../models/table_model.dart';
import '../../models/menu_item_model.dart';
import '../../models/order_model.dart';
import '../../services/table_service.dart';
import '../../services/menu_service.dart';
import '../../services/order_service.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final TableService _tableService = TableService();
  final MenuService _menuService = MenuService();
  final OrderService _orderService = OrderService();

  List<TableModel> _tables = [];
  List<MenuItemModel> _menuItems = [];
  int? _selectedTableId;
  Map<int, int> _cart = {}; // menuItemId -> quantity
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    final tablesResponse = await _tableService.getAllTables();
    final itemsResponse = await _menuService.getAllMenuItems();
    
    setState(() {
      _isLoading = false;
      if (tablesResponse['error'] == false && tablesResponse['data'] != null) {
        _tables = (tablesResponse['data'] as List)
            .map((json) => TableModel.fromJson(json))
            .toList();
      }
      if (itemsResponse['error'] == false && itemsResponse['data'] != null) {
        _menuItems = (itemsResponse['data'] as List)
            .map((json) => MenuItemModel.fromJson(json))
            .toList();
      }
    });
  }

  Future<void> _createOrder() async {
    if (_selectedTableId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('select a table')),
      );
      return;
    }

    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('add items to cart')),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Create order
    final orderResponse = await _orderService.createOrder(
      OrderModel(
        tableId: _selectedTableId!,
        orderStatus: 'pending',
        restaurantId: 0,
      ),
    );

    if (orderResponse['error'] == false && orderResponse['data'] != null) {
      final orderId = orderResponse['data']['OrderID'];

      // Add items to order
      for (var entry in _cart.entries) {
        await _orderService.addOrderItem(
          OrderItemModel(
            orderId: orderId,
            menuItemId: entry.key,
            quantity: entry.value,
          ),
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order created')),
        );
        Navigator.pop(context);
      }
    } else {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(orderResponse['message'] ?? 'Fail to create order'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Order'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: DropdownButtonFormField<int>(
                    value: _selectedTableId,
                    decoration: const InputDecoration(
                      labelText: 'Select Table*',
                      border: OutlineInputBorder(),
                    ),
                    items: _tables.map((table) {
                      return DropdownMenuItem(
                        value: table.tableId,
                        child: Text('Table ${table.tableNumber}'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedTableId = value);
                    },
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: _menuItems.length,
                    itemBuilder: (context, index) {
                      final item = _menuItems[index];
                      final quantity = _cart[item.itemId] ?? 0;
                      
                      return ListTile(
                        title: Text(item.itemName),
                        subtitle: Text('\$${item.itemPrice}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: quantity > 0
                                  ? () {
                                      setState(() {
                                        if (quantity == 1) {
                                          _cart.remove(item.itemId);
                                        } else {
                                          _cart[item.itemId!] = quantity - 1;
                                        }
                                      });
                                    }
                                  : null,
                            ),
                            Text('$quantity'),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () {
                                setState(() {
                                  _cart[item.itemId!] = quantity + 1;
                                });
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                if (_cart.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      border: Border(top: BorderSide(color: Colors.grey[300]!)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Total Items: ${_cart.values.reduce((a, b) => a + b)}',
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: _createOrder,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 48),
                          ),
                          child: const Text('Create Order'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
