import 'package:flutter/foundation.dart';

import 'models.dart';

class CartLine {
  const CartLine(this.equipment, this.quantity);

  final Equipment equipment;
  final int quantity;

  double get perDay => equipment.pricePerDay * quantity;
}

/// Stores only ids and quantities; prices and stock always come from the
/// live catalogue so the total the player sees is current.
class Cart extends ChangeNotifier {
  static const maxDays = 30;

  final _quantities = <String, int>{};
  int _days = 1;

  int get days => _days;
  int get pieceCount => _quantities.values.fold(0, (a, b) => a + b);
  int quantityOf(String equipmentId) => _quantities[equipmentId] ?? 0;

  set days(int value) {
    _days = value.clamp(1, maxDays);
    notifyListeners();
  }

  /// Quantity is capped at the available stock; zero removes the item.
  void setQuantity(Equipment equipment, int quantity) {
    final capped = quantity.clamp(0, equipment.availableQuantity);
    if (capped == 0) {
      _quantities.remove(equipment.id);
    } else {
      _quantities[equipment.id] = capped;
    }
    notifyListeners();
  }

  void remove(String equipmentId) {
    _quantities.remove(equipmentId);
    notifyListeners();
  }

  void clear() {
    _quantities.clear();
    _days = 1;
    notifyListeners();
  }

  List<CartLine> lines(List<Equipment> catalog) => [
    for (final e in catalog)
      if (_quantities.containsKey(e.id)) CartLine(e, _quantities[e.id]!),
  ];

  double total(List<Equipment> catalog) => roundMoney(
    lines(catalog).fold(0.0, (acc, line) => acc + line.perDay) * _days,
  );
}
