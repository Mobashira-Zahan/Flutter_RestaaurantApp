// lib/screens/admin/table_management.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/table_provider.dart';
import 'package:restaurant/models/table_model.dart';
import 'package:restaurant/widgets/common/app_button.dart';
import 'package:restaurant/widgets/common/custom_textfield.dart';
import 'package:restaurant/core/enums/table_status.dart';
import 'package:restaurant/core/utils/validators.dart';

class TableManagement extends StatefulWidget {
  const TableManagement({Key? key}) : super(key: key);

  @override
  State<TableManagement> createState() => _TableManagementState();
}

class _TableManagementState extends State<TableManagement> {
  final _formKey = GlobalKey<FormState>();
  final _numberController = TextEditingController();
  final _capacityController = TextEditingController();
  final _locationController = TextEditingController();
  TableModel? _editingTable;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<TableProvider>(context, listen: false).loadTables();
    });
  }

  @override
  void dispose() {
    _numberController.dispose();
    _capacityController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _editTable(TableModel table) {
    setState(() {
      _editingTable = table;
      _numberController.text = table.tableNumber;
      _capacityController.text = table.capacity.toString();
      _locationController.text = table.location ?? '';
    });
  }

  void _cancelEdit() {
    setState(() {
      _editingTable = null;
      _numberController.clear();
      _capacityController.clear();
      _locationController.clear();
    });
  }

  Future<void> _saveTable() async {
    if (!_formKey.currentState!.validate()) return;
    final tableProvider = Provider.of<TableProvider>(context, listen: false);
    final table = TableModel(
      id: _editingTable?.id,
      tableNumber: _numberController.text.trim(),
      capacity: int.parse(_capacityController.text.trim()),
      status: _editingTable?.status ?? TableStatus.available.name,
      location: _locationController.text.trim().isEmpty ? null : _locationController.text.trim(),
      createdAt: _editingTable?.createdAt ?? DateTime.now().toIso8601String(),
      updatedAt: _editingTable != null ? DateTime.now().toIso8601String() : null,
    );
    if (_editingTable == null) {
      await tableProvider.addTable(table);
    } else {
      await tableProvider.updateTable(table);
    }
    _cancelEdit();
  }

  @override
  Widget build(BuildContext context) {
    final tableProvider = Provider.of<TableProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Table Management'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  CustomTextField(
                    controller: _numberController,
                    label: 'Table Number',
                    validator: Validators.validateRequired,
                  ),
                  CustomTextField(
                    controller: _capacityController,
                    label: 'Capacity',
                    keyboardType: TextInputType.number,
                    validator: (val) => Validators.validatePositiveNumber(val, fieldName: 'Capacity'),
                  ),
                  CustomTextField(
                    controller: _locationController,
                    label: 'Location (optional)',
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          onPressed: _saveTable,
                          text: _editingTable == null ? 'Add Table' : 'Update Table',
                        ),
                      ),
                      if (_editingTable != null)
                        TextButton(
                          onPressed: _cancelEdit,
                          child: const Text('Cancel'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Divider(),
          Expanded(
            child: tableProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: tableProvider.tables.length,
                    itemBuilder: (ctx, index) {
                      final table = tableProvider.tables[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          title: Text('Table ${table.tableNumber} (Cap: ${table.capacity})'),
                          subtitle: Text('${table.location ?? ''} • ${table.status}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              DropdownButton<TableStatus>(
                                value: table.statusEnum,
                                items: TableStatus.values.map((status) {
                                  return DropdownMenuItem(
                                    value: status,
                                    child: Text(status.displayName),
                                  );
                                }).toList(),
                                onChanged: (newStatus) {
                                  if (newStatus != null) {
                                    tableProvider.updateTableStatus(table.id!, newStatus);
                                  }
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => _editTable(table),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () async {
                                  await tableProvider.deleteTable(table.id!);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}