import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../data/catalog.dart';
import '../../data/models.dart';
import '../../data/store_service.dart';
import '../../widgets/brand.dart';
import '../../widgets/common.dart';
import '../scanner_screen.dart';

class EquipmentForm extends StatefulWidget {
  const EquipmentForm({super.key, this.equipment});

  /// Null when adding a new piece.
  final Equipment? equipment;

  @override
  State<EquipmentForm> createState() => _EquipmentFormState();
}

class _EquipmentFormState extends State<EquipmentForm> {
  final _form = GlobalKey<FormState>();
  late final _old = widget.equipment;
  late final _name = TextEditingController(text: _old?.name);
  late final _description = TextEditingController(text: _old?.description);
  late final _barcode = TextEditingController(text: _old?.barcode);
  late final _imageUrl = TextEditingController(text: _old?.imageUrl);
  late final _price = TextEditingController(
    text: _old?.pricePerDay.toString().replaceFirst(RegExp(r'\.0$'), ''),
  );
  late final _quantity = TextEditingController(
    text: _old?.availableQuantity.toString(),
  );
  late String? _categoryId = _old?.categoryId;

  @override
  void dispose() {
    for (final c in [
      _name,
      _description,
      _barcode,
      _imageUrl,
      _price,
      _quantity,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _scan() async {
    final code = await scanBarcode(context);
    if (code != null && mounted) _barcode.text = code;
  }

  String? _validateBarcode(String? value) {
    final code = (value ?? '').trim();
    if (code.isEmpty) return null;
    final other = context.read<Catalog>().byBarcode(code);
    return other == null || other.id == _old?.id
        ? null
        : '${other.name} already uses this barcode';
  }

  String? _validateUrl(String? value) {
    final text = (value ?? '').trim();
    return text.isEmpty || text.startsWith('https://')
        ? null
        : 'Use a link that starts with https://';
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final store = context.read<StoreService>();
    final navigator = Navigator.of(context);
    final next = Equipment(
      id: _old?.id ?? '',
      name: _name.text.trim(),
      description: _description.text.trim(),
      categoryId: _categoryId!,
      barcode: _barcode.text.trim(),
      pricePerDay: roundMoney(double.parse(_price.text)),
      availableQuantity: int.parse(_quantity.text),
      imageUrl: _imageUrl.text.trim(),
    );
    if (_old == null) {
      await store.addEquipment(next);
    } else {
      await store.updateEquipment(_old, next);
    }
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<Catalog>().categories;
    return Scaffold(
      appBar: AppBar(
        title: Headline(
          _old == null ? 'Add equipment' : 'Edit equipment',
          size: 18,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ContentWidth(
            maxWidth: 480,
            child: Form(
              key: _form,
              autovalidateMode: AutovalidateMode.onUserInteractionIfError,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  TextFormField(
                    controller: _name,
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Enter a name' : null,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Name'),
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: categories.any((c) => c.id == _categoryId)
                        ? _categoryId
                        : null,
                    items: [
                      for (final c in categories)
                        DropdownMenuItem(value: c.id, child: Text(c.name)),
                    ],
                    onChanged: (id) => _categoryId = id,
                    validator: (id) => id == null ? 'Choose a category' : null,
                    decoration: const InputDecoration(labelText: 'Category'),
                  ),
                  TextFormField(
                    controller: _price,
                    validator: (v) => (double.tryParse(v ?? '') ?? 0) > 0
                        ? null
                        : 'Enter a price above zero',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Rental price per day',
                      suffixText: currency,
                    ),
                  ),
                  TextFormField(
                    controller: _quantity,
                    validator: (v) => int.tryParse(v ?? '') == null
                        ? 'Enter how many are available'
                        : null,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Available quantity',
                      helperText: 'Pieces in the facility now, not counting rented ones',
                    ),
                  ),
                  TextFormField(
                    controller: _barcode,
                    validator: _validateBarcode,
                    decoration: InputDecoration(
                      labelText: 'Barcode (optional)',
                      suffixIcon: IconButton(
                        tooltip: 'Scan a barcode',
                        icon: const Icon(Icons.qr_code_scanner),
                        onPressed: _scan,
                      ),
                    ),
                  ),
                  TextFormField(
                    controller: _imageUrl,
                    validator: _validateUrl,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'Photo link (optional)',
                    ),
                  ),
                  TextFormField(
                    controller: _description,
                    minLines: 2,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                    ),
                  ),
                  AsyncButton(
                    label: _old == null ? 'Add equipment' : 'Save changes',
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
