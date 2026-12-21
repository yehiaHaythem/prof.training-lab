import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../models/jersey.dart';
import '../models/shop.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import 'product_screen.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = ShopScope.of(context);
    final kits = scope.wishlist.ids.map(jerseyById).toList();
    return PageBody(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('MY SQUAD', style: display(38)),
            const SizedBox(height: 2),
            Text(
              kits.isEmpty
                  ? 'Save kits here to find them again'
                  : '${kits.length} saved ${kits.length == 1 ? 'kit' : 'kits'}',
              style: body(15, color: Pitch.muted),
            ),
          ],
        ),
        if (kits.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 60),
            child: Column(
              children: [
                CustomPaint(size: const Size(120, 80), painter: _BenchPainter()),
                const SizedBox(height: 10),
                Text('THE BENCH IS EMPTY', style: display(30)),
                const SizedBox(height: 6),
                Text('Tap the heart on any kit to add it to your squad.',
                    textAlign: TextAlign.center, style: body(15, color: Pitch.muted)),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Browse kits',
                  height: 48,
                  onPressed: () => scope.shell.openShop(),
                ),
              ],
            ),
          )
        else
          for (final j in kits) _SavedKit(j),
      ],
    );
  }
}

class _SavedKit extends StatelessWidget {
  const _SavedKit(this.jersey);

  final Jersey jersey;

  void _moveToCart(BuildContext context) {
    final scope = ShopScope.of(context);
    final preferred = scope.shell.preferredSize ?? 'M';
    final size = jersey.soldOutSizes.contains(preferred)
        ? jerseySizes.firstWhere((s) => !jersey.soldOutSizes.contains(s))
        : preferred;
    scope.cart.add(jersey, size);
    scope.wishlist.remove(jersey);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('${jersey.team} ${jersey.kit} (size $size) moved to your cart.'),
        action: SnackBarAction(
          label: 'View cart',
          textColor: Pitch.floodlight,
          onPressed: () => scope.shell.go(AppTab.cart),
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final note = jersey.onSale
        ? 'Price dropped'
        : jersey.soldOutSizes.isNotEmpty
            ? 'Low stock'
            : null;
    return Panel(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => openProduct(context, jersey),
            child: KitTile(jersey, width: 92, height: 100, padding: 6),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(jersey.team,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: body(16, weight: FontWeight.w700)),
                Text(jersey.kit, style: body(13, color: Pitch.muted)),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(formatPrice(jersey.priceCents),
                        style: display(22, color: Pitch.floodlight)),
                    if (note != null) ...[
                      const SizedBox(width: 8),
                      Text(note, style: body(12, weight: FontWeight.w700, color: Pitch.flare)),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        label: 'Move to cart',
                        height: 38,
                        onPressed: () => _moveToCart(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 44,
                      height: 38,
                      child: OutlinedButton(
                        onPressed: () => ShopScope.of(context).wishlist.remove(jersey),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          side: const BorderSide(color: Pitch.lineStrong),
                          shape: const StadiumBorder(),
                        ),
                        child: Tooltip(
                          message: 'Remove ${jersey.team} ${jersey.kit}',
                          child: const Icon(Icons.favorite, size: 18, color: Pitch.flare),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BenchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Pitch.lineStrong
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(10, 60)
      ..lineTo(110, 60)
      ..moveTo(20, 60)
      ..lineTo(20, 36)
      ..lineTo(100, 36)
      ..lineTo(100, 60)
      ..moveTo(30, 36)
      ..lineTo(30, 24)
      ..lineTo(90, 24)
      ..lineTo(90, 36);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_BenchPainter old) => false;
}
