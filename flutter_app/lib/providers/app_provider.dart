import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartItem {
  final String itemName;
  final String groupName;
  final double price;
  int qty;
  String remark;

  CartItem({
    required this.itemName,
    required this.groupName,
    required this.price,
    this.qty = 1,
    this.remark = '',
  });
}

class AppProvider extends ChangeNotifier {
  Map<String, dynamic>? user;
  String module = 'rest';
  String branch = 'MVInn Hotel';
  String companyName = 'MVInn Hotel';
  String companyAddress = '';
  final List<CartItem> cart = [];

  Future<void> setModule(String m) async {
    module = m;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_module', m);
    notifyListeners();
  }

  void setUser(Map<String, dynamic>? u) {
    user = u;
    notifyListeners();
  }

  void setBranch(String b, {String? address}) {
    branch = b;
    companyName = b;
    if (address != null) companyAddress = address;
    notifyListeners();
  }

  void addToCart(Map<String, dynamic> item) {
    final name = item['item_name']?.toString() ?? '';
    final group = (item['group'] ?? item['group_name'] ?? 'General').toString();
    final price = double.tryParse(item['item_price']?.toString() ?? '0') ?? 0;

    final idx = cart.indexWhere((c) => c.itemName == name);
    if (idx >= 0) {
      cart[idx].qty++;
    } else {
      cart.add(CartItem(itemName: name, groupName: group, price: price));
    }
    notifyListeners();
  }

  void updateQty(String itemName, int delta) {
    final idx = cart.indexWhere((c) => c.itemName == itemName);
    if (idx < 0) return;
    cart[idx].qty += delta;
    if (cart[idx].qty <= 0) cart.removeAt(idx);
    notifyListeners();
  }

  void updateRemark(String itemName, String remark) {
    final idx = cart.indexWhere((c) => c.itemName == itemName);
    if (idx >= 0) {
      cart[idx].remark = remark;
      notifyListeners();
    }
  }

  void clearCart() {
    cart.clear();
    notifyListeners();
  }

  int get cartCount => cart.fold(0, (s, c) => s + c.qty);
  double get cartTotal => cart.fold(0.0, (s, c) => s + (c.price * c.qty));

  Future<void> logout() async {
    user = null;
    cart.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('app_user');
    notifyListeners();
  }
}
