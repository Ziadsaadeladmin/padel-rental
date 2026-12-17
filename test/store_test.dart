import 'package:flutter_test/flutter_test.dart';
import 'package:padel_rental/data/cart.dart';
import 'package:padel_rental/data/catalog.dart';
import 'package:padel_rental/data/models.dart';
import 'package:padel_rental/data/sample_gear.dart';

Equipment item(
  String id, {
  String name = 'Item',
  double price = 10,
  int stock = 5,
  String category = 'c1',
  String barcode = '',
}) => Equipment(
  id: id,
  name: name,
  description: '',
  categoryId: category,
  barcode: barcode,
  pricePerDay: price,
  availableQuantity: stock,
  imageUrl: '',
);

void main() {
  group('Cart', () {
    test('total covers every piece for every day', () {
      final racket = item('r', price: 150);
      final balls = item('b', price: 20.5);
      final cart = Cart()
        ..setQuantity(racket, 2)
        ..setQuantity(balls, 3)
        ..days = 2;
      expect(cart.pieceCount, 5);
      expect(cart.total([racket, balls]), 723);
    });

    test('total has no floating point residue', () {
      final a = item('a', price: 0.1);
      final cart = Cart()..setQuantity(a, 3);
      expect(cart.total([a]), 0.3);
    });

    test('quantity cannot exceed stock, and zero removes the item', () {
      final a = item('a', stock: 2);
      final cart = Cart()..setQuantity(a, 9);
      expect(cart.quantityOf('a'), 2);
      cart.setQuantity(a, 0);
      expect(cart.lines([a]), isEmpty);
    });

    test('total follows price changes and drops deleted equipment', () {
      final cart = Cart()
        ..setQuantity(item('a'), 1)
        ..setQuantity(item('b'), 1);
      expect(cart.total([item('a', price: 99)]), 99);
    });

    test('days stay within limits', () {
      final cart = Cart()..days = 0;
      expect(cart.days, 1);
      cart.days = 500;
      expect(cart.days, Cart.maxDays);
    });
  });

  group('Search', () {
    final all = [
      item('1', name: 'Pro Racket Red', barcode: '622100'),
      item('2', name: 'Court Shoes', category: 'c2'),
    ];
    String category(String id) => id == 'c1' ? 'Padel Rackets' : 'Shoes';
    List<String> ids(String q, {String? categoryId}) => [
      for (final e in searchEquipment(all, q, category, categoryId: categoryId))
        e.id,
    ];

    test('matches words in any order and any case', () {
      expect(ids('red RACKET'), ['1']);
    });
    test('matches category name and barcode', () {
      expect(ids('shoes'), ['2']);
      expect(ids('622100'), ['1']);
    });
    test('category filter narrows results', () {
      expect(ids('', categoryId: 'c2'), ['2']);
      expect(ids('racket', categoryId: 'c2'), isEmpty);
    });
  });

  test('sample gear has known categories and unique, scannable barcodes', () {
    final codes = sampleGear.map((e) => e.barcode).toSet();
    expect(codes, hasLength(sampleGear.length));
    for (final e in sampleGear) {
      expect(starterCategories, contains(e.categoryId));
      var sum = 0;
      for (var i = 0; i < 13; i++) {
        sum += int.parse(e.barcode[i]) * (i.isOdd ? 3 : 1);
      }
      expect(e.barcode, hasLength(13));
      expect(sum % 10, 0, reason: '${e.name} has a bad check digit');
    }
  });
}
