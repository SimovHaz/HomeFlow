import '../../../core/firestore/json.dart';

/// What happened to the money. Labels in the UI:
/// expense = "Expense", withdrawal = "Money taken", deposit = "Money added".
enum TxType {
  /// Money spent. Leaves [Txn.accountId].
  expense,

  /// A parent takes money out of [Txn.accountId] (e.g. joint account), either
  /// into one of the household's accounts ([Txn.toAccountId], e.g. their cash
  /// wallet) or out of the tracked accounts entirely. Never an expense.
  withdrawal,

  /// Money coming in to [Txn.accountId] (salary, refund, top-up).
  deposit,

  /// Internal move from [Txn.accountId] to [Txn.toAccountId].
  transfer,

  /// Manual balance correction. [Txn.amountMinor] is signed.
  adjustment,
}

enum PaymentMethod { cash, card, bankTransfer }

enum MoneyFlow { incoming, outgoing, internal }

/// Where a transaction came from.
enum TxSource { manual, recurring, need }

/// `households/{hid}/transactions/{id}`: one immutable-ish ledger entry.
///
/// Transactions generated from recurring payments carry a snapshot of the
/// amount and details at that time, so later edits to the recurring payment
/// never rewrite history.
class Txn {
  const Txn({
    required this.id,
    required this.type,
    required this.amountMinor,
    required this.accountId,
    required this.profileId,
    required this.occurredAt,
    required this.createdByUid,
    this.toAccountId,
    this.categoryId,
    this.paymentMethod,
    this.note = '',
    this.source = TxSource.manual,
    this.recurringPaymentId,
    this.needId,
  });

  final String id;
  final TxType type;

  /// Minor units. Positive for every type except [TxType.adjustment].
  final int amountMinor;
  final String accountId;
  final String? toAccountId;

  /// The parent this transaction is attributed to.
  final String profileId;
  final String? categoryId;
  final PaymentMethod? paymentMethod;
  final String note;
  final DateTime occurredAt;
  final String createdByUid;
  final TxSource source;
  final String? recurringPaymentId;
  final String? needId;

  Txn copyWith({
    String? id,
    TxType? type,
    int? amountMinor,
    String? accountId,
    String? Function()? toAccountId,
    String? profileId,
    String? Function()? categoryId,
    PaymentMethod? Function()? paymentMethod,
    String? note,
    DateTime? occurredAt,
    String? createdByUid,
  }) => Txn(
    id: id ?? this.id,
    type: type ?? this.type,
    amountMinor: amountMinor ?? this.amountMinor,
    accountId: accountId ?? this.accountId,
    toAccountId: toAccountId != null ? toAccountId() : this.toAccountId,
    profileId: profileId ?? this.profileId,
    categoryId: categoryId != null ? categoryId() : this.categoryId,
    paymentMethod: paymentMethod != null ? paymentMethod() : this.paymentMethod,
    note: note ?? this.note,
    occurredAt: occurredAt ?? this.occurredAt,
    createdByUid: createdByUid ?? this.createdByUid,
    source: source,
    recurringPaymentId: recurringPaymentId,
    needId: needId,
  );

  /// Money direction from the household's point of view.
  MoneyFlow get flow => switch (type) {
    TxType.expense => MoneyFlow.outgoing,
    TxType.deposit => MoneyFlow.incoming,
    TxType.adjustment =>
      amountMinor >= 0 ? MoneyFlow.incoming : MoneyFlow.outgoing,
    // Taken into another tracked account: internal. Taken out of the tracked
    // accounts entirely: it leaves, but it's still not an expense.
    TxType.withdrawal =>
      toAccountId == null ? MoneyFlow.outgoing : MoneyFlow.internal,
    TxType.transfer => MoneyFlow.internal,
  };

  /// Returns a description of what's wrong, or null if valid.
  String? validate() {
    if (type != TxType.adjustment && amountMinor <= 0) {
      return 'amount must be positive';
    }
    if (type == TxType.adjustment && amountMinor == 0) {
      return 'adjustment cannot be zero';
    }
    if (type == TxType.transfer && toAccountId == null) {
      return 'transfer needs a destination account';
    }
    if (toAccountId != null && toAccountId == accountId) {
      return 'source and destination must differ';
    }
    if (toAccountId != null &&
        type != TxType.transfer &&
        type != TxType.withdrawal) {
      return 'only transfers and withdrawals have a destination';
    }
    return null;
  }

  /// How this transaction changes each account's balance.
  Map<String, int> get balanceDeltas => switch (type) {
    TxType.expense => {accountId: -amountMinor},
    TxType.deposit || TxType.adjustment => {accountId: amountMinor},
    TxType.withdrawal ||
    TxType.transfer => {accountId: -amountMinor, ?toAccountId: amountMinor},
  };

  Json toJson() => {
    'type': type.name,
    'amountMinor': amountMinor,
    'accountId': accountId,
    'toAccountId': toAccountId,
    'profileId': profileId,
    'categoryId': categoryId,
    'paymentMethod': paymentMethod?.name,
    'note': note,
    'occurredAt': writeDate(occurredAt),
    'createdByUid': createdByUid,
    'source': source.name,
    'recurringPaymentId': recurringPaymentId,
    'needId': needId,
  };

  factory Txn.fromJson(String id, Json json) {
    final method = json['paymentMethod'];
    return Txn(
      id: id,
      type: readEnum(TxType.values, json['type'], TxType.expense),
      amountMinor: readInt(json['amountMinor']),
      accountId: json['accountId'] as String? ?? '',
      toAccountId: json['toAccountId'] as String?,
      profileId: json['profileId'] as String? ?? '',
      categoryId: json['categoryId'] as String?,
      paymentMethod: method == null
          ? null
          : readEnum(PaymentMethod.values, method, PaymentMethod.card),
      note: json['note'] as String? ?? '',
      occurredAt: readDate(json['occurredAt']) ?? DateTime(1970),
      createdByUid: json['createdByUid'] as String? ?? '',
      source: readEnum(TxSource.values, json['source'], TxSource.manual),
      recurringPaymentId: json['recurringPaymentId'] as String?,
      needId: json['needId'] as String?,
    );
  }
}
