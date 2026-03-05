// lib/screens/user/cart_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/cart_provider.dart';
import 'package:restaurant/providers/order_provider.dart';
import 'package:restaurant/providers/auth_provider.dart';
import 'package:restaurant/models/order_model.dart';
import 'package:restaurant/models/order_item_model.dart';
import 'package:restaurant/core/constants/route_constants.dart';
import 'package:restaurant/core/enums/order_status.dart';
import 'package:restaurant/core/enums/payment_status.dart';
import 'package:restaurant/core/utils/formatters.dart';
import 'package:restaurant/widgets/cart/cart_item.dart';
import 'package:restaurant/widgets/common/app_button.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({Key? key}) : super(key: key);

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  String _specialInstructions = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final cartProvider = Provider.of<CartProvider>(context, listen: false);
      final userId = Provider.of<AuthProvider>(context, listen: false).currentUser?.id;
      if (userId != null) {
        cartProvider.setUserId(userId);
        cartProvider.loadCart();
      }
    });
  }

  Future<void> _placeOrder() async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    if (cartProvider.cartItems.isEmpty) return;

    final user = authProvider.currentUser!;
    final subtotal = cartProvider.subtotal;
    final tax = subtotal * 0.05; // 5% tax
    final deliveryCharge = subtotal > 500 ? 0.0 : 50.0;
    final grandTotal = subtotal + tax + deliveryCharge;

    // Create order
    final order = OrderModel(
      userId: user.id!,
      orderNumber: 'ORD${DateTime.now().millisecondsSinceEpoch}',
      totalAmount: subtotal,
      taxAmount: tax,
      deliveryCharge: deliveryCharge,
      discountAmount: 0,
      grandTotal: grandTotal,
      orderStatus: OrderStatus.pending.name,
      paymentStatus: PaymentStatus.pending.name,
      orderDate: DateTime.now().toIso8601String(),
      specialInstructions: _specialInstructions.isEmpty ? null : _specialInstructions,
      createdAt: DateTime.now().toIso8601String(),
    );

    // Create order items from cart
    final items = cartProvider.cartItems.map((cartItem) {
      final menuItem = cartProvider.getMenuItemForCartItem(cartItem);
      return OrderItemModel(
        orderId: 0, // will be set by repo
        menuItemId: cartItem.menuItemId,
        quantity: cartItem.quantity,
        pricePerUnit: menuItem?.price ?? 0,
        totalPrice: (menuItem?.price ?? 0) * cartItem.quantity,
        specialInstructions: cartItem.specialInstructions,
      );
    }).toList();

    final orderId = await orderProvider.placeOrder(order, items);
    if (orderId > 0) {
      await cartProvider.clearCart();
      if (mounted) {
        Navigator.pushNamed(
          context,
          RouteConstants.userPayment,
          arguments: orderId,
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to place order'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: cartProvider.cartItems.isEmpty
                ? null
                : () async {
                    await cartProvider.clearCart();
                  },
          ),
        ],
      ),
      body: cartProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : cartProvider.cartItems.isEmpty
              ? const Center(child: Text('Your cart is empty'))
              : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: cartProvider.cartItems.length,
                        itemBuilder: (ctx, index) {
                          final cartItem = cartProvider.cartItems[index];
                          final menuItem = cartProvider.getMenuItemForCartItem(cartItem);
                          return CartItemWidget(
                            cartItem: cartItem,
                            menuItem: menuItem,
                            onQuantityChanged: (newQty) {
                              if (newQty <= 0) {
                                cartProvider.removeFromCart(cartItem.id!);
                              } else {
                                cartItem.quantity = newQty;
                                cartProvider.updateCartItem(cartItem);
                              }
                            },
                            onRemove: () {
                              cartProvider.removeFromCart(cartItem.id!);
                            },
                          );
                        },
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.shade300,
                            blurRadius: 5,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          TextField(
                            decoration: const InputDecoration(
                              labelText: 'Special Instructions (optional)',
                              border: OutlineInputBorder(),
                            ),
                            maxLines: 2,
                            onChanged: (value) => _specialInstructions = value,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Subtotal:'),
                              Text(Formatters.formatCurrency(cartProvider.subtotal)),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Tax (5%):'),
                              Text(Formatters.formatCurrency(cartProvider.subtotal * 0.05)),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Delivery:'),
                              Text(cartProvider.subtotal > 500 ? 'Free' : Formatters.formatCurrency(50)),
                            ],
                          ),
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                              Text(
                                Formatters.formatCurrency(
                                  cartProvider.subtotal +
                                      (cartProvider.subtotal * 0.05) +
                                      (cartProvider.subtotal > 500 ? 0 : 50),
                                ),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          AppButton(
                            onPressed: _placeOrder,
                            text: 'Place Order',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}