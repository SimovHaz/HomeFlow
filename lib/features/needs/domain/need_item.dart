import '../../../core/firestore/json.dart';

/// `households/{hid}/needs/{id}`: shared shopping checklist item.
class NeedItem {
  const NeedItem({
    required this.id,
    required this.name,
    this.quantity = 1,
    this.estimatedPriceMinor,
    this.categoryId,
    this.purchasedAt,
    this.purchasedByProfileId,
    this.transactionId,
  });

  final String id;
  final String name;
  final int quantity;
  final int? estimatedPriceMinor;
  final String? categoryId;
  final DateTime? purchasedAt;
  final String? purchasedByProfileId;

  /// Set when the purchase was recorded as an expense.
  final String? transactionId;

  bool get purchased => purchasedAt != null;

  /// Estimated total for the quantity, if a price was given.
  int? get estimatedTotalMinor =>
      estimatedPriceMinor == null ? null : estimatedPriceMinor! * quantity;

  NeedItem copyWith({
    String? name,
    int? quantity,
    int? Function()? estimatedPriceMinor,
    String? Function()? categoryId,
  }) => NeedItem(
    id: id,
    name: name ?? this.name,
    quantity: quantity ?? this.quantity,
    estimatedPriceMinor: estimatedPriceMinor != null
        ? estimatedPriceMinor()
        : this.estimatedPriceMinor,
    categoryId: categoryId != null ? categoryId() : this.categoryId,
    purchasedAt: purchasedAt,
    purchasedByProfileId: purchasedByProfileId,
    transactionId: transactionId,
  );

  Json toJson() => {
    'name': name,
    'quantity': quantity,
    'estimatedPriceMinor': estimatedPriceMinor,
    'categoryId': categoryId,
    'purchasedAt': writeDate(purchasedAt),
    'purchasedByProfileId': purchasedByProfileId,
    'transactionId': transactionId,
  };

  factory NeedItem.fromJson(String id, Json json) => NeedItem(
    id: id,
    name: json['name'] as String? ?? '',
    quantity: readInt(json['quantity'], 1),
    estimatedPriceMinor: (json['estimatedPriceMinor'] as num?)?.toInt(),
    categoryId: json['categoryId'] as String?,
    purchasedAt: readDate(json['purchasedAt']),
    purchasedByProfileId: json['purchasedByProfileId'] as String?,
    transactionId: json['transactionId'] as String?,
  );
}
