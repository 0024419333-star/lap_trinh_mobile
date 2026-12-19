import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  String _price(double value) => '${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'\\B(?=(\\d{3})+(?!\\d))'), (m) => '.')} đ';

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Giỏ hàng'), backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
      body: cart.products.isEmpty
          ? const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.remove_shopping_cart_outlined, size: 72, color: Colors.grey),
              SizedBox(height: 12),
              Text('Giỏ hàng đang trống', style: TextStyle(fontSize: 18, color: Colors.black54)),
              SizedBox(height: 6),
              Text('Quay lại trang chủ để thêm sản phẩm.'),
            ]))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: cart.products.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final product = cart.products[index];
                return Card(child: ListTile(
                  leading: Text(product.emoji, style: const TextStyle(fontSize: 30)),
                  title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(_price(product.price)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => cart.removeProduct(product),
                  ),
                ));
              },
            ),
      bottomNavigationBar: cart.products.isEmpty ? null : SafeArea(
        minimum: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Tổng cộng', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(_price(cart.totalPrice), style: const TextStyle(fontSize: 20, color: Colors.deepPurple, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: FilledButton.icon(
            onPressed: () {
              cart.clearCart();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa toàn bộ giỏ hàng')));
            },
            icon: const Icon(Icons.delete_sweep_outlined),
            label: const Text('Xóa toàn bộ giỏ hàng'),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
          )),
        ]),
      ),
    );
  }
}
