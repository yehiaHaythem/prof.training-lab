import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/cart.dart';
import '../models/jersey.dart';
import '../models/shop.dart';
import '../theme.dart';
import '../widgets/ui.dart';

void openProduct(BuildContext context, Jersey jersey) => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ProductScreen(jersey: jersey)),
    );

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key, required this.jersey});

  final Jersey jersey;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  String? _size;
  bool _print = false;
  final _name = TextEditingController();
  final _number = TextEditingController();
  bool _triedAdd = false;

  Jersey get j => widget.jersey;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final preferred = ShopScope.of(context).shell.preferredSize;
    if (_size == null && preferred != null && !j.soldOutSizes.contains(preferred)) {
      _size = preferred;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _number.dispose();
    super.dispose();
  }

  ShirtPrint? get _shirtPrint => _print
      ? ShirtPrint(_name.text.trim().toUpperCase(), _number.text.trim())
      : null;

  bool get _printValid =>
      !_print || (_name.text.trim().isNotEmpty && _number.text.trim().isNotEmpty);

  int get _unitCents => j.priceCents + (_print ? printCents : 0);

  void _add() {
    setState(() => _triedAdd = true);
    final size = _size;
    if (size == null || !_printValid) return;
    final scope = ShopScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final added = scope.cart.add(j, size, _shirtPrint);
    scope.shell.rememberSize(size);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(added
            ? '${j.team} ${j.kit} (size $size) added to your cart.'
            : 'You already have the most we allow of this one (${Cart.maxPerLine}).'),
        action: SnackBarAction(
          label: 'View cart',
          textColor: Pitch.floodlight,
          onPressed: () {
            scope.shell.go(AppTab.cart);
            Navigator.of(context).popUntil((r) => r.isFirst);
          },
        ),
      ));
  }

  void _sizeGuide() => showModalBottomSheet<void>(
        context: context,
        builder: (context) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SIZE GUIDE', style: display(28)),
                const SizedBox(height: 4),
                Text('Chest measurement, regular fit.', style: body(14, color: Pitch.muted)),
                const SizedBox(height: 12),
                for (final (s, cm) in [
                  ('S', '88-96 cm'),
                  ('M', '96-104 cm'),
                  ('L', '104-112 cm'),
                  ('XL', '112-124 cm'),
                  ('XXL', '124-136 cm'),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        SizedBox(width: 60, child: Text(s, style: display(22))),
                        Text(cm, style: body(16)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final saved = ShopScope.of(context).wishlist.contains(j);
    final sizeMissing = _triedAdd && _size == null;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Hero(
            jersey: j,
            print: _print ? _shirtPrint : null,
            saved: saved,
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(j.eyebrow, style: eyebrow(color: Pitch.floodlight)),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Text(j.team.toUpperCase(),
                              style: display(44, height: .95)),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (j.onSale)
                              Text(
                                formatPrice(j.wasCents!),
                                style: body(14, color: Pitch.muted).copyWith(
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: Pitch.muted,
                                ),
                              ),
                            Text(formatPrice(j.priceCents),
                                style: display(34, color: Pitch.floodlight)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    RatingLabel(j, reviews: true),
                    const SizedBox(height: 10),
                    Text(j.description, style: body(15, color: Pitch.muted)),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: Text('Size', style: body(16, weight: FontWeight.w700)),
                        ),
                        TextButton(
                          onPressed: _sizeGuide,
                          child: Text('Size guide',
                              style: body(14, weight: FontWeight.w600, color: Pitch.floodlight)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        for (final s in jerseySizes) ...[
                          if (s != jerseySizes.first) const SizedBox(width: 8),
                          Expanded(
                            child: Tooltip(
                              message: j.soldOutSizes.contains(s) ? '$s sold out' : 'Size $s',
                              child: ChoicePill(
                                label: s,
                                height: 48,
                                radius: 14,
                                fontSize: 16,
                                selected: _size == s,
                                strike: j.soldOutSizes.contains(s),
                                onTap: j.soldOutSizes.contains(s)
                                    ? null
                                    : () => setState(() => _size = s),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (j.soldOutSizes.isNotEmpty || sizeMissing) ...[
                      const SizedBox(height: 8),
                      Text(
                        sizeMissing
                            ? 'Pick a size first.'
                            : 'Sold out: ${j.soldOutSizes.join(', ')}',
                        style: body(13, color: sizeMissing ? Pitch.flare : Pitch.muted),
                      ),
                    ],
                    const SizedBox(height: 20),
                    _PrintPanel(
                      on: _print,
                      name: _name,
                      number: _number,
                      showErrors: _triedAdd,
                      onToggle: (v) => setState(() => _print = v),
                      onChanged: () => setState(() {}),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: TotalBar(
        totalCents: _unitCents,
        action: PrimaryButton(
          label: _size == null ? 'Add to cart' : 'Add to cart · $_size',
          icon: Icons.shopping_bag_outlined,
          onPressed: _add,
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.jersey, required this.print, required this.saved});

  final Jersey jersey;
  final ShirtPrint? print;
  final bool saved;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 420,
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                color: Pitch.turf,
                child: CustomPaint(painter: _TurfPainter()),
              ),
            ),
            Positioned.fill(
              top: 70,
              bottom: 56,
              child: Center(
                child: SizedBox.square(
                  dimension: 290,
                  child: Hero(tag: jersey.id, child: KitPhoto(jersey)),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Row(
                  children: [
                    RoundIconButton(
                      icon: Icons.chevron_left,
                      tooltip: 'Back',
                      translucent: true,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    const Spacer(),
                    RoundIconButton(
                      icon: Icons.ios_share,
                      tooltip: 'Copy kit name',
                      translucent: true,
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: '${jersey.team} ${jersey.kit}'));
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(const SnackBar(content: Text('Kit name copied.')));
                      },
                    ),
                    const SizedBox(width: 10),
                    RoundIconButton(
                      icon: saved ? Icons.favorite : Icons.favorite_border,
                      tooltip: saved ? 'Remove from wishlist' : 'Save to wishlist',
                      translucent: true,
                      color: saved ? Pitch.flare : Pitch.text,
                      onPressed: () => ShopScope.of(context).wishlist.toggle(jersey),
                    ),
                  ],
                ),
              ),
            ),
            if (print != null && print!.label.isNotEmpty)
              Positioned(
                left: 0,
                right: 0,
                bottom: 18,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Pitch.black.withValues(alpha: .7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('PRINT  ', style: eyebrow(color: Pitch.muted)),
                        Text(print!.label, style: display(24, color: Pitch.floodlight)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
}

class _TurfPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stripe = Paint()..color = Colors.white.withValues(alpha: .03);
    for (var y = 0.0; y < size.height; y += 120) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 60), stripe);
    }
    final line = Paint()
      ..color = Colors.white.withValues(alpha: .14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final c = Offset(size.width / 2, size.height * .55);
    canvas.drawCircle(c, 120, line);
    canvas.drawLine(Offset(0, c.dy), Offset(size.width, c.dy), line);
    canvas.drawCircle(c, 5, Paint()..color = Colors.white.withValues(alpha: .3));
  }

  @override
  bool shouldRepaint(_TurfPainter old) => false;
}

class _PrintPanel extends StatelessWidget {
  const _PrintPanel({
    required this.on,
    required this.name,
    required this.number,
    required this.showErrors,
    required this.onToggle,
    required this.onChanged,
  });

  final bool on;
  final TextEditingController name;
  final TextEditingController number;
  final bool showErrors;
  final ValueChanged<bool> onToggle;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    InputDecoration deco(String label, String? error) => InputDecoration(
          labelText: label,
          labelStyle: body(13, color: Pitch.muted, weight: FontWeight.w600),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          fillColor: Pitch.black,
          errorText: error,
          counterText: '',
        );
    final nameError = showErrors && on && name.text.trim().isEmpty ? 'Add a name' : null;
    final numberError =
        showErrors && on && number.text.trim().isEmpty ? 'Add a number' : null;
    return Panel(
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Personalise it', style: body(16, weight: FontWeight.w700)),
                    Text('Official name and number print · +${formatPrice(printCents)}',
                        style: body(13, color: Pitch.muted)),
                  ],
                ),
              ),
              Switch(
                value: on,
                onChanged: onToggle,
                activeThumbColor: Pitch.black,
                activeTrackColor: Pitch.floodlight,
                inactiveThumbColor: Pitch.black,
                inactiveTrackColor: Pitch.switchOff,
                trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
              ),
            ],
          ),
          if (on) ...[
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: name,
                    maxLength: 12,
                    onChanged: (_) => onChanged(),
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r"[A-Za-z .'-]")),
                    ],
                    style: display(22),
                    decoration: deco('Name', nameError),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: number,
                    maxLength: 2,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => onChanged(),
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: display(22),
                    decoration: deco('Number', numberError),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
