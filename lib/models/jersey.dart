enum KitCategory {
  clubs('Clubs'),
  national('National'),
  retro('Retro');

  const KitCategory(this.label);
  final String label;
}

class Jersey {
  const Jersey({
    required this.id,
    required this.team,
    required this.kit,
    required this.category,
    required this.priceCents,
    required this.photo,
    required this.description,
    required this.rating,
    required this.reviews,
    this.wasCents,
    this.tag,
    this.soldOutSizes = const {},
  });

  final String id;
  final String team;

  /// Short kit label, such as "Home 26/27" or "1998 Retro".
  final String kit;
  final KitCategory category;

  /// Money is kept in whole cents so totals never pick up rounding errors.
  final int priceCents;

  /// The price before a sale, shown struck through. Null when not on sale.
  final int? wasCents;

  /// Asset path of the shirt photo (transparent PNG).
  final String photo;
  final String description;

  /// Sample rating data for the demo store.
  final double rating;
  final int reviews;

  /// Badge for the Trending row, such as "HOT", "NEW" or "-30%".
  final String? tag;
  final Set<String> soldOutSizes;

  bool get onSale => wasCents != null && wasCents! > priceCents;

  /// Eyebrow line on product pages, such as "CLUB · HOME 26/27".
  String get eyebrow => '${category.label.toUpperCase()} · ${kit.toUpperCase()}';
}

const jerseySizes = ['S', 'M', 'L', 'XL', 'XXL'];

/// Price of the official name and number print.
const printCents = 1500;

String formatPrice(int cents) {
  final sign = cents < 0 ? '-' : '';
  final c = cents.abs();
  final dollars = (c ~/ 100).toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ',',
      );
  return '$sign\$$dollars.${(c % 100).toString().padLeft(2, '0')}';
}
