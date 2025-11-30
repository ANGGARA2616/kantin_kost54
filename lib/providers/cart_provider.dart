import 'package:flutter/material.dart';
import '../models/menu_model.dart';

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;
  
  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);
  
  double get totalPrice => _items.fold(0, (sum, item) => sum + (item.menu.price * item.quantity));

  void addToCart(Menu menu) {
    final index = _items.indexWhere((item) => item.menu.id == menu.id);
    
    if (index >= 0) {
      _items[index] = CartItem(
        menu: menu,
        quantity: _items[index].quantity + 1,
      );
    } else {
      _items.add(CartItem(menu: menu, quantity: 1));
    }
    notifyListeners();
  }

  void removeFromCart(String menuId) {
    _items.removeWhere((item) => item.menu.id == menuId);
    notifyListeners();
  }

  void updateQuantity(String menuId, int quantity) {
    if (quantity <= 0) {
      removeFromCart(menuId);
      return;
    }
    
    final index = _items.indexWhere((item) => item.menu.id == menuId);
    if (index >= 0) {
      _items[index] = CartItem(
        menu: _items[index].menu,
        quantity: quantity,
      );
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}

class CartItem {
  final Menu menu;
  final int quantity;

  CartItem({
    required this.menu,
    required this.quantity,
  });
}