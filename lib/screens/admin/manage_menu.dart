// lib/screens/admin/manage_menu.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/menu_provider.dart';
import 'package:restaurant/models/category_model.dart';
import 'package:restaurant/models/menu_item_model.dart';
import 'package:restaurant/widgets/common/app_button.dart';
import 'package:restaurant/widgets/common/custom_textfield.dart';
import 'package:restaurant/core/utils/validators.dart';

class ManageMenu extends StatefulWidget {
  const ManageMenu({Key? key}) : super(key: key);

  @override
  State<ManageMenu> createState() => _ManageMenuState();
}

class _ManageMenuState extends State<ManageMenu>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(() {
      Provider.of<MenuProvider>(context, listen: false).loadCategories();
      Provider.of<MenuProvider>(context, listen: false).loadMenuItems();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Menu'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Categories'),
            Tab(text: 'Menu Items'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [CategoriesTab(), MenuItemsTab()],
      ),
    );
  }
}

// ---------- Categories Tab (unchanged) ----------
class CategoriesTab extends StatefulWidget {
  const CategoriesTab({Key? key}) : super(key: key);

  @override
  State<CategoriesTab> createState() => _CategoriesTabState();
}

class _CategoriesTabState extends State<CategoriesTab> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  CategoryModel? _editingCategory;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _editCategory(CategoryModel category) {
    setState(() {
      _editingCategory = category;
      _nameController.text = category.name;
      _descController.text = category.description ?? '';
    });
  }

  void _cancelEdit() {
    setState(() {
      _editingCategory = null;
      _nameController.clear();
      _descController.clear();
    });
  }

  Future<void> _saveCategory() async {
    if (!_formKey.currentState!.validate()) return;
    final menuProvider = Provider.of<MenuProvider>(context, listen: false);
    if (_editingCategory == null) {
      final category = CategoryModel(
        name: _nameController.text.trim(),
        description: _descController.text.trim().isEmpty
            ? null
            : _descController.text.trim(),
        createdAt: DateTime.now().toIso8601String(),
      );
      await menuProvider.addCategory(category);
    } else {
      final updated = CategoryModel(
        id: _editingCategory!.id,
        name: _nameController.text.trim(),
        description: _descController.text.trim().isEmpty
            ? null
            : _descController.text.trim(),
        createdAt: _editingCategory!.createdAt,
        updatedAt: DateTime.now().toIso8601String(),
      );
      await menuProvider.updateCategory(updated);
    }
    _cancelEdit();
  }

  @override
  Widget build(BuildContext context) {
    final menuProvider = Provider.of<MenuProvider>(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                CustomTextField(
                  controller: _nameController,
                  label: 'Category Name',
                  validator: Validators.validateRequired,
                ),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _descController,
                  label: 'Description (optional)',
                  maxLines: 2,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        onPressed: _saveCategory,
                        text: _editingCategory == null
                            ? 'Add Category'
                            : 'Update Category',
                      ),
                    ),
                    if (_editingCategory != null)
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
          child: menuProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: menuProvider.categories.length,
                  itemBuilder: (ctx, index) {
                    final cat = menuProvider.categories[index];
                    return ListTile(
                      title: Text(cat.name),
                      subtitle: cat.description != null
                          ? Text(cat.description!)
                          : null,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _editCategory(cat),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              await menuProvider.deleteCategory(cat.id!);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ---------- Menu Items Tab (with multi‑image from assets) ----------
class MenuItemsTab extends StatefulWidget {
  const MenuItemsTab({Key? key}) : super(key: key);

  @override
  State<MenuItemsTab> createState() => _MenuItemsTabState();
}

class _MenuItemsTabState extends State<MenuItemsTab> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _assetPathController =
      TextEditingController(); // for entering asset path
  int? _selectedCategoryId;
  MenuItemModel? _editingItem;
  bool _isAvailable = true;

  // List of asset paths (e.g., "assets/images/burger.png")
  List<String> _assetPaths = [];

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _assetPathController.dispose();
    super.dispose();
  }

  void _editItem(MenuItemModel item) {
    List<String> paths = [];
    if (item.imagePath != null && item.imagePath!.isNotEmpty) {
      try {
        paths = List<String>.from(jsonDecode(item.imagePath!));
      } catch (e) {
        debugPrint('Error parsing image paths: $e');
      }
    }
    setState(() {
      _editingItem = item;
      _nameController.text = item.name;
      _descController.text = item.description ?? '';
      _priceController.text = item.price.toString();
      _selectedCategoryId = item.categoryId;
      _isAvailable = item.available;
      _assetPaths = paths;
    });
  }

  void _cancelEdit() {
    setState(() {
      _editingItem = null;
      _nameController.clear();
      _descController.clear();
      _priceController.clear();
      _assetPathController.clear();
      _selectedCategoryId = null;
      _isAvailable = true;
      _assetPaths.clear();
    });
  }

  void _addAssetPath() {
    final path = _assetPathController.text.trim();
    if (path.isNotEmpty) {
      setState(() {
        _assetPaths.add(path);
        _assetPathController.clear();
      });
    }
  }

  void _removeAssetPath(int index) {
    setState(() {
      _assetPaths.removeAt(index);
    });
  }

  Future<void> _saveItem() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a category')));
      return;
    }
    final menuProvider = Provider.of<MenuProvider>(context, listen: false);
    final price = double.parse(_priceController.text.trim());

    // Convert list of asset paths to JSON string
    String? imagePathsJson = _assetPaths.isEmpty
        ? null
        : jsonEncode(_assetPaths);

    if (_editingItem == null) {
      final item = MenuItemModel(
        categoryId: _selectedCategoryId!,
        name: _nameController.text.trim(),
        description: _descController.text.trim().isEmpty
            ? null
            : _descController.text.trim(),
        price: price,
        imagePath: imagePathsJson,
        isAvailable: _isAvailable ? 1 : 0,
        stockQuantity: 0,
        createdAt: DateTime.now().toIso8601String(),
      );
      await menuProvider.addMenuItem(item);
    } else {
      final updated = MenuItemModel(
        id: _editingItem!.id,
        categoryId: _selectedCategoryId!,
        name: _nameController.text.trim(),
        description: _descController.text.trim().isEmpty
            ? null
            : _descController.text.trim(),
        price: price,
        imagePath: imagePathsJson,
        isAvailable: _isAvailable ? 1 : 0,
        stockQuantity: _editingItem!.stockQuantity,
        createdAt: _editingItem!.createdAt,
        updatedAt: DateTime.now().toIso8601String(),
      );
      await menuProvider.updateMenuItem(updated);
    }
    _cancelEdit();
  }

  @override
  Widget build(BuildContext context) {
    final menuProvider = Provider.of<MenuProvider>(context);
    final categories = menuProvider.categories;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  DropdownButtonFormField<int>(
                    value: _selectedCategoryId,
                    items: categories.map((cat) {
                      return DropdownMenuItem<int>(
                        value: cat.id,
                        child: Text(cat.name),
                      );
                    }).toList(),
                    onChanged: (val) =>
                        setState(() => _selectedCategoryId = val),
                    decoration: const InputDecoration(labelText: 'Category'),
                    validator: (val) => val == null ? 'Select category' : null,
                  ),
                  CustomTextField(
                    controller: _nameController,
                    label: 'Item Name',
                    validator: Validators.validateRequired,
                  ),
                  CustomTextField(
                    controller: _descController,
                    label: 'Description (optional)',
                    maxLines: 2,
                  ),
                  CustomTextField(
                    controller: _priceController,
                    label: 'Price',
                    keyboardType: TextInputType.number,
                    validator: (val) => Validators.validatePositiveNumber(
                      val,
                      fieldName: 'Price',
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(child: Text('Available')),
                      Switch(
                        value: _isAvailable,
                        onChanged: (val) => setState(() => _isAvailable = val),
                      ),
                    ],
                  ),

                  // Asset images section
                  const SizedBox(height: 16),
                  const Text(
                    'Images from assets',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _assetPathController,
                          label: 'Asset path (e.g., assets/images/... )',
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _addAssetPath,
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // List of asset paths with preview and remove option
                  if (_assetPaths.isNotEmpty)
                    Column(
                      children: [
                        const Text(
                          'Selected images:',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          height: 100,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _assetPaths.length,
                            itemBuilder: (ctx, index) {
                              final path = _assetPaths[index];
                              return Stack(
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(right: 8),
                                    width: 100,
                                    height: 100,
                                    child: Image.asset(
                                      path,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              Container(
                                                color: Colors.grey[300],
                                                child: const Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Icon(
                                                      Icons.broken_image,
                                                      color: Colors.grey,
                                                    ),
                                                    Text(
                                                      'Invalid path',
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: GestureDetector(
                                      onTap: () => _removeAssetPath(index),
                                      child: Container(
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          onPressed: _saveItem,
                          text: _editingItem == null
                              ? 'Add Item'
                              : 'Update Item',
                        ),
                      ),
                      if (_editingItem != null)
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
        ),
        const Divider(),
        Expanded(
          child: menuProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: menuProvider.menuItems.length,
                  itemBuilder: (ctx, index) {
                    final item = menuProvider.menuItems[index];
                    final category = categories.firstWhere(
                      (c) => c.id == item.categoryId,
                      orElse: () =>
                          CategoryModel(name: 'Unknown', createdAt: ''),
                    );
                    List<String> imagePaths = [];
                    if (item.imagePath != null && item.imagePath!.isNotEmpty) {
                      try {
                        imagePaths = List<String>.from(
                          jsonDecode(item.imagePath!),
                        );
                      } catch (e) {}
                    }

                    // 🔥 Multi-image horizontal scroll preview
                    return ListTile(
                      leading: imagePaths.isNotEmpty
                          ? SizedBox(
                              width: 60,
                              height: 50,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: imagePaths.length,
                                itemBuilder: (context, imgIndex) {
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 4),
                                    child: Image.asset(
                                      imagePaths[imgIndex],
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Icon(Icons.fastfood),
                                    ),
                                  );
                                },
                              ),
                            )
                          : const Icon(Icons.fastfood),
                      title: Text(item.name),
                      subtitle: Text('${category.name} - ${item.price}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _editItem(item),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              await menuProvider.deleteMenuItem(item.id!);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
