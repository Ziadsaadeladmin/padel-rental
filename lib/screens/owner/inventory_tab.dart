import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/catalog.dart';
import '../../data/models.dart';
import '../../data/store_service.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../../widgets/skeletons.dart';
import 'equipment_form.dart';

void openEquipmentForm(BuildContext context, [Equipment? equipment]) {
  if (context.read<Catalog>().categories.isEmpty) {
    showMessage(context, 'Create a category first, then add equipment to it.');
    return;
  }
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => EquipmentForm(equipment: equipment),
    ),
  );
}

class InventoryTab extends StatelessWidget {
  const InventoryTab({super.key});

  Future<void> _delete(BuildContext context, Equipment e) async {
    final store = context.read<StoreService>();
    final agreed = await confirm(
      context,
      title: 'Delete ${e.name}?',
      body: 'Players will no longer see it. Past rentals stay in your reports.',
      action: 'Delete',
    );
    if (!agreed) return;
    try {
      await store.deleteEquipment(e.id);
    } catch (error) {
      if (context.mounted) showMessage(context, errorText(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<Catalog>();
    if (catalog.error != null) {
      return EmptyState(
        icon: Icons.cloud_off,
        message: errorText(catalog.error!),
      );
    }
    if (catalog.loading) {
      return const ListSkeleton();
    }
    if (catalog.equipment.isEmpty) {
      return EmptyState(
        icon: Icons.inventory_2_outlined,
        message:
            'No equipment yet. Add your own, or start with ten examples '
            'you can edit or delete.',
        action: AsyncButton(
          label: 'Add sample gear',
          onPressed: () =>
              context.read<StoreService>().addSampleGear(catalog.categories),
        ),
      );
    }
    return ContentWidth(
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        itemCount: catalog.equipment.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final e = catalog.equipment[i];
          return _EquipmentRow(
            equipment: e,
            categoryName: catalog.categoryName(e.categoryId),
            onEdit: () => openEquipmentForm(context, e),
            onDelete: () => _delete(context, e),
          );
        },
      ),
    );
  }
}

class _EquipmentRow extends StatelessWidget {
  const _EquipmentRow({
    required this.equipment,
    required this.categoryName,
    required this.onEdit,
    required this.onDelete,
  });

  final Equipment equipment;
  final String categoryName;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox.square(
                  dimension: 68,
                  child: EquipmentImage(
                    equipment: equipment,
                    categoryName: categoryName,
                    iconSize: 30,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(equipment.name, style: text.titleMedium),
                    Text(
                      '$categoryName, ${money(equipment.pricePerDay)} per day',
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    StockPill(equipment),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Delete ${equipment.name}',
                icon: const Icon(Icons.delete_outline, color: AppColors.muted),
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
