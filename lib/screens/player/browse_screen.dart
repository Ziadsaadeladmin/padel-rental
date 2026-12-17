import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../data/cart.dart';
import '../../data/catalog.dart';
import '../../data/models.dart';
import '../../theme.dart';
import '../../widgets/account_button.dart';
import '../../widgets/brand.dart';
import '../../widgets/common.dart';
import '../../widgets/skeletons.dart';
import '../scanner_screen.dart';
import 'equipment_screen.dart';

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key, required this.user});

  final AppUser user;

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  final _query = TextEditingController();
  final _speech = SpeechToText();
  String? _categoryId;
  bool _listening = false;

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _speech.cancel();
    _query.dispose();
    super.dispose();
  }

  Future<void> _toggleVoice() async {
    if (_listening) {
      await _speech.stop();
      return;
    }
    var available = false;
    try {
      available = await _speech.initialize(
        onStatus: (status) {
          if (mounted) {
            setState(() => _listening = status == SpeechToText.listeningStatus);
          }
        },
        onError: (error) {
          if (!mounted) return;
          setState(() => _listening = false);
          // Android says "error_permission", browsers say "not-allowed".
          final denied =
              error.errorMsg.contains('permission') ||
              error.errorMsg.contains('not-allowed');
          showMessage(
            context,
            denied
                ? 'Allow microphone access in your settings to search by voice.'
                : 'Nothing heard. Tap the microphone to retry.',
          );
        },
      );
    } catch (_) {
      // Devices without a speech service throw instead of returning false.
    }
    if (!mounted) return;
    if (!available) {
      showMessage(
        context,
        'Voice search needs microphone access and a speech service.',
      );
      return;
    }
    await _speech.listen(
      onResult: (result) {
        if (mounted) _query.text = result.recognizedWords;
      },
    );
  }

  Future<void> _scan() async {
    final code = await scanBarcode(context);
    if (code == null || !mounted) return;
    final match = context.read<Catalog>().byBarcode(code);
    if (match == null) {
      showMessage(context, 'No equipment has barcode $code.');
    } else {
      _open(match);
    }
  }

  void _open(Equipment e) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => EquipmentScreen(equipmentId: e.id)),
  );

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<Catalog>();
    return Column(
      children: [
        _header(),
        Expanded(
          child: catalog.error != null
              ? EmptyState(
                  icon: Icons.cloud_off,
                  message: errorText(catalog.error!),
                )
              : CustomScrollView(slivers: _content(catalog)),
        ),
      ],
    );
  }

  Widget _header() {
    final firstName = widget.user.name.trim().split(' ').first;
    return ColoredBox(
      color: AppColors.cobalt,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Headline(
                      firstName.isEmpty ? 'Hey there' : 'Hey $firstName',
                      size: 20,
                      color: Colors.white,
                      maxLines: 1,
                    ),
                  ),
                  AccountButton(user: widget.user),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _query,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: _listening ? 'Listening…' : 'Search gear',
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_query.text.isNotEmpty)
                        IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close),
                          onPressed: _query.clear,
                        ),
                      IconButton(
                        tooltip: _listening
                            ? 'Stop listening'
                            : 'Search by voice',
                        color: _listening ? AppColors.danger : null,
                        icon: Icon(_listening ? Icons.mic : Icons.mic_none),
                        onPressed: _toggleVoice,
                      ),
                      IconButton(
                        tooltip: 'Scan a barcode',
                        icon: const Icon(Icons.qr_code_scanner),
                        onPressed: _scan,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(Catalog catalog) {
    final results = catalog.search(_query.text, categoryId: _categoryId);
    final text = Theme.of(context).textTheme;
    // Cards grow with the reader's text size instead of clipping it.
    final grid = SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 230,
      mainAxisExtent: 148 + MediaQuery.textScalerOf(context).scale(120),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
    );
    return [
      const SliverPadding(padding: EdgeInsets.only(top: 16)),
      SliverToBoxAdapter(
        child: catalog.loading
            ? const CategoryRowSkeleton()
            : _categories(catalog),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
        sliver: SliverToBoxAdapter(
          child: Row(
            children: [
              Expanded(
                child: Headline(
                  _categoryId == null
                      ? 'All gear'
                      : catalog.categoryName(_categoryId!),
                  color: AppColors.ink,
                ),
              ),
              if (!catalog.loading)
                Text(plural(results.length, 'item'), style: text.bodySmall),
            ],
          ),
        ),
      ),
      if (!catalog.loading && results.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            icon: Icons.search_off,
            message: catalog.equipment.isEmpty
                ? 'No equipment has been added yet.'
                : 'Nothing matches. Try fewer words or another category.',
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverGrid.builder(
            gridDelegate: grid,
            itemCount: catalog.loading ? 6 : results.length,
            itemBuilder: (context, i) => catalog.loading
                ? const Shimmer(child: ProductCardSkeleton())
                : _ProductCard(
                    equipment: results[i],
                    categoryName: catalog.categoryName(results[i].categoryId),
                    onTap: () => _open(results[i]),
                  ),
          ),
        ),
    ];
  }

  Widget _categories(Catalog catalog) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        _CategoryTile(
          icon: Icons.grid_view_outlined,
          label: 'All',
          selected: _categoryId == null,
          onTap: () => setState(() => _categoryId = null),
        ),
        for (final c in catalog.categories)
          _CategoryTile(
            icon: categoryIcon(c.name),
            label: c.name,
            selected: _categoryId == c.id,
            onTap: () => setState(() => _categoryId = c.id),
          ),
      ],
    ),
  );
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 76,
        child: Column(
          spacing: 6,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              width: 76,
              height: 60,
              decoration: BoxDecoration(
                color: selected ? AppColors.cobalt : AppColors.tint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: selected ? Colors.white : AppColors.cobalt,
              ),
            ),
            Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
      ),
    ),
  );
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.equipment,
    required this.categoryName,
    required this.onTap,
  });

  final Equipment equipment;
  final String categoryName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cart = context.watch<Cart>();
    final inCart = cart.quantityOf(equipment.id);
    final canAdd = inCart < equipment.availableQuantity;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: EquipmentImage(
                    equipment: equipment,
                    categoryName: categoryName,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                equipment.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall,
              ),
              const SizedBox(height: 4),
              Headline(money(equipment.pricePerDay), size: 14, maxLines: 1),
              Text('per day', style: text.bodySmall),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: StockPill(equipment),
                    ),
                  ),
                  IconButton.filled(
                    tooltip: canAdd
                        ? 'Add ${equipment.name} to cart'
                        : 'No more available',
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.cobalt,
                      foregroundColor: Colors.white,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                    ),
                    onPressed: canAdd
                        ? () {
                            cart.setQuantity(equipment, inCart + 1);
                            showMessage(
                              context,
                              '${equipment.name}: ${inCart + 1} in your cart',
                            );
                          }
                        : null,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
