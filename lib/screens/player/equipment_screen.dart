import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/cart.dart';
import '../../data/catalog.dart';
import '../../theme.dart';
import '../../widgets/brand.dart';
import '../../widgets/common.dart';

class EquipmentScreen extends StatefulWidget {
  const EquipmentScreen({super.key, required this.equipmentId});

  final String equipmentId;

  @override
  State<EquipmentScreen> createState() => _EquipmentScreenState();
}

class _EquipmentScreenState extends State<EquipmentScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<Catalog>();
    final cart = context.watch<Cart>();
    final e = catalog.byId(widget.equipmentId);
    if (e == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.search_off,
          message: 'This equipment is no longer offered.',
        ),
      );
    }
    final text = Theme.of(context).textTheme;
    final category = catalog.categoryName(e.categoryId);
    final inCart = cart.quantityOf(e.id);
    final canAdd = e.availableQuantity - inCart;
    final quantity = canAdd < 1 ? 0 : _quantity.clamp(1, canAdd);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 300,
            automaticallyImplyLeading: false,
            leading: Center(
              child: IconButton.filled(
                tooltip: 'Back',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.ink,
                ),
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: EquipmentImage(
                equipment: e,
                categoryName: category,
                iconSize: 120,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: ContentWidth(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Headline(e.name, size: 22),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [Pill(category), StockPill(e)],
                    ),
                    if (e.description.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text(e.description, style: text.bodyLarge),
                    ],
                    if (canAdd > 0) ...[
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          Expanded(
                            child: Text('Quantity', style: text.titleMedium),
                          ),
                          QuantityStepper(
                            value: quantity,
                            min: 1,
                            max: canAdd,
                            onChanged: (v) => setState(() => _quantity = v),
                          ),
                        ],
                      ),
                    ],
                    if (inCart > 0) ...[
                      const SizedBox(height: 12),
                      Text(
                        '${plural(inCart, 'piece')} already in your cart',
                        style: text.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ColoredBox(
        color: Colors.white,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Headline(
                        money(e.pricePerDay * (quantity < 1 ? 1 : quantity)),
                        size: 18,
                      ),
                      Text('per day', style: text.bodySmall),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: canAdd > 0
                      ? () {
                          cart.setQuantity(e, inCart + quantity);
                          showMessage(context, 'Added $quantity × ${e.name}');
                          Navigator.pop(context);
                        }
                      : null,
                  child: ButtonLabel(
                    canAdd > 0
                        ? 'Add to cart'
                        : e.inStock
                        ? 'All in your cart'
                        : 'Out of stock',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
