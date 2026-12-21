import 'package:flutter/material.dart';

import '../models/cart.dart';
import '../models/jersey.dart';
import '../models/shop.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import 'checkout_screen.dart';
import 'product_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = ShopScope.of(context);
    final cart = scope.cart;
    final count = cart.itemCount;
    return PageBody(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: Text('YOUR CART', style: display(38))),
            Text('$count ${count == 1 ? 'item' : 'items'}',
                style: body(15, color: Pitch.muted)),
          ],
        ),
        if (cart.isEmpty)
          _EmptyCart(onBrowse: () => scope.shell.openShop())
        else ...[
          _DeliveryProgress(cart),
          for (final line in cart.lines) _CartLineCard(line),
          _PromoField(cart),
          _Summary(cart),
          PrimaryButton(
            label: 'Checkout',
            trailingIcon: Icons.arrow_forward,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const CheckoutScreen()),
            ),
          ),
        ],
      ],
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart({required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 60),
        child: Column(
          children: [
            const Icon(Icons.shopping_bag_outlined, size: 72, color: Pitch.lineStrong),
            const SizedBox(height: 12),
            Text('YOUR KIT BAG IS EMPTY', style: display(30)),
            const SizedBox(height: 6),
            Text('Pick a shirt and it will wait for you here.',
                textAlign: TextAlign.center, style: body(15, color: Pitch.muted)),
            const SizedBox(height: 18),
            PrimaryButton(label: 'Browse kits', height: 48, onPressed: onBrowse),
          ],
        ),
      );
}

class _DeliveryProgress extends StatelessWidget {
  const _DeliveryProgress(this.cart);

  final Cart cart;

  @override
  Widget build(BuildContext context) {
    final left = Cart.freeDeliveryFromCents - cart.subtotalCents;
    return Panel(
      radius: 16,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.local_shipping_outlined, size: 20, color: Pitch.floodlight),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  cart.freeDelivery
                      ? 'You unlocked free delivery'
                      : 'Add ${formatPrice(left)} more for free delivery',
                  style: body(14, weight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: cart.freeDeliveryProgress,
              minHeight: 8,
              color: Pitch.floodlight,
              backgroundColor: Pitch.line,
              semanticsLabel: 'Free delivery progress',
            ),
          ),
        ],
      ),
    );
  }
}

class _CartLineCard extends StatelessWidget {
  const _CartLineCard(this.line);

  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final cart = ShopScope.of(context).cart;
    final j = line.jersey;
    final extras = [
      if (line.print != null) '${line.print!.label} print',
      if (j.onSale) 'Matchday deal -30%',
    ];
    return Panel(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => openProduct(context, j),
            borderRadius: BorderRadius.circular(14),
            child: KitTile(j, width: 96, height: 110, padding: 6),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: SizedBox(
              height: 110,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(j.team,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: body(16, weight: FontWeight.w700)),
                      ),
                      SizedBox.square(
                        dimension: 28,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          tooltip: 'Remove ${j.team} ${j.kit}',
                          icon: const Icon(Icons.delete_outline, size: 18, color: Pitch.muted),
                          onPressed: () => cart.remove(line),
                        ),
                      ),
                    ],
                  ),
                  Text('${j.kit} · Size ${line.size}', style: body(13, color: Pitch.muted)),
                  if (extras.isNotEmpty)
                    Text(extras.join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: body(13, color: Pitch.floodlight, weight: FontWeight.w600)),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(child: Text(formatPrice(line.totalCents), style: display(24))),
                      _Stepper(
                        quantity: line.quantity,
                        onMinus: () => cart.setQuantity(line, line.quantity - 1),
                        onPlus: line.quantity >= Cart.maxPerLine
                            ? null
                            : () => cart.setQuantity(line, line.quantity + 1),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.quantity, required this.onMinus, required this.onPlus});

  final int quantity;
  final VoidCallback onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: Pitch.black,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Pitch.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 36,
              child: IconButton(
                padding: EdgeInsets.zero,
                tooltip: 'Decrease quantity',
                icon: const Icon(Icons.remove, size: 18, color: Pitch.text),
                onPressed: onMinus,
              ),
            ),
            SizedBox(
              width: 20,
              child: Text('$quantity',
                  textAlign: TextAlign.center, style: body(15, weight: FontWeight.w700)),
            ),
            SizedBox.square(
              dimension: 36,
              child: IconButton(
                padding: EdgeInsets.zero,
                tooltip: 'Increase quantity',
                icon: Icon(Icons.add, size: 18,
                    color: onPlus == null ? Pitch.lineStrong : Pitch.floodlight),
                onPressed: onPlus,
              ),
            ),
          ],
        ),
      );
}

class _PromoField extends StatefulWidget {
  const _PromoField(this.cart);

  final Cart cart;

  @override
  State<_PromoField> createState() => _PromoFieldState();
}

class _PromoFieldState extends State<_PromoField> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _apply() {
    final ok = widget.cart.applyPromo(_code.text);
    setState(() => _error = ok ? null : 'That code is not valid. Try KICKOFF10.');
  }

  @override
  Widget build(BuildContext context) {
    final applied = widget.cart.promoCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 50,
          padding: const EdgeInsets.only(left: 14, right: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _error != null ? Pitch.flare : Pitch.lineStrong),
          ),
          child: Row(
            children: [
              const Icon(Icons.sell_outlined, size: 20, color: Pitch.muted),
              const SizedBox(width: 10),
              Expanded(
                child: applied != null
                    ? Text(applied, style: body(16, weight: FontWeight.w700, letterSpacing: 1))
                    : TextField(
                        controller: _code,
                        textCapitalization: TextCapitalization.characters,
                        onSubmitted: (_) => _apply(),
                        style: body(16, weight: FontWeight.w700, letterSpacing: 1),
                        decoration: InputDecoration(
                          hintText: 'Promo code',
                          filled: false,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          hintStyle: body(16, color: Pitch.muted),
                        ),
                      ),
              ),
              if (applied != null)
                TextButton(
                  onPressed: widget.cart.removePromo,
                  style: TextButton.styleFrom(
                    backgroundColor: Pitch.floodlight.withValues(alpha: .14),
                    foregroundColor: Pitch.floodlight,
                  ),
                  child: Text('Applied ✕', style: body(14, weight: FontWeight.w700, color: Pitch.floodlight)),
                )
              else
                TextButton(
                  onPressed: _apply,
                  style: TextButton.styleFrom(foregroundColor: Pitch.floodlight),
                  child: Text('Apply', style: body(14, weight: FontWeight.w700, color: Pitch.floodlight)),
                ),
            ],
          ),
        ),
        if (_error != null && applied == null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(_error!, style: body(13, color: Pitch.flare)),
          ),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary(this.cart);

  final Cart cart;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, String value, {Color color = Pitch.text}) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Expanded(child: Text(label, style: body(15, color: Pitch.muted))),
              Text(value, style: body(15, color: color)),
            ],
          ),
        );
    return Column(
      children: [
        row('Subtotal', formatPrice(cart.subtotalCents)),
        if (cart.promoCode != null)
          row('Promo ${cart.promoCode}', '-${formatPrice(cart.discountCents)}',
              color: Pitch.floodlight),
        row('Delivery', cart.freeDelivery ? 'Free' : formatPrice(cart.deliveryFeeCents)),
        const Divider(color: Pitch.line, height: 1),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: Text('Total', style: body(15, weight: FontWeight.w700))),
            Text(formatPrice(cart.totalCents), style: display(34, color: Pitch.floodlight)),
          ],
        ),
      ],
    );
  }
}
