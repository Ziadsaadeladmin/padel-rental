import 'package:cloud_firestore/cloud_firestore.dart';

double roundMoney(double value) => (value * 100).round() / 100;

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.birthdate,
    required this.isOwner,
  });

  final String id;
  final String name;
  final String email;
  final DateTime? birthdate;
  final bool isOwner;

  factory AppUser.fromMap(String id, Map<String, dynamic> map) => AppUser(
    id: id,
    name: map['name'] as String? ?? '',
    email: map['email'] as String? ?? '',
    birthdate: (map['birthdate'] as Timestamp?)?.toDate(),
    isOwner: map['role'] == 'owner',
  );
}

class Category {
  const Category({required this.id, required this.name});

  final String id;
  final String name;

  factory Category.fromMap(String id, Map<String, dynamic> map) =>
      Category(id: id, name: map['name'] as String? ?? '');
}

class Equipment {
  const Equipment({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.barcode,
    required this.pricePerDay,
    required this.availableQuantity,
    required this.imageUrl,
  });

  final String id;
  final String name;
  final String description;
  final String categoryId;
  final String barcode;
  final double pricePerDay;
  final int availableQuantity;
  final String imageUrl;

  bool get inStock => availableQuantity > 0;

  factory Equipment.fromMap(String id, Map<String, dynamic> map) => Equipment(
    id: id,
    name: map['name'] as String? ?? '',
    description: map['description'] as String? ?? '',
    categoryId: map['categoryId'] as String? ?? '',
    barcode: map['barcode'] as String? ?? '',
    pricePerDay: (map['pricePerDay'] as num? ?? 0).toDouble(),
    availableQuantity: (map['availableQuantity'] as num? ?? 0).toInt(),
    imageUrl: map['imageUrl'] as String? ?? '',
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'description': description,
    'categoryId': categoryId,
    'barcode': barcode,
    'pricePerDay': pricePerDay,
    'availableQuantity': availableQuantity,
    'imageUrl': imageUrl,
  };
}

/// Name and price are copied at rental time so later edits never rewrite history.
class RentalItem {
  const RentalItem({
    required this.equipmentId,
    required this.name,
    required this.pricePerDay,
    required this.quantity,
  });

  final String equipmentId;
  final String name;
  final double pricePerDay;
  final int quantity;

  factory RentalItem.fromMap(Map<String, dynamic> map) => RentalItem(
    equipmentId: map['equipmentId'] as String,
    name: map['name'] as String? ?? '',
    pricePerDay: (map['pricePerDay'] as num? ?? 0).toDouble(),
    quantity: (map['quantity'] as num? ?? 0).toInt(),
  );

  Map<String, dynamic> toMap() => {
    'equipmentId': equipmentId,
    'name': name,
    'pricePerDay': pricePerDay,
    'quantity': quantity,
  };
}

class Rental {
  const Rental({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.items,
    required this.days,
    required this.total,
    required this.rentedAt,
    required this.returnedAt,
  });

  final String id;
  final String userId;
  final String customerName;
  final List<RentalItem> items;
  final int days;
  final double total;
  final DateTime rentedAt;
  final DateTime? returnedAt;

  bool get isReturned => returnedAt != null;
  DateTime get dueAt => rentedAt.add(Duration(days: days));
  bool get isOverdue => !isReturned && DateTime.now().isAfter(dueAt);

  factory Rental.fromMap(String id, Map<String, dynamic> map) => Rental(
    id: id,
    userId: map['userId'] as String? ?? '',
    customerName: map['customerName'] as String? ?? '',
    items: [
      for (final item in map['items'] as List? ?? const [])
        RentalItem.fromMap(Map<String, dynamic>.from(item as Map)),
    ],
    days: (map['days'] as num? ?? 1).toInt(),
    total: (map['total'] as num? ?? 0).toDouble(),
    // Null only for the instant before the server timestamp arrives.
    rentedAt: (map['rentedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    returnedAt: (map['returnedAt'] as Timestamp?)?.toDate(),
  );
}
