import 'package:flutter/material.dart';

import '../models/jersey.dart';
import '../models/shop.dart';
import '../theme.dart';

/// Rounded dark card with a hairline border.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 20,
    this.color = Pitch.surface,
    this.borderColor = Pitch.line,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: borderColor),
        ),
        child: child,
      );
}

/// The shirt photo. Falls back to an icon if the asset is missing.
class KitPhoto extends StatelessWidget {
  const KitPhoto(this.jersey, {super.key, this.size});

  final Jersey jersey;
  final double? size;

  @override
  Widget build(BuildContext context) => Image.asset(
        jersey.photo,
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        semanticLabel: '${jersey.team} ${jersey.kit} shirt',
        errorBuilder: (_, _, _) => Icon(
          Icons.checkroom,
          size: (size ?? 80) * .6,
          color: Pitch.muted,
        ),
      );
}

/// Faint centre-circle markings behind a shirt, like the design's tiles.
class PitchLines extends StatelessWidget {
  const PitchLines({super.key, this.opacity = .05, this.radius = .35});

  final double opacity;

  /// Circle radius as a fraction of the shorter side.
  final double radius;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _PitchPainter(opacity, radius), size: Size.infinite);
}

class _PitchPainter extends CustomPainter {
  _PitchPainter(this.opacity, this.radius);

  final double opacity;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Pitch.text.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final c = size.center(Offset.zero);
    canvas.drawCircle(c, size.shortestSide * radius, p);
    canvas.drawLine(Offset(c.dx, 0), Offset(c.dx, size.height), p);
  }

  @override
  bool shouldRepaint(_PitchPainter old) =>
      old.opacity != opacity || old.radius != radius;
}

/// Raised square with the shirt on pitch markings.
class KitTile extends StatelessWidget {
  const KitTile(
    this.jersey, {
    super.key,
    this.width,
    this.height,
    this.radius = 14,
    this.padding = 8,
  });

  final Jersey jersey;
  final double? width;
  final double? height;
  final double radius;
  final double padding;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          width: width,
          height: height,
          color: Pitch.raised,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const PitchLines(),
              Padding(
                padding: EdgeInsets.all(padding),
                child: KitPhoto(jersey),
              ),
            ],
          ),
        ),
      );
}

/// Big lime pill button, the design's primary action.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.height = 56,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: Pitch.floodlight,
            foregroundColor: Pitch.black,
            disabledBackgroundColor: Pitch.raised,
            disabledForegroundColor: Pitch.muted,
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            textStyle: body(17, weight: FontWeight.w700),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 10)],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, size: 18),
              ],
            ],
          ),
        ),
      );
}

/// Outlined pill button, the design's secondary action.
class GhostButton extends StatelessWidget {
  const GhostButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 56,
    this.color = Pitch.text,
    this.borderColor = Pitch.lineStrong,
  });

  final String label;
  final VoidCallback? onPressed;
  final double height;
  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: color,
            side: BorderSide(color: borderColor),
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            textStyle: body(height < 50 ? 14 : 17, weight: FontWeight.w700),
          ),
          child: Text(label),
        ),
      );
}

/// 44px round icon button, optionally with a count badge.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badge = 0,
    this.dot = false,
    this.translucent = false,
    this.color = Pitch.text,
    this.size = 44,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final int badge;
  final bool dot;
  final bool translucent;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: translucent ? Pitch.black.withValues(alpha: .6) : Pitch.surface,
              shape: CircleBorder(
                side: translucent ? BorderSide.none : const BorderSide(color: Pitch.line),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onPressed,
                child: SizedBox.square(
                  dimension: size,
                  child: Icon(icon, size: 20, color: color),
                ),
              ),
            ),
            if (dot)
              const Positioned(
                top: 10,
                right: 11,
                child: CircleAvatar(radius: 4, backgroundColor: Pitch.flare),
              ),
            if (badge > 0)
              Positioned(top: -2, right: -2, child: CountBadge(badge)),
          ],
        ),
      );
}

class CountBadge extends StatelessWidget {
  const CountBadge(this.count, {super.key});

  final int count;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minWidth: 18),
        height: 18,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Pitch.flare,
          borderRadius: BorderRadius.circular(9),
        ),
        alignment: Alignment.center,
        child: Text(
          count > 99 ? '99+' : '$count',
          style: body(11, color: Pitch.black, weight: FontWeight.w700),
        ),
      );
}

/// Selectable pill used for category chips and sizes.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.height = 40,
    this.radius = 20,
    this.fontSize = 15,
    this.strike = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final double height;
  final double radius;
  final double fontSize;

  /// Crossed out, for sold-out sizes.
  final bool strike;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: Material(
        color: selected ? Pitch.floodlight : Pitch.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: selected ? Pitch.floodlight : Pitch.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          child: Container(
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            child: Text(
              label,
              style: body(
                fontSize,
                weight: FontWeight.w700,
                color: selected
                    ? Pitch.black
                    : enabled
                        ? Pitch.text
                        : Pitch.lineStrong,
              ).copyWith(
                decoration: strike ? TextDecoration.lineThrough : null,
                decorationColor: Pitch.lineStrong,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Heart toggle that saves a kit to the wishlist.
class HeartButton extends StatelessWidget {
  const HeartButton(this.jersey, {super.key, this.size = 36, this.translucent = true});

  final Jersey jersey;
  final double size;
  final bool translucent;

  @override
  Widget build(BuildContext context) {
    final wishlist = ShopScope.of(context).wishlist;
    final saved = wishlist.contains(jersey);
    return Semantics(
      toggled: saved,
      child: Tooltip(
        message: saved ? 'Remove from wishlist' : 'Save to wishlist',
        child: Material(
          color: translucent ? Pitch.black.withValues(alpha: .7) : Pitch.surface,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => wishlist.toggle(jersey),
            child: SizedBox.square(
              dimension: size,
              child: Icon(
                saved ? Icons.favorite : Icons.favorite_border,
                size: size / 2,
                color: saved ? Pitch.flare : Pitch.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RatingLabel extends StatelessWidget {
  const RatingLabel(this.jersey, {super.key, this.reviews = false});

  final Jersey jersey;
  final bool reviews;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 14, color: Pitch.floodlight),
          const SizedBox(width: 3),
          Text(
            jersey.rating.toStringAsFixed(1),
            style: body(reviews ? 14 : 12,
                color: reviews ? Pitch.text : Pitch.muted,
                weight: reviews ? FontWeight.w700 : FontWeight.w400),
          ),
          if (reviews)
            Text(' (${jersey.reviews} reviews)', style: body(14, color: Pitch.muted)),
        ],
      );
}

/// Dark bar pinned to the bottom with a total and an action, as on the
/// product and checkout screens.
class TotalBar extends StatelessWidget {
  const TotalBar({super.key, required this.totalCents, required this.action});

  final int totalCents;
  final Widget action;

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
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Row(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total', style: body(13, color: Pitch.muted)),
                        Text(formatPrice(totalCents), style: display(32)),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(child: action),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

/// Widest the single-column screens grow on a desktop window.
const maxContentWidth = 560.0;

/// Centres a scrolling page and limits it to [maxContentWidth].
class PageBody extends StatelessWidget {
  const PageBody({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(20, 24, 20, 24),
    this.gap = 18,
    this.maxWidth = maxContentWidth,
  });

  final List<Widget> children;
  final EdgeInsets padding;
  final double gap;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: padding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0) SizedBox(height: gap),
                    children[i],
                  ],
                ],
              ),
            ),
          ),
        ),
      );
}

void showComingSoon(BuildContext context, String what) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('$what is not part of this demo yet.')));
}
