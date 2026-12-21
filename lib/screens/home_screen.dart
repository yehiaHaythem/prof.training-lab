import 'dart:async';

import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../models/jersey.dart';
import '../models/shop.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import 'product_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shell = ShopScope.of(context).shell;
    final newKits = catalog.where((j) => j.category != KitCategory.retro).length;
    return PageBody(
      gap: 22,
      children: [
        Row(
          children: [
            const Icon(Icons.sports_soccer, size: 30, color: Pitch.floodlight),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: 'JERSEY ',
                  children: [
                    TextSpan(
                      text: 'SHOP',
                      style: display(30, color: Pitch.floodlight),
                    ),
                  ],
                ),
                style: display(30),
              ),
            ),
            RoundIconButton(
              icon: Icons.notifications_none,
              tooltip: 'Notifications',
              dot: true,
              onPressed: () => ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(content: Text('Retro kits are 30% off until midnight.')),
                ),
            ),
          ],
        ),
        Semantics(
          button: true,
          label: 'Search teams, players, kits',
          excludeSemantics: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => shell.openShop(),
            child: Panel(
              radius: 14,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  const Icon(Icons.search, size: 20, color: Pitch.muted),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Search teams, players, kits',
                        style: body(16, color: Pitch.muted)),
                  ),
                  const Icon(Icons.tune, size: 20, color: Pitch.floodlight),
                ],
              ),
            ),
          ),
        ),
        _HeroBanner(
          newKits: newKits,
          onShop: () => shell.openShop(),
        ),
        Text('SHOP BY', style: display(26)),
        Row(
          children: [
            for (final (cat, icon) in [
              (KitCategory.clubs, Icons.shield_outlined),
              (KitCategory.national, Icons.outlined_flag),
              (KitCategory.retro, Icons.schedule),
            ]) ...[
              if (cat != KitCategory.clubs) const SizedBox(width: 10),
              Expanded(
                child: _CategoryTile(
                  label: cat.label.toUpperCase(),
                  icon: icon,
                  onTap: () => shell.openShop(cat),
                ),
              ),
            ],
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: Text('TRENDING NOW', style: display(26))),
            TextButton(
              onPressed: () => shell.openShop(),
              style: TextButton.styleFrom(foregroundColor: Pitch.floodlight),
              child: Text('See all', style: body(14, weight: FontWeight.w600, color: Pitch.floodlight)),
            ),
          ],
        ),
        SizedBox(
          height: 262,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: trending.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) => _TrendingCard(trending[i]),
          ),
        ),
        _DealBanner(onTap: () => shell.openShop(KitCategory.retro)),
      ],
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.newKits, required this.onShop});

  final int newKits;
  final VoidCallback onShop;

  @override
  Widget build(BuildContext context) {
    final hero = jerseyById('arsenal_home');
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: 230,
        color: Pitch.floodlight,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _BannerLines()),
            ),
            Positioned(
              right: -26,
              top: 18,
              bottom: 8,
              width: 180,
              child: Transform.rotate(
                angle: -0.17,
                child: KitPhoto(hero),
              ),
            ),
            Positioned(
              left: 22,
              top: 22,
              width: 190,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('NEW SEASON DROP', style: eyebrow(color: Pitch.black)),
                  const SizedBox(height: 6),
                  Text('26/27\nKITS ARE IN',
                      style: display(46, color: Pitch.black, height: .92)),
                  const SizedBox(height: 6),
                  Text('$newKits club and national kits',
                      style: body(14, color: Pitch.black, weight: FontWeight.w600)),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 44,
                    child: FilledButton(
                      onPressed: onShop,
                      style: FilledButton.styleFrom(
                        backgroundColor: Pitch.black,
                        foregroundColor: Pitch.floodlight,
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        textStyle: body(15, weight: FontWeight.w700),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Shop now'),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, size: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerLines extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Pitch.black.withValues(alpha: .12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final cx = size.width * .69;
    final cy = size.height / 2;
    canvas.drawCircle(Offset(cx, cy), 70, p);
    canvas.drawLine(Offset(cx, 0), Offset(cx, size.height), p);
    canvas.drawRect(Rect.fromLTWH(-2, cy - 60, 60, 120), p);
  }

  @override
  bool shouldRepaint(_BannerLines old) => false;
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Pitch.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Pitch.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: SizedBox(
            height: 96,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 26, color: Pitch.floodlight),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(label, maxLines: 1, style: display(22)),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _TrendingCard extends StatelessWidget {
  const _TrendingCard(this.jersey);

  final Jersey jersey;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 150,
        child: Material(
          color: Pitch.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Pitch.line),
          ),
          child: InkWell(
            onTap: () => openProduct(context, jersey),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Stack(
                  children: [
                    KitTile(jersey, height: 130, radius: 0, padding: 12),
                    if (jersey.tag != null)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Pitch.black,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(jersey.tag!,
                              style: body(11, weight: FontWeight.w700, color: Pitch.floodlight)),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(jersey.team,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: body(15, weight: FontWeight.w700)),
                      Text(jersey.kit, style: body(13, color: Pitch.muted)),
                      const SizedBox(height: 4),
                      Text(formatPrice(jersey.priceCents),
                          style: display(22, color: Pitch.floodlight)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _DealBanner extends StatelessWidget {
  const _DealBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Pitch.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Pitch.flare),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('MATCHDAY DEAL', style: eyebrow(color: Pitch.flare)),
                      const SizedBox(height: 2),
                      Text('RETRO KITS 30% OFF', style: display(26)),
                      const SizedBox(height: 2),
                      Text('Ends at midnight', style: body(13, color: Pitch.muted)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const CountdownClock(),
              ],
            ),
          ),
        ),
      );
}

/// Hours, minutes and seconds left until midnight.
class CountdownClock extends StatefulWidget {
  const CountdownClock({super.key});

  @override
  State<CountdownClock> createState() => _CountdownClockState();
}

class _CountdownClockState extends State<CountdownClock> {
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final live = ShopScope.of(context).liveClock;
    if (live && _timer == null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final left = DateTime(now.year, now.month, now.day + 1).difference(now);
    String two(int n) => n.toString().padLeft(2, '0');
    final parts = [
      (two(left.inHours), 'HRS'),
      (two(left.inMinutes % 60), 'MIN'),
      (two(left.inSeconds % 60), 'SEC'),
    ];
    return Semantics(
      label: '${left.inHours} hours ${left.inMinutes % 60} minutes left',
      excludeSemantics: true,
      child: Row(
        children: [
          for (final (v, u) in parts) ...[
            if (u != 'HRS') const SizedBox(width: 4),
            Container(
              width: 42,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: Pitch.black,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(v, style: display(24)),
                  Text(u, style: body(9, color: Pitch.muted, weight: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
