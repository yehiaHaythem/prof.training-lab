import 'package:flutter/material.dart';

import '../models/shop.dart';
import '../theme.dart';
import '../widgets/ui.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const _tiers = [('BRONZE', 0), ('SILVER', 500), ('GOLD', 1500)];

  @override
  Widget build(BuildContext context) {
    final scope = ShopScope.of(context);
    final points = scope.orders.points;
    final tierIndex = _tiers.lastIndexWhere((t) => points >= t.$2);
    final tier = _tiers[tierIndex].$1;
    final next = tierIndex + 1 < _tiers.length ? _tiers[tierIndex + 1] : null;
    final progress = next == null
        ? 1.0
        : (points - _tiers[tierIndex].$2) / (next.$2 - _tiers[tierIndex].$2);
    final latest = scope.orders.latest;
    String fmt(int n) => n.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

    return PageBody(
      children: [
        Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Pitch.raised,
                shape: BoxShape.circle,
                border: Border.all(color: Pitch.floodlight, width: 2),
              ),
              child: const Icon(Icons.person_outline, size: 30, color: Pitch.floodlight),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('YOUR PROFILE', style: display(30)),
                  Text('Guest shopper · demo account', style: body(14, color: Pitch.muted)),
                ],
              ),
            ),
            RoundIconButton(
              icon: Icons.settings_outlined,
              tooltip: 'Settings',
              onPressed: () => showComingSoon(context, 'Settings'),
            ),
          ],
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Container(
            color: Pitch.floodlight,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text('SEASON POINTS', style: eyebrow(color: Pitch.black))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Pitch.black,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('$tier TIER',
                          style: body(12, weight: FontWeight.w700, color: Pitch.floodlight)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text('${fmt(points)} PTS', style: display(52, color: Pitch.black, height: .9)),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0, 1).toDouble(),
                    minHeight: 8,
                    color: Pitch.black,
                    backgroundColor: Pitch.black.withValues(alpha: .18),
                    semanticsLabel: 'Progress to the next tier',
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  next == null
                      ? 'Gold tier: free express delivery all season'
                      : '${fmt(next.$2 - points)} points to ${next.$1[0]}${next.$1.substring(1).toLowerCase()}. You earn 10 points per \$1.',
                  style: body(14, color: Pitch.black, weight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
        Row(
          children: [
            for (final (value, label) in [
              ('${scope.orders.orders.length}', 'Orders'),
              ('${scope.wishlist.count}', 'Saved kits'),
              (scope.shell.preferredSize ?? '-', 'My size'),
            ]) ...[
              if (label != 'Orders') const SizedBox(width: 10),
              Expanded(
                child: Panel(
                  radius: 16,
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Text(value, style: display(30)),
                      Text(label, style: body(13, color: Pitch.muted)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        if (latest != null)
          Panel(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                KitTile(latest.firstKit, width: 64, height: 70, radius: 12, padding: 4),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ON THE WAY', style: eyebrow(color: Pitch.flare).copyWith(letterSpacing: 1)),
                      Text('Order ${latest.number}', style: body(15, weight: FontWeight.w700)),
                      Text('Arrives in 3 to 5 working days', style: body(13, color: Pitch.muted)),
                    ],
                  ),
                ),
                GhostButton(
                  label: 'Track',
                  height: 38,
                  borderColor: Pitch.floodlight,
                  onPressed: () => showComingSoon(context, 'Live tracking'),
                ),
              ],
            ),
          ),
        Panel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (label, icon) in [
                ('My orders', Icons.shopping_bag_outlined),
                ('Addresses', Icons.place_outlined),
                ('Payment methods', Icons.credit_card),
                ('Notifications', Icons.notifications_none),
                ('Help and returns', Icons.help_outline),
              ])
                InkWell(
                  onTap: () => showComingSoon(context, label),
                  child: Container(
                    height: 54,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      border: label == 'My orders'
                          ? null
                          : const Border(top: BorderSide(color: Pitch.line)),
                    ),
                    child: Row(
                      children: [
                        Icon(icon, size: 20, color: Pitch.floodlight),
                        const SizedBox(width: 14),
                        Expanded(child: Text(label, style: body(16, weight: FontWeight.w600))),
                        const Icon(Icons.chevron_right, size: 20, color: Pitch.muted),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
