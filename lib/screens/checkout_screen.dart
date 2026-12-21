import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/jersey.dart';
import '../models/shop.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import 'order_confirmed_screen.dart';

enum PayMethod {
  card('Credit or debit card', 'Visa, Mastercard', Icons.credit_card),
  applePay('Apple Pay', '', Icons.phone_iphone),
  paypal('PayPal', '', Icons.account_balance_wallet_outlined);

  const PayMethod(this.label, this.hint, this.icon);
  final String label;
  final String hint;
  final IconData icon;
}

class Address {
  const Address(this.name, this.street, this.city, this.postcode);

  final String name;
  final String street;
  final String city;
  final String postcode;
}

/// Demo checkout: nothing is charged, stored or sent anywhere.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _cardForm = GlobalKey<FormState>();
  Address? _address;
  PayMethod _pay = PayMethod.card;
  bool _addressMissing = false;

  Future<void> _editAddress() async {
    final result = await showModalBottomSheet<Address>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AddressSheet(initial: _address),
    );
    if (result != null) {
      setState(() {
        _address = result;
        _addressMissing = false;
      });
    }
  }

  void _placeOrder() {
    final cardOk = _pay != PayMethod.card || _cardForm.currentState!.validate();
    setState(() => _addressMissing = _address == null);
    if (_address == null || !cardOk) return;
    final scope = ShopScope.of(context);
    final order = scope.orders.place(scope.cart);
    scope.cart.clear();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => OrderConfirmedScreen(order: order)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = ShopScope.of(context).cart;
    final total = cart.totalCents;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: PageBody(
          gap: 20,
          children: [
            Row(
              children: [
                RoundIconButton(
                  icon: Icons.chevron_left,
                  tooltip: 'Back to cart',
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: 12),
                Text('CHECKOUT', style: display(36)),
              ],
            ),
            _Steps(addressDone: _address != null),
            _AddressCard(
              address: _address,
              missing: _addressMissing,
              onEdit: _editAddress,
            ),
            Text('Payment method', style: body(16, weight: FontWeight.w700)),
            Panel(
              radius: 18,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final m in PayMethod.values)
                    _PayOption(
                      method: m,
                      selected: _pay == m,
                      divider: m != PayMethod.values.first,
                      onTap: () => setState(() => _pay = m),
                    ),
                ],
              ),
            ),
            if (_pay == PayMethod.card) _CardFields(formKey: _cardForm),
            Row(
              children: [
                const Icon(Icons.verified_user_outlined, size: 16, color: Pitch.muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Demo checkout: no payment is taken and no details are saved.',
                      style: body(13, color: Pitch.muted)),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: TotalBar(
        totalCents: total,
        action: PrimaryButton(
          label: _pay == PayMethod.card ? 'Pay ${formatPrice(total)}' : 'Place order',
          onPressed: cart.isEmpty ? null : _placeOrder,
        ),
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.addressDone});

  final bool addressDone;

  @override
  Widget build(BuildContext context) {
    Widget dot(Widget child, {required bool filled, required Color ring}) => Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: filled ? Pitch.floodlight : null,
            shape: BoxShape.circle,
            border: filled ? null : Border.all(color: ring, width: 2),
          ),
          child: child,
        );
    Widget bar(bool on) => Expanded(
          child: Container(height: 2, color: on ? Pitch.floodlight : Pitch.line),
        );
    final label = body(13, weight: FontWeight.w700);
    return Row(
      children: [
        dot(
          addressDone
              ? const Icon(Icons.check, size: 14, color: Pitch.black)
              : Text('1', style: label.copyWith(color: Pitch.floodlight)),
          filled: addressDone,
          ring: Pitch.floodlight,
        ),
        const SizedBox(width: 6),
        Text('Address', style: label.copyWith(color: Pitch.floodlight)),
        const SizedBox(width: 8),
        bar(addressDone),
        const SizedBox(width: 8),
        dot(Text('2', style: label.copyWith(color: Pitch.floodlight)),
            filled: false, ring: addressDone ? Pitch.floodlight : Pitch.lineStrong),
        const SizedBox(width: 6),
        Text('Payment', style: label),
        const SizedBox(width: 8),
        bar(false),
        const SizedBox(width: 8),
        dot(Text('3', style: label.copyWith(color: Pitch.muted)),
            filled: false, ring: Pitch.lineStrong),
        const SizedBox(width: 6),
        Text('Review', style: label.copyWith(color: Pitch.muted)),
      ],
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({required this.address, required this.missing, required this.onEdit});

  final Address? address;
  final bool missing;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final a = address;
    return Panel(
      radius: 18,
      borderColor: missing ? Pitch.flare : Pitch.line,
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.place_outlined, size: 22, color: Pitch.floodlight),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Deliver to', style: body(15, weight: FontWeight.w700)),
                Text(
                  a == null
                      ? 'Add the address for your delivery.'
                      : '${a.name}\n${a.street}, ${a.city}, ${a.postcode}',
                  style: body(14, color: missing ? Pitch.flare : Pitch.muted),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onEdit,
            child: Text(a == null ? 'Add' : 'Edit',
                style: body(14, weight: FontWeight.w700, color: Pitch.floodlight)),
          ),
        ],
      ),
    );
  }
}

