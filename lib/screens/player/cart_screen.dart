import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/cart.dart';
import '../../data/catalog.dart';
import '../../data/models.dart';
import '../../data/store_service.dart';
import '../../theme.dart';
import '../../widgets/brand.dart';
import '../../widgets/common.dart';
import '../../widgets/skeletons.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({
    super.key,
    required this.user,
    required this.onBrowse,
    required this.onSubmitted,
  });

  final AppUser user;
  final VoidCallback onBrowse;
  final VoidCallback onSubmitted;

  Future<void> _submit(BuildContext context) async {
    final cart = context.read<Cart>();
    final store = context.read<StoreService>();
    final equipment = context.read<Catalog>().equipment;
    final lines = cart.lines(equipment);
    final total = cart.total(equipment);
    final days = cart.days;
    final pieces = lines.fold(0, (sum, l) => sum + l.quantity);
    final agreed = await confirm(
      context,
      title: 'Submit this rental?',
      body:
          '${plural(pieces, 'piece')} for ${plural(days, 'day')}, '
          '${money(total)} in total.',
      action: 'Submit rental',
    );
    if (!agreed || !context.mounted) return;
    await withLoading(
      context,
      'Reserving your gear',
      () => store.submitRental(
        user: user,
        lines: lines,
        days: days,
        expectedTotal: total,
      ),
    );
    cart.clear();
    onSubmitted();
    if (context.mounted) showMessage(context, 'Rental submitted');
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<Cart>();
    final catalog = context.watch<Catalog>();
    final lines = cart.lines(catalog.equipment);
    if (catalog.loading && cart.pieceCount > 0) return const ListSkeleton();
    if (lines.isEmpty) {
      return EmptyState(
        icon: Icons.shopping_bag_outlined,
        message: 'Your cart is empty. Pick some gear for your next game.',
        action: FilledButton(
          onPressed: onBrowse,
          child: const ButtonLabel('Browse gear'),
        ),
      );
    }
    final text = Theme.of(context).textTheme;
    final short = lines.any((l) => l.quantity > l.equipment.availableQuantity);
    final dueBack = DateTime.now().add(Duration(days: cart.days));
    return Column(
      children: [
        Expanded(
          child: ContentWidth(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: lines.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _CartTile(
                line: lines[i],
                categoryName: catalog.categoryName(
                  lines[i].equipment.categoryId,
                ),
              ),
            ),
          ),
        ),
        DecoratedBox(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ContentWidth(
            shrinkHeight: true,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Rental days', style: text.titleMedium),
                            Text(
                              'Due back ${formatDay(dueBack)}',
                              style: text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      QuantityStepper(
                        value: cart.days,
                        min: 1,
                        max: Cart.maxDays,
                        onChanged: (v) => cart.days = v,
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Divider(),
                  ),
                  Row(
                    children: [
                      Expanded(child: Text('Total', style: text.titleLarge)),
                      Headline(money(cart.total(catalog.equipment)), size: 22),
                    ],
                  ),
                  const SizedBox(height: 14),
                  AsyncButton(
                    label: 'Submit rental',
                    onPressed: short ? null : () => _submit(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({required this.line, required this.categoryName});

  final CartLine line;
  final String categoryName;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cart = context.read<Cart>();
    final e = line.equipment;
    final short = line.quantity > e.availableQuantity;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox.square(
                dimension: 84,
                child: EquipmentImage(
                  equipment: e,
                  categoryName: categoryName,
                  iconSize: 36,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(e.name, style: text.titleMedium),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove ${e.name}',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.close, color: AppColors.muted),
                        onPressed: () => cart.remove(e.id),
                      ),
                    ],
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      runSpacing: 8,
                      children: [
                        SizedBox(
                          width: 96,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Headline(money(line.perDay), size: 14),
                              Text('per day', style: text.bodySmall),
                            ],
                          ),
                        ),
                        QuantityStepper(
                          value: line.quantity,
                          min: 1,
                          max: e.availableQuantity,
                          onChanged: (v) => cart.setQuantity(e, v),
                        ),
                      ],
                    ),
                  ),
                  if (short)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        e.inStock
                            ? 'Only ${e.availableQuantity} left. Lower the quantity.'
                            : 'Out of stock. Remove it to continue.',
                        style: text.bodySmall?.copyWith(
                          color: AppColors.danger,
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
