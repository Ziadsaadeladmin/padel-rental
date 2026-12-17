import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/catalog.dart';
import '../../data/sample_gear.dart';
import '../../data/store_service.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../../widgets/skeletons.dart';

Future<void> showAddCategory(BuildContext context) => showDialog<void>(
  context: context,
  builder: (_) => const _AddCategoryDialog(),
);

class CategoriesTab extends StatelessWidget {
  const CategoriesTab({super.key});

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
    if (catalog.categories.isEmpty) {
      return EmptyState(
        icon: Icons.category_outlined,
        message: 'Add your own categories, or start with the usual five.',
        action: AsyncButton(
          label: 'Add starter categories',
          onPressed: () =>
              context.read<StoreService>().addCategories(starterCategories),
        ),
      );
    }
    final text = Theme.of(context).textTheme;
    return ContentWidth(
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        itemCount: catalog.categories.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final c = catalog.categories[i];
          final items = catalog.equipment
              .where((e) => e.categoryId == c.id)
              .length;
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.tint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(categoryIcon(c.name), color: AppColors.cobalt),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(c.name, style: text.titleMedium)),
                  Text(plural(items, 'item'), style: text.bodySmall),
                  const SizedBox(width: 4),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AddCategoryDialog extends StatefulWidget {
  const _AddCategoryDialog();

  @override
  State<_AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<_AddCategoryDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final name = (value ?? '').trim().toLowerCase();
    if (name.isEmpty) return 'Enter a name';
    final taken = context.read<Catalog>().categories.any(
      (c) => c.name.toLowerCase() == name,
    );
    return taken ? 'This category already exists' : null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    try {
      await context.read<StoreService>().addCategories([_name.text.trim()]);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Add category'),
    content: Form(
      key: _form,
      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
      child: TextFormField(
        controller: _name,
        validator: _validate,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: 'Name', errorText: _error),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      AsyncButton(label: 'Add category', onPressed: _save),
    ],
  );
}
