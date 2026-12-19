import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  String _price(double value) => '${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'\\B(?=(\\d{3})+(?!\\d))'), (m) => '.')} đ';

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final added = cart.isInCart(product);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 62, height: 62, alignment: Alignment.center,
              decoration: BoxDecoration(color: Colors.deepPurple.withOpacity(0.08), borderRadius: BorderRadius.circular(14)),
              child: Text(product.emoji, style: const TextStyle(fontSize: 30)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(product.description, style: const TextStyle(color: Colors.black54, fontSize: 12)),
                const SizedBox(height: 6),
                Text(_price(product.price), style: const TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold)),
              ]),
            ),
            IconButton.filled(
              tooltip: added ? 'Xóa khỏi giỏ' : 'Thêm vào giỏ',
              onPressed: () {
                if (added) {
                  cart.removeProduct(product);
                } else {
                  cart.addProduct(product);
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(added ? 'Đã xóa ${product.name}' : 'Đã thêm ${product.name}')),
                );
              },
              icon: Icon(added ? Icons.check : Icons.add_shopping_cart),
            ),
          ],
        ),
      ),
    );
  }
}
