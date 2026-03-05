// lib/screens/admin/inventory_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/models/menu_item_model.dart';
import 'package:restaurant/providers/menu_provider.dart';
import 'package:restaurant/widgets/common/app_button.dart';
import 'package:restaurant/widgets/common/app_drawer.dart';
import 'package:restaurant/widgets/common/custom_textfield.dart';
import 'package:restaurant/core/utils/formatters.dart';
import 'dart:io';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({Key? key}) : super(key: key);

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<MenuProvider>(context, listen: false).loadMenuItems();
    });
  }

  void _showStockDialog(BuildContext context, MenuItemModel item) {
    final TextEditingController stockController = TextEditingController(
      text: item.stockQuantity.toString(),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Update Stock for ${item.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(
              controller: stockController,
              label: 'Stock Quantity',
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newStock = int.tryParse(stockController.text);
              if (newStock != null && newStock >= 0) {
                final menuProvider = Provider.of<MenuProvider>(context, listen: false);
                await menuProvider.updateStock(item.id!, newStock);
                if (context.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Stock updated for ${item.name}')),
                  );
                }
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuProvider = Provider.of<MenuProvider>(context);
    final items = menuProvider.menuItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory Management'),
      ),
      drawer: const AppDrawer(role: 'admin'),
      body: menuProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? const Center(child: Text('No menu items found'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (ctx, index) {
                    final item = items[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: item.imagePath != null && File(item.imagePath!).existsSync()
                            ? Image.file(
                                File(item.imagePath!),
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              )
                            : const Icon(Icons.fastfood, size: 40),
                        title: Text(item.name),
                        subtitle: Text(
                          'Price: ${Formatters.formatCurrency(item.price)} | Stock: ${item.stockQuantity}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showStockDialog(context, item),
                            ),
                            IconButton(
                              icon: Icon(
                                item.stockQuantity > 0 ? Icons.check_circle : Icons.warning,
                                color: item.stockQuantity > 0 ? Colors.green : Colors.orange,
                              ),
                              onPressed: null,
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