class _AddressSheet extends StatefulWidget {
  const _AddressSheet({this.initial});

  final Address? initial;

  @override
  State<_AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends State<_AddressSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _street = TextEditingController(text: widget.initial?.street);
  late final _city = TextEditingController(text: widget.initial?.city);
  late final _postcode = TextEditingController(text: widget.initial?.postcode);

  @override
  void dispose() {
    for (final c in [_name, _street, _city, _postcode]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v, String what) =>
      (v == null || v.trim().isEmpty) ? 'Enter your $what' : null;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 24),
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('DELIVERY ADDRESS', style: display(28)),
              const SizedBox(height: 14),
              _LabeledField(
                label: 'Full name',
                controller: _name,
                validator: (v) => _required(v, 'name'),
                autofill: AutofillHints.name,
              ),
              const SizedBox(height: 12),
              _LabeledField(
                label: 'Street address',
                controller: _street,
                validator: (v) => _required(v, 'street address'),
                autofill: AutofillHints.streetAddressLine1,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: _LabeledField(
                      label: 'City',
                      controller: _city,
                      validator: (v) => _required(v, 'city'),
                      autofill: AutofillHints.addressCity,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: _LabeledField(
                      label: 'Postcode',
                      controller: _postcode,
                      validator: (v) => _required(v, 'postcode'),
                      autofill: AutofillHints.postalCode,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Save address',
                onPressed: () {
                  if (!_form.currentState!.validate()) return;
                  Navigator.pop(
                    context,
                    Address(_name.text.trim(), _street.text.trim(), _city.text.trim(),
                        _postcode.text.trim()),
                  );
                },
              ),
            ],
          ),
        ),
      );
}

class _PayOption extends StatelessWidget {
  const _PayOption({
    required this.method,
    required this.selected,
    required this.divider,
    required this.onTap,
  });

  final PayMethod method;
  final bool selected;
  final bool divider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              border: divider ? const Border(top: BorderSide(color: Pitch.line)) : null,
            ),
            child: Row(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: selected ? Pitch.floodlight : Pitch.lineStrong, width: 2),
                  ),
                  child: selected
                      ? const CircleAvatar(radius: 5, backgroundColor: Pitch.floodlight)
                      : null,
                ),
                const SizedBox(width: 12),
                Icon(method.icon, size: 22, color: Pitch.muted),
                const SizedBox(width: 12),
                Expanded(
                    child: Text(method.label, style: body(15, weight: FontWeight.w700))),
                Text(method.hint, style: body(13, color: Pitch.muted)),
              ],
            ),
          ),
        ),
      );
}

class _CardFields extends StatelessWidget {
  const _CardFields({required this.formKey});

  final GlobalKey<FormState> formKey;

  @override
  Widget build(BuildContext context) => Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _LabeledField(
              label: 'Card number',
              hint: '1234 5678 9012 3456',
              keyboard: TextInputType.number,
              formatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                LengthLimitingTextInputFormatter(23),
              ],
              autofill: AutofillHints.creditCardNumber,
              suffix: const Icon(Icons.lock_outline, size: 18, color: Pitch.muted),
              validator: (v) {
                final digits = (v ?? '').replaceAll(' ', '');
                return digits.length < 12 || digits.length > 19
                    ? 'Enter the card number'
                    : null;
              },
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _LabeledField(
                    label: 'Expiry date',
                    hint: 'MM / YY',
                    keyboard: TextInputType.datetime,
                    formatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9/ ]')),
                      LengthLimitingTextInputFormatter(7),
                    ],
                    autofill: AutofillHints.creditCardExpirationDate,
                    validator: (v) {
                      final m = RegExp(r'^\s*(\d{2})\s*/\s*(\d{2})\s*$').firstMatch(v ?? '');
                      final month = int.tryParse(m?.group(1) ?? '');
                      return month == null || month < 1 || month > 12
                          ? 'Use MM / YY'
                          : null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _LabeledField(
                    label: 'Security code',
                    hint: 'CVC',
                    keyboard: TextInputType.number,
                    obscure: true,
                    formatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                    autofill: AutofillHints.creditCardSecurityCode,
                    validator: (v) =>
                        (v ?? '').length < 3 ? 'Enter the 3 or 4 digits' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _LabeledField(
              label: 'Name on card',
              hint: 'As shown on the card',
              autofill: AutofillHints.creditCardName,
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Enter the name on the card' : null,
            ),
          ],
        ),
      );
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    this.controller,
    this.hint,
    this.validator,
    this.keyboard,
    this.formatters,
    this.autofill,
    this.suffix,
    this.obscure = false,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboard;
  final List<TextInputFormatter>? formatters;
  final String? autofill;
  final Widget? suffix;
  final bool obscure;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: body(13, color: Pitch.muted, weight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            key: ValueKey('field:$label'),
            controller: controller,
            validator: validator,
            keyboardType: keyboard,
            inputFormatters: formatters,
            obscureText: obscure,
            autofillHints: autofill == null ? null : [autofill!],
            style: body(16),
            decoration: InputDecoration(hintText: hint, suffixIcon: suffix),
          ),
        ],
      );
}
