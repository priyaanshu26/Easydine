import 'package:flutter/material.dart';
import '../../models/table_model.dart';
import '../../services/table_service.dart';
import 'table_form_screen.dart';

class TablesScreen extends StatefulWidget {
  const TablesScreen({super.key});

  @override
  State<TablesScreen> createState() => _TablesScreenState();
}

class _TablesScreenState extends State<TablesScreen> {
  final TableService _tableService = TableService();
  List<TableModel> _tables = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadTables();
  }

  Future<void> _loadTables() async {
    setState(() => _isLoading = true);
    final response = await _tableService.getAllTables();
    setState(() {
      _isLoading = false;
      if (response['error'] == false && response['data'] != null) {
        _tables = (response['data'] as List)
            .map((json) => TableModel.fromJson(json))
            .toList();
      }
    });
  }

  Future<void> _deleteTable(int id) async {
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
      final response = await _tableService.deleteTable(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['error'] == false
                ? 'Table deleted'
                : response['message'] ?? 'Fail to delete table'),
          ),
        );
        if (response['error'] == false) {
          _loadTables();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tables'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TableFormScreen()),
          );
          _loadTables();
        },
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tables.isEmpty
              ? const Center(child: Text('No tables found'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _tables.length,
                  itemBuilder: (context, index) {
                    final table = _tables[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: table.tableStatus == 'free'
                              ? Colors.green
                              : Colors.red,
                          child: Text(
                            table.tableNumber,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text('Table ${table.tableNumber}'),
                        subtitle: Text(
                          'Capacity: ${table.tableCapacity ?? 'N/A'} | Status: ${table.tableStatus}',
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
                                    builder: (_) =>
                                        TableFormScreen(table: table),
                                  ),
                                );
                                _loadTables();
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => _deleteTable(table.tableId!),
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
