// lib/screens/user/menu_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/models/menu_item_model.dart';
import 'package:restaurant/providers/auth_provider.dart';
import 'package:restaurant/providers/menu_provider.dart';
import 'package:restaurant/providers/cart_provider.dart';
import 'package:restaurant/widgets/menu/category_card.dart';
import 'package:restaurant/widgets/menu/menu_item_card.dart';
import 'package:restaurant/models/cart_item_model.dart';
import 'package:restaurant/core/utils/formatters.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({Key? key}) : super(key: key);

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen>
    with SingleTickerProviderStateMixin {
  TabController? _tabController; // ✅ nullable করে দেওয়া
  int _selectedCategoryIndex = 0;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<MenuProvider>(context, listen: false).loadCategories();
      Provider.of<MenuProvider>(context, listen: false).loadMenuItems();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final categories = Provider.of<MenuProvider>(context).categories;
    if (categories.isNotEmpty && _tabController == null) {
      _tabController = TabController(length: categories.length, vsync: this);
      _tabController!.addListener(() {
        if (!_tabController!.indexIsChanging) {
          setState(() {
            _selectedCategoryIndex = _tabController!.index;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  void _showQuantityDialog(MenuItemModel item) {
    final TextEditingController qtyController = TextEditingController(
      text: '1',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add to Cart'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(item.name),
            Text(Formatters.formatCurrency(item.price)),
            const SizedBox(height: 16),
            TextField(
              controller: qtyController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantity',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final qty = int.tryParse(qtyController.text) ?? 1;
              if (qty > 0) {
                final cartProvider = Provider.of<CartProvider>(
                  context,
                  listen: false,
                );
                final userId = Provider.of<AuthProvider>(
                  context,
                  listen: false,
                ).currentUser!.id!;
                cartProvider.setUserId(userId);
                final cartItem = CartItemModel(
                  userId: userId,
                  menuItemId: item.id!,
                  quantity: qty,
                  addedAt: DateTime.now().toIso8601String(),
                );
                cartProvider.addToCart(cartItem);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${item.name} added to cart')),
                );
              }
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuProvider = Provider.of<MenuProvider>(context);
    final categories = menuProvider.categories;
    final allItems = menuProvider.menuItems;

    // Filter by category and search
    var filteredItems = allItems;
    if (categories.isNotEmpty && _selectedCategoryIndex < categories.length) {
      final catId = categories[_selectedCategoryIndex].id;
      filteredItems = allItems
          .where((item) => item.categoryId == catId)
          .toList();
    }
    if (_searchQuery.isNotEmpty) {
      filteredItems = filteredItems
          .where(
            (item) =>
                item.name.toLowerCase().contains(_searchQuery.toLowerCase()),
          )
          .toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search items...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
        ),
      ),
      body: menuProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Category tabs
                if (categories.isNotEmpty)
                  Container(
                    height: 50,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      itemBuilder: (ctx, index) {
                        final cat = categories[index];
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedCategoryIndex = index;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: _selectedCategoryIndex == index
                                  ? Theme.of(context).primaryColor
                                  : Colors.grey[200],
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              cat.name,
                              style: TextStyle(
                                color: _selectedCategoryIndex == index
                                    ? Colors.white
                                    : Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                Expanded(
                  child: filteredItems.isEmpty
                      ? const Center(child: Text('No items found'))
                      : GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.8,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                              ),
                          itemCount: filteredItems.length,
                          itemBuilder: (ctx, index) {
                            final item = filteredItems[index];
                            return MenuItemCard(
                              item: item,
                              onTap: () => _showQuantityDialog(item),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
