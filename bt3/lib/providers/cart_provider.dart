import 'package:flutter/foundation.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final List<Product> _products = [];

  final List<Product> availableProducts = const [
    Product(id: 1, name: 'Tai nghe Bluetooth', description: 'Tai nghe không dây, kết nối tiện lợi.', price: 450000, emoji: '🎧'),
    Product(id: 2, name: 'Bàn phím cơ', description: 'Phù hợp học tập và làm việc.', price: 790000, emoji: '⌨️'),
    Product(id: 3, name: 'Chuột không dây', description: 'Thiết kế nhỏ gọn, dễ sử dụng.', price: 250000, emoji: '🖱️'),
    Product(id: 4, name: 'Loa mini', description: 'Loa nhỏ gọn dùng cho bàn học.', price: 520000, emoji: '🔊'),
  ];

  List<Product> get products => List.unmodifiable(_products);
  int get itemCount => _products.length;
  double get totalPrice => _products.fold(0, (sum, item) => sum + item.price);
  bool isInCart(Product product) => _products.any((item) => item.id == product.id);

  void addProduct(Product product) {
    if (isInCart(product)) return;
    _products.add(product);
    notifyListeners();
  }

  void removeProduct(Product product) {
    _products.removeWhere((item) => item.id == product.id);
    notifyListeners();
  }

  void clearCart() {
    _products.clear();
    notifyListeners();
  }
}
