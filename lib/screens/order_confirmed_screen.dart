import 'package:flutter/material.dart';

import '../models/jersey.dart';
import '../models/shop.dart';
import '../theme.dart';
import '../widgets/ui.dart';

class OrderConfirmedScreen extends StatelessWidget {
  const OrderConfirmedScreen({super.key, required this.order});

  final Order order;

  void _leave(BuildContext context, AppTab tab) {
    ShopScope.of(context).shell.go(tab);
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    Widget row(String label, Widget value) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            children: [
              Expanded(child: Text(label, style: body(14, color: Pitch.muted))),
              value,
            ],
          ),
        );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave(context, AppTab.home);
      },
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _ConfettiPainter())),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: maxContentWidth),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 40, 20, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Spacer(),
                        Center(
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: .4, end: 1),
                            duration: const Duration(milliseconds: 450),
                            curve: Curves.elasticOut,
                            builder: (_, s, child) => Transform.scale(scale: s, child: child),
                            child: const CircleAvatar(
                              radius: 48,
                              backgroundColor: Pitch.floodlight,
                              child: Icon(Icons.check_rounded, size: 52, color: Pitch.black),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text('GOAL!', textAlign: TextAlign.center, style: display(72, height: .9)),
                        const SizedBox(height: 6),
                        Text(
                          'Your order is confirmed. Your new kit is warming up on the bench.',
                          textAlign: TextAlign.center,
                          style: body(17, color: Pitch.muted),
                        ),
                        const SizedBox(height: 22),
                        Panel(
                          child: Column(
                            children: [
                              row('Order', Text(order.number, style: body(14, weight: FontWeight.w700))),
                              row('Arriving',
                                  Text('3 to 5 working days', style: body(14, weight: FontWeight.w700))),
                              row('Paid',
                                  Text(formatPrice(order.totalCents),
                                      style: display(22, color: Pitch.floodlight))),
                              const _Progress(),
                            ],
                          ),
                        ),
                        const Spacer(flex: 2),
                        PrimaryButton(
                          label: 'Track order',
                          onPressed: () => _leave(context, AppTab.profile),
                        ),
                        const SizedBox(height: 10),
                        GhostButton(
                          label: 'Keep shopping',
                          onPressed: () => _leave(context, AppTab.home),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress();

  @override
  Widget build(BuildContext context) {
    Widget dot(bool on) => Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: on ? Pitch.floodlight : null,
            border: on ? null : Border.all(color: Pitch.lineStrong, width: 2),
          ),
        );
    Widget bar() => Expanded(child: Container(height: 3, color: Pitch.line));
    final steps = ['Confirmed', 'Packed', 'On the way', 'Delivered'];
    return Semantics(
      label: 'Order progress: confirmed',
      excludeSemantics: true,
      child: Column(
        children: [
          Row(children: [dot(true), bar(), dot(false), bar(), dot(false), bar(), dot(false)]),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final s in steps)
                Text(s,
                    style: body(12,
                        weight: FontWeight.w700,
                        color: s == steps.first ? Pitch.floodlight : Pitch.muted)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final lines = Paint()
      ..color = Pitch.floodlight.withValues(alpha: .08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final cx = size.width / 2;
    canvas.drawRect(Rect.fromLTWH(cx - 100, -2, 200, 90), lines);
    canvas.drawRect(Rect.fromLTWH(cx - 50, -2, 100, 36), lines);
    canvas.drawCircle(Offset(cx, 88), 40, lines);
    final bits = [
      (.10, 120.0, Pitch.floodlight, .5),
      (.85, 110.0, Pitch.flare, -.35),
      (.77, 200.0, Pitch.text, .9),
      (.18, 230.0, Pitch.flare, -.7),
      (.90, 290.0, Pitch.floodlight, .26),
      (.06, 320.0, Pitch.text, 1.2),
    ];
    for (final (fx, y, color, angle) in bits) {
      canvas.save();
      canvas.translate(size.width * fx, y);
      canvas.rotate(angle);
      canvas.drawRect(const Rect.fromLTWH(0, 0, 10, 5), Paint()..color = color);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => false;
}
