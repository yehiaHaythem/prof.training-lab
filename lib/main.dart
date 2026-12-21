import 'package:flutter/material.dart';

import 'models/cart.dart';
import 'models/shop.dart';
import 'screens/shell.dart';
import 'theme.dart';

void main() => runApp(const JerseyShopApp());

class JerseyShopApp extends StatefulWidget {
  const JerseyShopApp({super.key, this.liveClock = true});

  /// Whether the deal countdown on Home ticks. Tests turn it off.
  final bool liveClock;

  @override
  State<JerseyShopApp> createState() => _JerseyShopAppState();
}

class _JerseyShopAppState extends State<JerseyShopApp> {
  final _cart = Cart();
  final _wishlist = Wishlist();
  final _orders = OrderHistory();
  final _shell = ShellController();

  @override
  void dispose() {
    _cart.dispose();
    _wishlist.dispose();
    _orders.dispose();
    _shell.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ShopScope(
        cart: _cart,
        wishlist: _wishlist,
        orders: _orders,
        shell: _shell,
        liveClock: widget.liveClock,
        child: MaterialApp(
          title: 'Jersey Shop',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          home: const Shell(),
        ),
      );
}
