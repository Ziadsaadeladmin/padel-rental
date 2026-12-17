import 'package:cloud_firestore/cloud_firestore.dart';

import 'cart.dart';
import 'models.dart';
import 'sample_gear.dart';

/// A problem the user can act on; [message] is shown as is.
class StoreException implements Exception {
  const StoreException(this.message);
  final String message;
  @override
  String toString() => message;
}

class StoreService {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _equipment =>
      _db.collection('equipment');
  CollectionReference<Map<String, dynamic>> get _rentals =>
      _db.collection('rentals');

  Future<void> addCategories(Iterable<String> names) {
    final batch = _db.batch();
    for (final name in names) {
      batch.set(_db.collection('categories').doc(), {'name': name});
    }
    return batch.commit();
  }

  /// Adds the example products, with any category they need, all or nothing.
  Future<void> addSampleGear(List<Category> existing) {
    final batch = _db.batch();
    final ids = {for (final c in existing) c.name: c.id};
    for (final name in starterCategories) {
      if (ids.containsKey(name)) continue;
      final ref = _db.collection('categories').doc();
      batch.set(ref, {'name': name});
      ids[name] = ref.id;
    }
    for (final e in sampleGear) {
      batch.set(_equipment.doc(), {
        ...e.toMap(),
        'categoryId': ids[e.categoryId],
      });
    }
    return batch.commit();
  }

  Future<void> addEquipment(Equipment e) => _equipment.add(e.toMap());

  /// Leaves stock alone unless the owner changed it, so saving a new price
  /// cannot undo a rental made while the form was open.
  Future<void> updateEquipment(Equipment before, Equipment after) {
    final data = after.toMap();
    if (before.availableQuantity == after.availableQuantity) {
      data.remove('availableQuantity');
    }
    return _equipment.doc(before.id).update(data);
  }

  Future<void> deleteEquipment(String id) => _equipment.doc(id).delete();

  /// Reserves stock and records the rental together, or does neither.
  Future<void> submitRental({
    required AppUser user,
    required List<CartLine> lines,
    required int days,
    required double expectedTotal,
  }) {
    final rentalRef = _rentals.doc();
    return _db.runTransaction((tx) async {
      final fresh = <CartLine>[];
      for (final line in lines) {
        final snap = await tx.get(_equipment.doc(line.equipment.id));
        final data = snap.data();
        if (data == null) {
          throw StoreException(
            '${line.equipment.name} is no longer offered. Remove it to continue.',
          );
        }
        final current = Equipment.fromMap(snap.id, data);
        if (current.availableQuantity < line.quantity) {
          throw StoreException(
            'Only ${current.availableQuantity} of ${current.name} left. '
            'Lower the quantity to continue.',
          );
        }
        fresh.add(CartLine(current, line.quantity));
      }

      final total = roundMoney(
        fresh.fold(0.0, (acc, line) => acc + line.perDay) * days,
      );
      if (total != expectedTotal) {
        throw const StoreException(
          'A price just changed. Check the new total and submit again.',
        );
      }

      tx.set(rentalRef, {
        'userId': user.id,
        'customerName': user.name,
        'items': [
          for (final line in fresh)
            RentalItem(
              equipmentId: line.equipment.id,
              name: line.equipment.name,
              pricePerDay: line.equipment.pricePerDay,
              quantity: line.quantity,
            ).toMap(),
        ],
        // Same numbers keyed by id: security rules cannot loop over a list.
        'quantities': {
          for (final line in fresh) line.equipment.id: line.quantity,
        },
        'days': days,
        'total': total,
        'rentedAt': FieldValue.serverTimestamp(),
        'returnedAt': null,
      });
      for (final line in fresh) {
        tx.update(_equipment.doc(line.equipment.id), {
          'availableQuantity': line.equipment.availableQuantity - line.quantity,
          'lastRentalId': rentalRef.id,
        });
      }
    });
  }

  /// Puts the pieces back in stock. Safe to call twice.
  Future<void> markReturned(Rental rental) => _db.runTransaction((tx) async {
    final rentalRef = _rentals.doc(rental.id);
    final snap = await tx.get(rentalRef);
    if (snap.data()?['returnedAt'] != null) return;

    final existing = <RentalItem>[];
    for (final item in rental.items) {
      final equipment = await tx.get(_equipment.doc(item.equipmentId));
      if (equipment.exists) existing.add(item);
    }
    tx.update(rentalRef, {'returnedAt': FieldValue.serverTimestamp()});
    for (final item in existing) {
      tx.update(_equipment.doc(item.equipmentId), {
        'availableQuantity': FieldValue.increment(item.quantity),
      });
    }
  });

  /// Newest first. Sorted here so no composite index has to be deployed.
  Stream<List<Rental>> rentalsOf(String userId) => _rentals
      .where('userId', isEqualTo: userId)
      .snapshots()
      .map((s) => _parse(s)..sort((a, b) => b.rentedAt.compareTo(a.rentedAt)));

  /// Oldest first, so the rentals due soonest tend to be on top.
  Stream<List<Rental>> activeRentals() => _rentals
      .where('returnedAt', isNull: true)
      .snapshots()
      .map((s) => _parse(s)..sort((a, b) => a.dueAt.compareTo(b.dueAt)));

  Stream<List<Rental>> rentedOn(DateTime day) => _onDay('rentedAt', day);
  Stream<List<Rental>> returnedOn(DateTime day) => _onDay('returnedAt', day);

  Stream<List<Rental>> _onDay(String field, DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day + 1);
    return _rentals
        .where(field, isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where(field, isLessThan: Timestamp.fromDate(end))
        .orderBy(field)
        .snapshots()
        .map(_parse);
  }

  List<Rental> _parse(QuerySnapshot<Map<String, dynamic>> s) => [
    for (final d in s.docs) Rental.fromMap(d.id, d.data()),
  ];
}
