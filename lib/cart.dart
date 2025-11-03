import 'package:flutter/foundation.dart';

class CartItem {
  final String productId;
  final String name;
  final String? imageUrl;
  final int priceCents; // per unit
  int qty;

  CartItem({
    required this.productId,
    required this.name,
    required this.priceCents,
    required this.qty,
    this.imageUrl,
  });

  int get lineTotalCents => priceCents * qty;
}

class Cart extends ChangeNotifier {
  final Map<String, CartItem> _items = {}; // key = productId

  List<CartItem> get items => _items.values.toList();
  int get totalQty => _items.values.fold(0, (a, b) => a + b.qty);
  int get totalCents => _items.values.fold(0, (a, b) => a + b.lineTotalCents);

  void add({
    required String productId,
    required String name,
    required int priceCents,
    String? imageUrl,
    int qty = 1,
  }) {
    if (_items.containsKey(productId)) {
      _items[productId]!.qty += qty;
    } else {
      _items[productId] = CartItem(
        productId: productId,
        name: name,
        priceCents: priceCents,
        qty: qty,
        imageUrl: imageUrl,
      );
    }
    notifyListeners();
  }

  void inc(String id) {
    if (_items.containsKey(id)) {
      _items[id]!.qty++;
      notifyListeners();
    }
  }

  void dec(String id) {
    if (_items.containsKey(id)) {
      _items[id]!.qty--;
      if (_items[id]!.qty <= 0) _items.remove(id);
      notifyListeners();
    }
  }

  void remove(String id) {
    _items.remove(id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

// Global cart instance
final cart = Cart();
