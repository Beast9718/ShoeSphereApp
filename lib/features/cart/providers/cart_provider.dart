import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../data/models/cart_item.dart';

class CartProvider with ChangeNotifier {
  final _storage = const FlutterSecureStorage();
  final String _cartKey = 'user_cart';

  List<CartItem> _items = [];

  List<CartItem> get items => _items;

  double get totalPrice {
    return _items.fold(0, (sum, item) => sum + (item.price * item.quantity));
  }

  int get totalItems {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  CartProvider() {
    _loadCart();
  }

  Future<void> _loadCart() async {
    try {
      final cartString = await _storage.read(key: _cartKey);
      if (cartString != null) {
        final List<dynamic> decoded = jsonDecode(cartString);
        _items = decoded.map((item) => CartItem.fromJson(item)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading cart: $e');
    }
  }

  Future<void> _saveCart() async {
    try {
      final String encoded = jsonEncode(_items.map((item) => item.toJson()).toList());
      await _storage.write(key: _cartKey, value: encoded);
    } catch (e) {
      debugPrint('Error saving cart: $e');
    }
  }

  void addToCart(CartItem newItem) {
    final existingIndex = _items.indexWhere((item) => item.shoeUid == newItem.shoeUid);
    if (existingIndex >= 0) {
      _items[existingIndex].quantity += newItem.quantity;
    } else {
      _items.add(newItem);
    }
    _saveCart();
    notifyListeners();
  }

  void updateQuantity(String shoeUid, int newQuantity) {
    final index = _items.indexWhere((item) => item.shoeUid == shoeUid);
    if (index >= 0) {
      if (newQuantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index].quantity = newQuantity;
      }
      _saveCart();
      notifyListeners();
    }
  }

  void removeFromCart(String shoeUid) {
    _items.removeWhere((item) => item.shoeUid == shoeUid);
    _saveCart();
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _saveCart();
    notifyListeners();
  }
}
