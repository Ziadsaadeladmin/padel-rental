import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models.dart';
import '../../data/store_service.dart';
import '../../widgets/account_button.dart';
import '../../widgets/brand.dart';
import '../../widgets/common.dart';
import '../../widgets/skeletons.dart';
import 'categories_tab.dart';
import 'inventory_tab.dart';
import 'report_tab.dart';

class OwnerHome extends StatefulWidget {
  const OwnerHome({super.key, required this.user});

  final AppUser user;

  @override
  State<OwnerHome> createState() => _OwnerHomeState();
}

class _OwnerHomeState extends State<OwnerHome> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Headline(
        size: 18,
        const [
          'Equipment',
          'Categories',
          'Out on rental',
          'Daily report',
        ][_tab],
      ),
      actions: [
        AccountButton(user: widget.user),
        const SizedBox(width: 12),
      ],
    ),
    body: IndexedStack(
      index: _tab,
      children: const [
        InventoryTab(),
        CategoriesTab(),
        _ActiveRentals(),
        ReportTab(),
      ],
    ),
    floatingActionButton: switch (_tab) {
      0 => FloatingActionButton.extended(
        onPressed: () => openEquipmentForm(context),
        icon: const Icon(Icons.add),
        label: const ButtonLabel('Add equipment'),
      ),
      1 => FloatingActionButton.extended(
        onPressed: () => showAddCategory(context),
        icon: const Icon(Icons.add),
        label: const ButtonLabel('Add category'),
      ),
      _ => null,
    },
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (i) {
        // A leftover message would cover the next tab's buttons.
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        setState(() => _tab = i);
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.inventory_2_outlined),
          selectedIcon: Icon(Icons.inventory_2),
          label: 'Equipment',
        ),
        NavigationDestination(
          icon: Icon(Icons.category_outlined),
          selectedIcon: Icon(Icons.category),
          label: 'Categories',
        ),
        NavigationDestination(
          icon: Icon(Icons.assignment_return_outlined),
          selectedIcon: Icon(Icons.assignment_return),
          label: 'Rentals',
        ),
        NavigationDestination(
          icon: Icon(Icons.bar_chart_outlined),
          selectedIcon: Icon(Icons.bar_chart),
          label: 'Report',
        ),
      ],
    ),
  );
}

class _ActiveRentals extends StatelessWidget {
  const _ActiveRentals();

  Future<void> _return(BuildContext context, Rental rental) async {
    final store = context.read<StoreService>();
    final pieces = rental.items.fold(0, (sum, i) => sum + i.quantity);
    final agreed = await confirm(
      context,
      title: 'Mark as returned?',
      body:
          '${plural(pieces, 'piece')} from ${rental.customerName} '
          'will go back in stock.',
      action: 'Mark returned',
    );
    if (!agreed || !context.mounted) return;
    await withLoading(
      context,
      'Checking gear back in',
      () => store.markReturned(rental),
    );
  }

  @override
  Widget build(BuildContext context) => StreamView<List<Rental>>(
    create: () => context.read<StoreService>().activeRentals(),
    loading: const TicketSkeleton(),
    builder: (context, rentals) => rentals.isEmpty
        ? const EmptyState(
            icon: Icons.assignment_turned_in_outlined,
            message: 'Everything is back. No equipment is out on rental.',
          )
        : ContentWidth(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final r in rentals)
                  RentalCard(
                    key: ValueKey(r.id),
                    rental: r,
                    showCustomer: true,
                    action: AsyncButton(
                      label: 'Mark returned',
                      onPressed: () => _return(context, r),
                    ),
                  ),
              ],
            ),
          ),
  );
}
