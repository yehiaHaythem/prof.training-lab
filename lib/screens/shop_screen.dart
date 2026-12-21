import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../models/jersey.dart';
import '../models/shop.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import 'product_screen.dart';

enum SortOrder {
  popular('Popular'),
  priceLow('Price: low to high'),
  priceHigh('Price: high to low'),
  name('Team name');

  const SortOrder(this.label);
  final String label;
}

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final _search = TextEditingController();
  SortOrder _sort = SortOrder.popular;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Jersey> _visible(KitCategory? category) {
    final q = _search.text.trim().toLowerCase();
    final list = catalog.where((j) {
      if (category != null && j.category != category) return false;
      if (q.isEmpty) return true;
      return '${j.team} ${j.kit} ${j.category.label}'.toLowerCase().contains(q);
    }).toList();
    switch (_sort) {
      case SortOrder.popular:
        list.sort((a, b) => b.reviews.compareTo(a.reviews));
      case SortOrder.priceLow:
        list.sort((a, b) => a.priceCents.compareTo(b.priceCents));
      case SortOrder.priceHigh:
        list.sort((a, b) => b.priceCents.compareTo(a.priceCents));
      case SortOrder.name:
        list.sort((a, b) => a.team.compareTo(b.team));
    }
    return list;
  }

  Future<void> _pickSort() async {
    final picked = await showModalBottomSheet<SortOrder>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text('SORT KITS', style: display(28)),
            ),
            for (final s in SortOrder.values)
              ListTile(
                title: Text(s.label, style: body(16, weight: FontWeight.w600)),
                trailing: s == _sort
                    ? const Icon(Icons.check, color: Pitch.floodlight)
                    : null,
                onTap: () => Navigator.pop(context, s),
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _sort = picked);
  }

  @override
  Widget build(BuildContext context) {
    final scope = ShopScope.of(context);
    final category = scope.shell.shopCategory;
    final kits = _visible(category);
    return LayoutBuilder(builder: (context, box) {
      final side = math.max(20.0, (box.maxWidth - 1100) / 2);
      return CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(side, 24, side, 16),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    Expanded(child: Text('THE KIT ROOM', style: display(38))),
                    RoundIconButton(
                      icon: Icons.shopping_bag_outlined,
                      tooltip: 'Cart',
                      badge: scope.cart.itemCount,
                      onPressed: () => scope.shell.go(AppTab.cart),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _search,
                        onChanged: (_) => setState(() {}),
                        style: body(16),
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Search teams',
                          prefixIcon: const Icon(Icons.search, color: Pitch.muted),
                          suffixIcon: _search.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear search',
                                  icon: const Icon(Icons.close, color: Pitch.muted),
                                  onPressed: () => setState(_search.clear),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Tooltip(
                      message: 'Sort',
                      child: Material(
                        color: Pitch.floodlight,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: _pickSort,
                          child: const SizedBox.square(
                            dimension: 50,
                            child: Icon(Icons.tune, color: Pitch.black),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final c in <KitCategory?>[null, ...KitCategory.values]) ...[
                        if (c != null) const SizedBox(width: 8),
                        ChoicePill(
                          label: c?.label ?? 'All',
                          selected: c == category,
                          onTap: () => scope.shell.setShopCategory(c),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text('${kits.length} kits', style: body(14, color: Pitch.muted)),
                    ),
                    InkWell(
                      onTap: _pickSort,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Row(
                          children: [
                            Text('Sort: ${_sort.label}',
                                style: body(14, weight: FontWeight.w600)),
                            const Icon(Icons.expand_more, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (kits.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Text('NO KITS FOUND', style: display(30)),
                    const SizedBox(height: 8),
                    Text('Try another team or category.',
                        style: body(15, color: Pitch.muted)),
                    const SizedBox(height: 16),
                    GhostButton(
                      label: 'Show all kits',
                      height: 44,
                      onPressed: () {
                        _search.clear();
                        scope.shell.setShopCategory(null);
                      },
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(side, 0, side, 24),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 230,
                  mainAxisExtent: 256,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: kits.length,
                itemBuilder: (context, i) => KitCard(kits[i]),
              ),
            ),
        ],
      );
    });
  }
}

class KitCard extends StatelessWidget {
  const KitCard(this.jersey, {super.key});

  final Jersey jersey;

  @override
  Widget build(BuildContext context) => Material(
        color: Pitch.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Pitch.line),
        ),
        child: Stack(
          children: [
            InkWell(
              onTap: () => openProduct(context, jersey),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: KitTile(jersey, radius: 0, padding: 14)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          jersey.kit.toUpperCase(),
                          style: eyebrow(color: Pitch.muted).copyWith(letterSpacing: 1),
                        ),
                        Text(
                          jersey.team,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: body(16, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  children: [
                                    Text(formatPrice(jersey.priceCents),
                                        style: display(24, color: Pitch.floodlight)),
                                    if (jersey.onSale) ...[
                                      const SizedBox(width: 6),
                                      Text(
                                        formatPrice(jersey.wasCents!),
                                        style: body(12, color: Pitch.muted).copyWith(
                                          decoration: TextDecoration.lineThrough,
                                          decorationColor: Pitch.muted,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            RatingLabel(jersey),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(top: 8, right: 8, child: HeartButton(jersey)),
          ],
        ),
      );
}
