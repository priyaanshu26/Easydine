import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/order_model.dart';
import '../../models/order_item_model.dart';
import '../../services/order_service.dart';

class OrderDetailsScreen extends StatefulWidget {
  final int orderId;

  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  final OrderService _orderService = OrderService();
  OrderModel? _order;
  List<OrderItemModel> _orderItems = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadOrderDetails();
  }

  Future<void> _loadOrderDetails() async {
    setState(() => _isLoading = true);
    
    final orderResponse = await _orderService.getOrderById(widget.orderId);
    final itemsResponse = await _orderService.getOrderItems(widget.orderId);
    
    setState(() {
      _isLoading = false;
      if (orderResponse['error'] == false && orderResponse['data'] != null) {
        _order = OrderModel.fromJson(orderResponse['data']);
      }
      if (itemsResponse['error'] == false && itemsResponse['data'] != null) {
        _orderItems = (itemsResponse['data'] as List)
            .map((json) => OrderItemModel.fromJson(json))
            .toList();
      }
    });
  }

  Future<void> _updateOrderStatus(String newStatus) async {
    if (_order == null) return;

    final response = await _orderService.updateOrder(
      widget.orderId,
      OrderModel(
        tableId: _order!.tableId,
        orderStatus: newStatus,
        restaurantId: _order!.restaurantId,
      ),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['error'] == false
              ? 'Order status updated'
              : response['message'] ?? 'Fail to update status'),
        ),
      );
      if (response['error'] == false) {
        _loadOrderDetails();
      }
    }
  }

  Future<void> _deleteOrder() async {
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
      final response = await _orderService.deleteOrder(widget.orderId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['error'] == false
                ? 'Order deleted'
                : response['message'] ?? 'Fail to delete order'),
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
    final currencyFormat = NumberFormat.currency(symbol: '\$');

    return Scaffold(
      appBar: AppBar(
        title: Text('Order #${widget.orderId}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _deleteOrder,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _order == null
              ? const Center(child: Text('Order not found'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Order Information',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            Text('Table: ${_order!.tableId}'),
                            Text('Status: ${_order!.orderStatus}'),
                            Text('Total: ${currencyFormat.format(_order!.totalAmount ?? 0)}'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Order Items',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    ..._orderItems.map((item) => Card(
                          child: ListTile(
                            title: Text(item.menuItemName ?? 'Item #${item.menuItemId}'),
                            subtitle: Text('Quantity: ${item.quantity}'),
                            trailing: Text(
                              currencyFormat.format(item.subTotal ?? 0),
                            ),
                          ),
                        )),
                    const SizedBox(height: 16),
                    Text(
                      'Update Status',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ElevatedButton(
                          onPressed: _order!.orderStatus != 'pending'
                              ? null
                              : () => _updateOrderStatus('preparing'),
                          child: const Text('Mark Preparing'),
                        ),
                        ElevatedButton(
                          onPressed: _order!.orderStatus != 'preparing'
                              ? null
                              : () => _updateOrderStatus('served'),
                          child: const Text('Mark Served'),
                        ),
                        ElevatedButton(
                          onPressed: _order!.orderStatus != 'served'
                              ? null
                              : () => _updateOrderStatus('paid'),
                          child: const Text('Mark Paid'),
                        ),
                      ],
                    ),
                  ],
                ),
    );
  }
}
