import '../../../core/firestore/json.dart';

/// `households/{hid}/categories/{id}`. Seeded with [defaultCategories] when a
/// household is created; households can add their own later.
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    this.archived = false,
    this.sortOrder = 0,
  });

  final String id;

  /// User-visible name. Seeded categories store a stable `key` instead so the
  /// UI can localise them; custom ones use `name` as typed.
  final String name;
  final String emoji;
  final int color;
  final bool archived;
  final int sortOrder;

  Json toJson() => {
    'name': name,
    'emoji': emoji,
    'color': color,
    'archived': archived,
    'sortOrder': sortOrder,
  };

  factory Category.fromJson(String id, Json json) => Category(
    id: id,
    name: json['name'] as String? ?? '',
    emoji: json['emoji'] as String? ?? '🏷️',
    color: readInt(json['color'], 0xFF9E9E9E),
    archived: json['archived'] as bool? ?? false,
    sortOrder: readInt(json['sortOrder']),
  );
}

/// Seed data. Ids are stable so recurring payments and stats can rely on them.
const defaultCategories = <Category>[
  Category(
    id: 'groceries',
    name: 'Groceries',
    emoji: '🛒',
    color: 0xFF43A047,
    sortOrder: 0,
  ),
  Category(
    id: 'housing',
    name: 'Housing',
    emoji: '🏠',
    color: 0xFF6D4C41,
    sortOrder: 1,
  ),
  Category(
    id: 'utilities',
    name: 'Utilities',
    emoji: '💡',
    color: 0xFFFFB300,
    sortOrder: 2,
  ),
  Category(
    id: 'transport',
    name: 'Transport',
    emoji: '🚗',
    color: 0xFF1E88E5,
    sortOrder: 3,
  ),
  Category(
    id: 'kids',
    name: 'Kids',
    emoji: '🧸',
    color: 0xFFEC407A,
    sortOrder: 4,
  ),
  Category(
    id: 'health',
    name: 'Health',
    emoji: '🩺',
    color: 0xFFE53935,
    sortOrder: 5,
  ),
  Category(
    id: 'eating_out',
    name: 'Eating out',
    emoji: '🍽️',
    color: 0xFFFB8C00,
    sortOrder: 6,
  ),
  Category(
    id: 'subscriptions',
    name: 'Subscriptions',
    emoji: '📺',
    color: 0xFF8E24AA,
    sortOrder: 7,
  ),
  Category(
    id: 'leisure',
    name: 'Leisure',
    emoji: '🎉',
    color: 0xFF00ACC1,
    sortOrder: 8,
  ),
  Category(
    id: 'other',
    name: 'Other',
    emoji: '🏷️',
    color: 0xFF757575,
    sortOrder: 9,
  ),
];
