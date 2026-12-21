import 'package:flutter/widgets.dart';

import 'cart.dart';
import 'jersey.dart';

/// Kits the shopper has hearted ("My squad").
class Wishlist extends ChangeNotifier {
  final List<String> _ids = [];

  List<String> get ids => List.unmodifiable(_ids);
  int get count => _ids.length;
  bool contains(Jersey j) => _ids.contains(j.id);

  void toggle(Jersey j) {
    if (!_ids.remove(j.id)) _ids.insert(0, j.id);
    notifyListeners();
  }

  void remove(Jersey j) {
    if (_ids.remove(j.id)) notifyListeners();
  }
}

class Order {
  const Order({
    required this.number,
    required this.totalCents,
    required this.itemCount,
    required this.firstKit,
  });

  final String number;
  final int totalCents;
  final int itemCount;
  final Jersey firstKit;
}

/// Orders placed in this session. Nothing is sent anywhere: checkout is a demo.
class OrderHistory extends ChangeNotifier {
  final List<Order> _orders = [];
  int _next = 26814;

  List<Order> get orders => List.unmodifiable(_orders);
  Order? get latest => _orders.isEmpty ? null : _orders.first;

  /// Season points: 10 per whole dollar spent.
  int get points => _orders.fold(0, (p, o) => p + o.totalCents ~/ 10);

  Order place(Cart cart) {
    final order = Order(
      number: '#JS-${_next++}',
      totalCents: cart.totalCents,
      itemCount: cart.itemCount,
      firstKit: cart.lines.first.jersey,
    );
    _orders.insert(0, order);
    notifyListeners();
    return order;
  }
}

enum AppTab { home, shop, wishlist, cart, profile }

/// Which bottom tab is showing, and the shop filter other screens can set.
class ShellController extends ChangeNotifier {
  AppTab _tab = AppTab.home;
  KitCategory? _category;
  String? _size;

  AppTab get tab => _tab;
  KitCategory? get shopCategory => _category;

  /// The size the shopper picked last, shown on the profile.
  String? get preferredSize => _size;

  void go(AppTab tab) {
    if (_tab == tab) return;
    _tab = tab;
    notifyListeners();
  }

  /// Opens the Shop tab filtered to [category] (null shows all kits).
  void openShop([KitCategory? category]) {
    _category = category;
    _tab = AppTab.shop;
    notifyListeners();
  }

  void setShopCategory(KitCategory? category) {
    _category = category;
    notifyListeners();
  }

  void rememberSize(String size) {
    _size = size;
    notifyListeners();
  }
}

/// Gives every screen the cart, wishlist, orders and tab state:
/// `ShopScope.of(context)`.
class ShopScope extends InheritedNotifier<Listenable> {
  ShopScope({
    super.key,
    required this.cart,
    required this.wishlist,
    required this.orders,
    required this.shell,
    this.liveClock = true,
    required super.child,
  }) : super(notifier: Listenable.merge([cart, wishlist, orders, shell]));

  final Cart cart;
  final Wishlist wishlist;
  final OrderHistory orders;
  final ShellController shell;

  /// Whether the deal countdown ticks. Tests turn it off.
  final bool liveClock;

  static ShopScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShopScope>()!;
}
