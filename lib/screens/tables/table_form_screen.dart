import 'package:flutter/material.dart';
import '../../models/table_model.dart';
import '../../services/table_service.dart';

class TableFormScreen extends StatefulWidget {
  final TableModel? table;

  const TableFormScreen({super.key, this.table});

  @override
  State<TableFormScreen> createState() => _TableFormScreenState();
}

class _TableFormScreenState extends State<TableFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final TableService _tableService = TableService();
  
  late TextEditingController _numberController;
  late TextEditingController _capacityController;
  String _selectedStatus = 'free';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _numberController = TextEditingController(
      text: widget.table?.tableNumber ?? '',
    );
    _capacityController = TextEditingController(
      text: widget.table?.tableCapacity?.toString() ?? '',
    );
    _selectedStatus = widget.table?.tableStatus ?? 'free';
  }

  @override
  void dispose() {
    _numberController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  Future<void> _saveTable() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final table = TableModel(
        tableId: widget.table?.tableId,
        tableNumber: _numberController.text,
        tableCapacity: int.tryParse(_capacityController.text),
        tableStatus: _selectedStatus,
        restaurantId: widget.table?.restaurantId ?? 0,
      );

      final response = widget.table == null
          ? await _tableService.createTable(table)
          : await _tableService.updateTable(widget.table!.tableId!, table);

      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['error'] == false
                ? 'Table saved'
                : response['message'] ?? 'Fail to save table'),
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
        title: Text(widget.table == null ? 'Add Table' : 'Edit Table'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _numberController,
              decoration: const InputDecoration(
                labelText: 'Table Number',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'enter table number';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _capacityController,
              decoration: const InputDecoration(
                labelText: 'Capacity',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'free', child: Text('Free')),
                DropdownMenuItem(value: 'occupied', child: Text('Occupied')),
              ],
              onChanged: (value) {
                setState(() => _selectedStatus = value!);
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _saveTable,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Save Table'),
            ),
          ],
        ),
      ),
    );
  }
}
