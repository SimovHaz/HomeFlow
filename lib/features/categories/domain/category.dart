import '../../../core/firestore/json.dart';

/// Spend categories go with expenses (and refunds), receive categories with
/// income.
enum CategoryKind { expense, income }

/// `households/{hid}/categories/{id}`. Seeded with [defaultCategories] when a
/// household is created; households can add their own later.
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    this.kind = CategoryKind.expense,
    this.archived = false,
    this.sortOrder = 0,
  });

  final String id;
  final CategoryKind kind;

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
    'kind': kind.name,
    'archived': archived,
    'sortOrder': sortOrder,
  };

  factory Category.fromJson(String id, Json json) => Category(
    id: id,
    name: json['name'] as String? ?? '',
    emoji: json['emoji'] as String? ?? '🏷️',
    color: readInt(json['color'], 0xFF9E9E9E),
    kind: readEnum(
      CategoryKind.values,
      json['kind'],
      incomeCategoryIds.contains(id)
          ? CategoryKind.income
          : CategoryKind.expense,
    ),
    archived: json['archived'] as bool? ?? false,
    sortOrder: readInt(json['sortOrder']),
  );
}

/// Ids of the seeded receive categories.
const incomeCategoryIds = {
  'salary',
  'allowances',
  'gift',
  'refund',
  'other_income',
};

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
  // Same sort order as Transport: ties are ordered by name.
  Category(
    id: 'fuel',
    name: 'Fuel',
    emoji: '⛽',
    color: 0xFF546E7A,
    sortOrder: 3,
  ),
  Category(
    id: 'vehicle',
    name: 'Vehicle',
    emoji: '🔧',
    color: 0xFF3949AB,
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
  Category(
    id: 'salary',
    name: 'Salary',
    emoji: '💼',
    color: 0xFF2E7D32,
    kind: CategoryKind.income,
    sortOrder: 100,
  ),
  Category(
    id: 'allowances',
    name: 'Allowances',
    emoji: '🏛️',
    color: 0xFF00897B,
    kind: CategoryKind.income,
    sortOrder: 101,
  ),
  Category(
    id: 'refund',
    name: 'Refund',
    emoji: '↩️',
    color: 0xFF5C6BC0,
    kind: CategoryKind.income,
    sortOrder: 102,
  ),
  Category(
    id: 'gift',
    name: 'Gift',
    emoji: '🎁',
    color: 0xFFD81B60,
    kind: CategoryKind.income,
    sortOrder: 103,
  ),
  Category(
    id: 'other_income',
    name: 'Other income',
    emoji: '➕',
    color: 0xFF757575,
    kind: CategoryKind.income,
    sortOrder: 104,
  ),
];

/// Stored categories plus any seeded one the household doesn't have yet
/// (households created before receive categories existed), sorted.
List<Category> withDefaultCategories(Iterable<Category> stored) {
  final ids = {for (final c in stored) c.id};
  return [
    ...stored,
    for (final c in defaultCategories)
      if (!ids.contains(c.id)) c,
  ]..sort((a, b) {
    final o = a.sortOrder.compareTo(b.sortOrder);
    return o != 0 ? o : a.name.compareTo(b.name);
  });
}
