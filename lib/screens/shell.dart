import 'package:flutter/material.dart';

import '../models/shop.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'shop_screen.dart';
import 'wishlist_screen.dart';

/// The five main tabs with the design's bottom navigation.
class Shell extends StatelessWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = ShopScope.of(context);
    final tab = scope.shell.tab;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: tab.index,
          children: const [
            HomeScreen(),
            ShopScreen(),
            WishlistScreen(),
            CartScreen(),
            ProfileScreen(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNav(
        active: tab,
        cartCount: scope.cart.itemCount,
        onSelect: scope.shell.go,
      ),
    );
  }
}

class BottomNav extends StatelessWidget {
  const BottomNav({
    super.key,
    required this.active,
    required this.cartCount,
    required this.onSelect,
  });

  final AppTab active;
  final int cartCount;
  final ValueChanged<AppTab> onSelect;

  static const _items = [
    (AppTab.home, 'Home', Icons.home_outlined, Icons.home_rounded),
    (AppTab.shop, 'Shop', Icons.grid_view_outlined, Icons.grid_view_rounded),
    (AppTab.wishlist, 'Wishlist', Icons.favorite_border, Icons.favorite),
    (AppTab.cart, 'Cart', Icons.shopping_bag_outlined, Icons.shopping_bag),
    (AppTab.profile, 'Profile', Icons.person_outline, Icons.person),
  ];

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: Pitch.bar,
          border: Border(top: BorderSide(color: Pitch.line)),
        ),
        child: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: Row(
                  children: [
                    for (final (tab, label, icon, activeIcon) in _items)
                      Expanded(
                        child: _NavItem(
                          label: label,
                          icon: tab == active ? activeIcon : icon,
                          active: tab == active,
                          badge: tab == AppTab.cart ? cartCount : 0,
                          onTap: () => onSelect(tab),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.active,
    required this.badge,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? Pitch.floodlight : Pitch.muted;
    return Semantics(
      button: true,
      selected: active,
      label: badge > 0 ? '$label, $badge items' : label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 48,
                    height: 30,
                    decoration: BoxDecoration(
                      color: active
                          ? Pitch.floodlight.withValues(alpha: .14)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(icon, size: 22, color: color),
                  ),
                  if (badge > 0)
                    Positioned(top: -4, right: 2, child: CountBadge(badge)),
                ],
              ),
              const SizedBox(height: 4),
              Text(label, style: body(12, color: color, weight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
