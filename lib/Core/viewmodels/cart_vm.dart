// Core/viewmodels/cart_vm.dart
import 'package:flutter/material.dart';
import 'package:untitled/Core/models/product.dart';
//import 'package:untitled/Core/models/cart_item.dart';

import '../models/cart_items.dart';

class CartVM with ChangeNotifier {
  List<CartItem> _cartItems = [];

  List<CartItem> get cartItems => _cartItems;

  int get totalItems => _cartItems.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice => _cartItems.fold(0, (sum, item) => sum + item.totalPrice);


  void addToCart(Product product) {
    print("🛒 addToCart called for product: ${product.title}");

    final existingItemIndex = _cartItems.indexWhere((item) => item.product.id == product.id);

    if (existingItemIndex >= 0) {
      _cartItems[existingItemIndex].quantity++;
      print("🛒 Increased quantity to: ${_cartItems[existingItemIndex].quantity}");
    } else {
      _cartItems.add(CartItem(product: product));
      print("🛒 Added new product to cart");
    }

    print("🛒 Total items in cart: ${_cartItems.length}");
    print("🛒 Total quantity: $totalItems");

    notifyListeners();
    print("🛒 notifyListeners() called");
  }

  void removeFromCart(Product product) {
    _cartItems.removeWhere((item) => item.product.id == product.id);
    notifyListeners();
  }

  void updateQuantity(Product product, int newQuantity) {
    final existingItemIndex = _cartItems.indexWhere((item) => item.product.id == product.id);

    if (existingItemIndex >= 0) {
      if (newQuantity <= 0) {
        _cartItems.removeAt(existingItemIndex);
      } else {
        _cartItems[existingItemIndex].quantity = newQuantity;
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  bool isProductInCart(Product product) {
    return _cartItems.any((item) => item.product.id == product.id);
  }

  int getProductQuantity(Product product) {
    final item = _cartItems.firstWhere((item) => item.product.id == product.id, orElse: () => CartItem(product: Product(id: -1, title: '', price: 0.0, description: '', thumbnail: '')));
    return item.quantity;
  }
}