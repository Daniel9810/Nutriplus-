// lib/models/food_entry.dart

class FoodEntry {
  String? id;
  String name;
  String category; // Desayuno, Comida, Cena, Snack, Bebida
  double quantity;
  String unit; // gr, ml, piezas, tazas, etc.
  DateTime date;
  String? observations;
  double calories;
  String? imageUrl;

  FoodEntry({
    this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.date,
    this.observations,
    required this.calories,
    this.imageUrl,
  });

  // ─── Convertir a Map para Firebase ───────────────────────────────────────
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'quantity': quantity,
      'unit': unit,
      'date': date.toIso8601String(),
      'observations': observations ?? '',
      'calories': calories,
      'imageUrl': imageUrl ?? '',
    };
  }

  // ─── Crear desde Map de Firebase ─────────────────────────────────────────
  factory FoodEntry.fromMap(String id, Map<dynamic, dynamic> map) {
    return FoodEntry(
      id: id,
      name: map['name'] ?? '',
      category: map['category'] ?? 'Snack',
      quantity: (map['quantity'] ?? 0).toDouble(),
      unit: map['unit'] ?? 'gr',
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
      observations: map['observations'] ?? '',
      calories: (map['calories'] ?? 0).toDouble(),
      imageUrl: map['imageUrl'] ?? '',
    );
  }

  // Copia con modificaciones
  FoodEntry copyWith({
    String? id,
    String? name,
    String? category,
    double? quantity,
    String? unit,
    DateTime? date,
    String? observations,
    double? calories,
    String? imageUrl,
  }) {
    return FoodEntry(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      date: date ?? this.date,
      observations: observations ?? this.observations,
      calories: calories ?? this.calories,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  // ─── Categorías disponibles ───────────────────────────────────────────────
  static const List<String> categories = [
    'Desayuno',
    'Comida',
    'Cena',
    'Snack',
    'Bebida',
  ];

  // ─── Unidades disponibles ─────────────────────────────────────────────────
  static const List<String> units = [
    'gr',
    'kg',
    'ml',
    'L',
    'piezas',
    'tazas',
    'cucharadas',
    'porciones',
  ];

  // Emoji por categoría
  static String getCategoryEmoji(String category) {
    switch (category) {
      case 'Desayuno':
        return '🌅';
      case 'Comida':
        return '🍽️';
      case 'Cena':
        return '🌙';
      case 'Snack':
        return '🍎';
      case 'Bebida':
        return '💧';
      default:
        return '🥗';
    }
  }

  // Color hex por categoría (como String)
  static String getCategoryColorHex(String category) {
    switch (category) {
      case 'Desayuno':
        return 'FFFFA726'; // Orange
      case 'Comida':
        return 'FF66BB6A'; // Green
      case 'Cena':
        return 'FF5C6BC0'; // Indigo
      case 'Snack':
        return 'FFEF5350'; // Red
      case 'Bebida':
        return 'FF26C6DA'; // Cyan
      default:
        return 'FF78909C';
    }
  }
}
