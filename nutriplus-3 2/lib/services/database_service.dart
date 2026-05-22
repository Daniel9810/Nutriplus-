// lib/services/database_service.dart

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/food_entry.dart';

class DatabaseService extends ChangeNotifier {
  List<FoodEntry> _entries = [];
  List<FoodEntry> get entries => List.unmodifiable(_entries);

  StreamSubscription<DatabaseEvent>? _dbSub;
  StreamSubscription<User?>? _authSub;

  // Referencia dinámica usando el UID actual
  DatabaseReference _refForUid(String uid) =>
      FirebaseDatabase.instance.ref('users/$uid/food_entries');

  DatabaseReference get _currentRef {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('No hay usuario autenticado.');
    return _refForUid(uid);
  }

  // ─── INICIALIZAR ──────────────────────────────────────────────────────────
  // Escucha cambios de auth y re-registra el listener de la DB cada vez
  // que el usuario cambia (login / logout / cambio de cuenta).
  Future<void> init() async {
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) async {
      // Cancelar listener anterior de la DB
      await _dbSub?.cancel();
      _dbSub = null;

      if (user == null) {
        // Sin usuario → limpiar entradas
        _entries = [];
        notifyListeners();
        return;
      }

      // Registrar nuevo listener para el UID del usuario recién autenticado
      _dbSub = _refForUid(user.uid).onValue.listen((event) {
        final data = event.snapshot.value;
        if (data != null && data is Map) {
          final map = Map<String, dynamic>.from(data);
          _entries = map.entries.map((e) {
            final val = Map<String, dynamic>.from(e.value as Map);
            return FoodEntry(
              id: e.key,
              name: val['name'] ?? '',
              category: val['category'] ?? '',
              quantity: (val['quantity'] as num).toDouble(),
              unit: val['unit'] ?? '',
              date: DateTime.parse(val['date']),
              observations: val['observations'],
              calories: (val['calories'] as num).toDouble(),
              imageUrl: val['imageUrl'],
            );
          }).toList();
          // Ordenar por fecha más reciente primero
          _entries.sort((a, b) => b.date.compareTo(a.date));
        } else {
          _entries = [];
        }
        notifyListeners();
      });
    });
  }

  @override
  void dispose() {
    _dbSub?.cancel();
    _authSub?.cancel();
    super.dispose();
  }

  // ─── CREATE ───────────────────────────────────────────────────────────────
  Future<void> addFoodEntry(FoodEntry entry) async {
    final newRef = _currentRef.push();
    await newRef.set({
      'name': entry.name,
      'category': entry.category,
      'quantity': entry.quantity,
      'unit': entry.unit,
      'date': entry.date.toIso8601String(),
      'observations': entry.observations ?? '',
      'calories': entry.calories,
      'imageUrl': entry.imageUrl ?? '',
    });
  }

  // ─── UPDATE ───────────────────────────────────────────────────────────────
  Future<void> updateFoodEntry(FoodEntry entry) async {
    await _currentRef.child(entry.id!).update({
      'name': entry.name,
      'category': entry.category,
      'quantity': entry.quantity,
      'unit': entry.unit,
      'date': entry.date.toIso8601String(),
      'observations': entry.observations ?? '',
      'calories': entry.calories,
      'imageUrl': entry.imageUrl ?? '',
    });
  }

  // ─── DELETE ───────────────────────────────────────────────────────────────
  Future<void> deleteFoodEntry(String id) async {
    await _currentRef.child(id).remove();
  }

  // ─── QUERIES ──────────────────────────────────────────────────────────────
  List<FoodEntry> searchByName(String query) {
    if (query.isEmpty) return _entries;
    return _entries
        .where((e) => e.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  List<FoodEntry> filterByCategory(String? category) {
    if (category == null || category.isEmpty) return _entries;
    return _entries.where((e) => e.category == category).toList();
  }

  // ─── ESTADÍSTICAS PARA DASHBOARD ─────────────────────────────────────────
  int get totalFoods => _entries.length;

  double get totalCalories => _entries.fold(0, (sum, e) => sum + e.calories);

  String get mostFrequentCategory {
    if (_entries.isEmpty) return '—';
    final freq = <String, int>{};
    for (final e in _entries) {
      freq[e.category] = (freq[e.category] ?? 0) + 1;
    }
    return freq.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  Map<String, int> get categoryCounts {
    final freq = <String, int>{};
    for (final cat in FoodEntry.categories) {
      freq[cat] = 0;
    }
    for (final e in _entries) {
      freq[e.category] = (freq[e.category] ?? 0) + 1;
    }
    return freq;
  }

  Map<String, double> get caloriesByCategory {
    final cal = <String, double>{};
    for (final cat in FoodEntry.categories) {
      cal[cat] = 0;
    }
    for (final e in _entries) {
      cal[e.category] = (cal[e.category] ?? 0) + e.calories;
    }
    return cal;
  }

  // Calorías de los últimos 7 días
  List<MapEntry<DateTime, double>> get caloriesLast7Days {
    final now = DateTime.now();
    final result = <MapEntry<DateTime, double>>[];
    for (int i = 6; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day - i);
      final cal = _entries
          .where((e) =>
              e.date.year == day.year &&
              e.date.month == day.month &&
              e.date.day == day.day)
          .fold<double>(0, (sum, e) => sum + e.calories);
      result.add(MapEntry(day, cal));
    }
    return result;
  }
}
