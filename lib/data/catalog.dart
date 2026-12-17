import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' hide Category;

import 'models.dart';

/// Live categories and equipment, shared by every screen while signed in.
class Catalog extends ChangeNotifier {
  Catalog() {
    _authSub = FirebaseAuth.instance.authStateChanges().listen(_onUser);
  }

  final _db = FirebaseFirestore.instance;
  late final StreamSubscription<User?> _authSub;
  final _subs = <StreamSubscription<Object?>>[];

  List<Category>? _categories;
  List<Equipment>? _equipment;
  Object? error;

  List<Category> get categories => _categories ?? const [];
  List<Equipment> get equipment => _equipment ?? const [];
  bool get loading => _categories == null || _equipment == null;

  void _onUser(User? user) {
    _cancel();
    _categories = null;
    _equipment = null;
    error = null;
    if (user != null) {
      _subs.add(
        _db.collection('categories').orderBy('name').snapshots().listen((s) {
          _categories = [
            for (final d in s.docs) Category.fromMap(d.id, d.data()),
          ];
          notifyListeners();
        }, onError: _onError),
      );
      _subs.add(
        _db.collection('equipment').orderBy('name').snapshots().listen((s) {
          _equipment = [
            for (final d in s.docs) Equipment.fromMap(d.id, d.data()),
          ];
          notifyListeners();
        }, onError: _onError),
      );
    }
    notifyListeners();
  }

  void _onError(Object e) {
    error = e;
    notifyListeners();
  }

  String categoryName(String id) =>
      categories.where((c) => c.id == id).firstOrNull?.name ?? 'Uncategorised';

  Equipment? byId(String id) => equipment.where((e) => e.id == id).firstOrNull;

  Equipment? byBarcode(String code) =>
      equipment.where((e) => e.barcode == code.trim()).firstOrNull;

  List<Equipment> search(String query, {String? categoryId}) =>
      searchEquipment(equipment, query, categoryName, categoryId: categoryId);

  void _cancel() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();
  }

  @override
  void dispose() {
    _cancel();
    _authSub.cancel();
    super.dispose();
  }
}

/// Every word must appear somewhere in the item, so "red racket" and
/// "racket red" find the same things.
List<Equipment> searchEquipment(
  List<Equipment> all,
  String query,
  String Function(String categoryId) categoryName, {
  String? categoryId,
}) {
  final words = query.toLowerCase().split(RegExp(r'\s+'))
    ..removeWhere((w) => w.isEmpty);
  return all.where((e) {
    if (categoryId != null && e.categoryId != categoryId) return false;
    final text =
        '${e.name} ${e.description} ${e.barcode} ${categoryName(e.categoryId)}'
            .toLowerCase();
    return words.every(text.contains);
  }).toList();
}
