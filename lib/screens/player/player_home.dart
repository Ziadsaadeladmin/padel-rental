import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/cart.dart';
import '../../data/models.dart';
import '../../data/store_service.dart';
import '../../widgets/account_button.dart';
import '../../widgets/brand.dart';
import '../../widgets/common.dart';
import '../../widgets/skeletons.dart';
import 'browse_screen.dart';
import 'cart_screen.dart';

class PlayerHome extends StatefulWidget {
  const PlayerHome({super.key, required this.user});

  final AppUser user;

  @override
  State<PlayerHome> createState() => _PlayerHomeState();
}

class _PlayerHomeState extends State<PlayerHome> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pieces = context.select<Cart, int>((c) => c.pieceCount);
    return Scaffold(
      // Browse draws its own cobalt header.
      appBar: _tab == 0
          ? null
          : AppBar(
              title: Headline(
                _tab == 1 ? 'Rental cart' : 'My rentals',
                size: 18,
              ),
              actions: [
                AccountButton(user: widget.user),
                const SizedBox(width: 12),
              ],
            ),
      body: IndexedStack(
        index: _tab,
        children: [
          BrowseScreen(user: widget.user),
          CartScreen(
            user: widget.user,
            onBrowse: () => setState(() => _tab = 0),
            onSubmitted: () => setState(() => _tab = 2),
          ),
          _MyRentals(userId: widget.user.id),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) {
          // A leftover message would cover the next tab's buttons.
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          setState(() => _tab = i);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Browse',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pieces > 0,
              label: Text('$pieces'),
              child: Icon(
                _tab == 1 ? Icons.shopping_bag : Icons.shopping_bag_outlined,
              ),
            ),
            label: 'Cart',
          ),
          const NavigationDestination(
            icon: Icon(Icons.confirmation_number_outlined),
            selectedIcon: Icon(Icons.confirmation_number),
            label: 'My rentals',
          ),
        ],
      ),
    );
  }
}

class _MyRentals extends StatelessWidget {
  const _MyRentals({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) => StreamView<List<Rental>>(
    create: () => context.read<StoreService>().rentalsOf(userId),
    loading: const TicketSkeleton(),
    builder: (context, rentals) => rentals.isEmpty
        ? const EmptyState(
            icon: Icons.confirmation_number_outlined,
            message: 'Rentals you submit will show up here.',
          )
        : ContentWidth(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [for (final r in rentals) RentalCard(rental: r)],
            ),
          ),
  );
}
