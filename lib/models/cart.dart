import 'package:flutter/foundation.dart';

import 'jersey.dart';

/// Name and number printed on the back of a shirt.
@immutable
class ShirtPrint {
  const ShirtPrint(this.name, this.number);

  final String name;
  final String number;

  String get label => '$name $number'.trim();

  @override
  bool operator ==(Object other) =>
      other is ShirtPrint && other.name == name && other.number == number;

  @override
  int get hashCode => Object.hash(name, number);
}

class CartLine {
  const CartLine(this.jersey, this.size, this.quantity, [this.print]);

  final Jersey jersey;
  final String size;
  final int quantity;
  final ShirtPrint? print;

  int get unitCents => jersey.priceCents + (print == null ? 0 : printCents);
  int get totalCents => unitCents * quantity;
  String get key => Cart.keyFor(jersey, size, print);
}

class Cart extends ChangeNotifier {
  static const maxPerLine = 9;
  static const deliveryCents = 499;
  static const freeDeliveryFromCents = 15000;

  /// Promo codes and their percentage off the subtotal.
  static const promos = {'KICKOFF10': 10};

  final Map<String, CartLine> _lines = {};
  String? _promo;

  List<CartLine> get lines => List.unmodifiable(_lines.values);
  bool get isEmpty => _lines.isEmpty;
  int get itemCount => _lines.values.fold(0, (n, l) => n + l.quantity);
  int get subtotalCents => _lines.values.fold(0, (n, l) => n + l.totalCents);

  String? get promoCode => _promo;
  int get discountCents =>
      _promo == null ? 0 : (subtotalCents * promos[_promo]! / 100).round();

  bool get freeDelivery => isEmpty || subtotalCents >= freeDeliveryFromCents;
  int get deliveryFeeCents => freeDelivery ? 0 : deliveryCents;
  int get totalCents => subtotalCents - discountCents + deliveryFeeCents;

  /// How far the subtotal is towards free delivery, from 0 to 1.
  double get freeDeliveryProgress =>
      (subtotalCents / freeDeliveryFromCents).clamp(0, 1).toDouble();

  static String keyFor(Jersey jersey, String size, ShirtPrint? print) =>
      '${jersey.id}/$size/${print?.name ?? ''}/${print?.number ?? ''}';

  int quantityOf(Jersey jersey, String size, [ShirtPrint? print]) =>
      _lines[keyFor(jersey, size, print)]?.quantity ?? 0;

  /// Adds one shirt. Returns false if that line is already at [maxPerLine].
  bool add(Jersey jersey, String size, [ShirtPrint? print]) {
    final current = quantityOf(jersey, size, print);
    if (current >= maxPerLine) return false;
    _lines[keyFor(jersey, size, print)] =
        CartLine(jersey, size, current + 1, print);
    notifyListeners();
    return true;
  }

  /// Sets the quantity for a line; zero or less removes it.
  void setQuantity(CartLine line, int quantity) {
    if (quantity <= 0) {
      _lines.remove(line.key);
    } else {
      _lines[line.key] = CartLine(
        line.jersey,
        line.size,
        quantity.clamp(1, maxPerLine),
        line.print,
      );
    }
    notifyListeners();
  }

  void remove(CartLine line) => setQuantity(line, 0);

  /// Applies a promo code. Returns false if the code is not recognised.
  bool applyPromo(String code) {
    final c = code.trim().toUpperCase();
    if (!promos.containsKey(c)) return false;
    _promo = c;
    notifyListeners();
    return true;
  }

  void removePromo() {
    _promo = null;
    notifyListeners();
  }

  void clear() {
    _lines.clear();
    _promo = null;
    notifyListeners();
  }
}
