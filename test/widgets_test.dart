import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padel_rental/data/models.dart';
import 'package:padel_rental/theme.dart';
import 'package:padel_rental/widgets/brand.dart';
import 'package:padel_rental/widgets/common.dart';
import 'package:padel_rental/widgets/skeletons.dart';

final rental = Rental(
  id: 'r',
  userId: 'u',
  customerName: 'A player with quite a long name',
  items: const [
    RentalItem(
      equipmentId: 'e',
      name: 'Control Racket',
      pricePerDay: 150,
      quantity: 2,
    ),
  ],
  days: 2,
  total: 12840.5,
  rentedAt: DateTime(2026, 1, 1),
  returnedAt: null,
);

void main() {
  // A small phone with large text is where layouts break first.
  final screens = <String, Widget>{
    'splash': const SplashView(),
    'start-up error': SplashView(message: 'No connection', onRetry: () {}),
    'list skeleton': const Scaffold(body: ListSkeleton()),
    'ticket skeleton': const Scaffold(body: TicketSkeleton()),
    'category skeleton': const Scaffold(body: CategoryRowSkeleton()),
    'rental ticket': Scaffold(
      body: ListView(
        children: [RentalCard(rental: rental, showCustomer: true)],
      ),
    ),
  };
  screens.forEach((name, screen) {
    testWidgets('$name fits a small phone with large text', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: screen));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('loading cover closes when the work fails', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            context = c;
            return const Text('cart');
          },
        ),
      ),
    );
    final work = withLoading<void>(context, 'Reserving your gear', () async {
      await Future<void>.delayed(const Duration(seconds: 1));
      throw const StoreFailure();
    });
    final failed = expectLater(work, throwsA(isA<StoreFailure>()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Reserving your gear'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await failed;
    await tester.pump();
    expect(find.text('Reserving your gear'), findsNothing);
    expect(find.text('cart'), findsOneWidget);
  });
}

class StoreFailure implements Exception {
  const StoreFailure();
}
