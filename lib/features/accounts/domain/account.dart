import '../../../core/firestore/json.dart';

enum AccountKind { bank, cash, savings }

/// `households/{hid}/accounts/{id}`.
///
/// `balanceMinor` is the recorded balance. It is only ever changed with
/// `FieldValue.increment` in the same batch that writes the transaction, so it
/// stays consistent offline and can be rebuilt from the ledger if needed.
class Account {
  const Account({
    required this.id,
    required this.name,
    required this.kind,
    required this.balanceMinor,
    this.ownerProfileId,
    this.archived = false,
    this.sortOrder = 0,
  });

  final String id;
  final String name;
  final AccountKind kind;

  /// null = shared by the household (joint account, cash reserve).
  final String? ownerProfileId;
  final int balanceMinor;
  final bool archived;
  final int sortOrder;

  bool get isShared => ownerProfileId == null;

  Json toJson() => {
    'name': name,
    'kind': kind.name,
    'ownerProfileId': ownerProfileId,
    'balanceMinor': balanceMinor,
    'archived': archived,
    'sortOrder': sortOrder,
  };

  factory Account.fromJson(String id, Json json) => Account(
    id: id,
    name: json['name'] as String? ?? '',
    kind: readEnum(AccountKind.values, json['kind'], AccountKind.bank),
    ownerProfileId: json['ownerProfileId'] as String?,
    balanceMinor: readInt(json['balanceMinor']),
    archived: json['archived'] as bool? ?? false,
    sortOrder: readInt(json['sortOrder']),
  );
}
