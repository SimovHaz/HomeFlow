import '../../../core/firestore/json.dart';

/// What happened to the money. UI labels: Spend, Receive, Move.
///
/// Older households stored two more types, `withdrawal` ("money taken") and
/// `deposit` ("money added"). [Txn.fromJson] reads them as [transfer],
/// [expense] or [income] (see [legacyType]).
enum TxType {
  /// Money leaves the household (a purchase, a bill). Leaves [Txn.accountId].
  expense,

  /// Money comes in to [Txn.accountId]: salary, allowance, gift, refund.
  income,

  /// Money changes pocket: from [Txn.accountId] to [Txn.toAccountId].
  /// Taking cash out of the joint account into your wallet is a move.
  transfer,

  /// Manual balance correction ("Fix balance"). [Txn.amountMinor] is signed.
  adjustment,
}

/// Category id of refunds. A refund is an [TxType.income] entry with this
/// category; [Txn.refundForCategoryId] says which spending it reduces.
const refundCategoryId = 'refund';

/// Category id used for legacy "money taken" entries with no destination.
const otherCategoryId = 'other';

/// Category id used for legacy "money added" entries.
const otherIncomeCategoryId = 'other_income';

/// Maps a stored type name to the current model. Returns the type and, for
/// legacy entries without one, a category to use.
({TxType type, String? category}) legacyType(String? name, String? toAccount) =>
    switch (name) {
      'deposit' => (type: TxType.income, category: otherIncomeCategoryId),
      'withdrawal' when toAccount != null => (
        type: TxType.transfer,
        category: null,
      ),
      'withdrawal' => (type: TxType.expense, category: otherCategoryId),
      _ => (
        type:
            TxType.values.where((t) => t.name == name).firstOrNull ??
            TxType.expense,
        category: null,
      ),
    };

/// True when a stored type name is from the old five-type model.
bool isLegacyTypeName(String? name) =>
    name == 'deposit' || name == 'withdrawal';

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
    this.refundForCategoryId,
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

  /// For refunds: the spend category whose spending this reduces.
  final String? refundForCategoryId;

  bool get isRefund => type == TxType.income && categoryId == refundCategoryId;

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
    String? Function()? refundForCategoryId,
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
    refundForCategoryId: refundForCategoryId != null
        ? refundForCategoryId()
        : this.refundForCategoryId,
  );

  /// Money direction from the household's point of view.
  MoneyFlow get flow => switch (type) {
    TxType.expense => MoneyFlow.outgoing,
    TxType.income => MoneyFlow.incoming,
    TxType.adjustment =>
      amountMinor >= 0 ? MoneyFlow.incoming : MoneyFlow.outgoing,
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
    if (toAccountId != null && type != TxType.transfer) {
      return 'only moves have a destination';
    }
    return null;
  }

  /// How this transaction changes each account's balance.
  Map<String, int> get balanceDeltas => switch (type) {
    TxType.expense => {accountId: -amountMinor},
    TxType.income || TxType.adjustment => {accountId: amountMinor},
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
    'refundForCategoryId': refundForCategoryId,
  };

  factory Txn.fromJson(String id, Json json) {
    final method = json['paymentMethod'];
    final toAccount = json['toAccountId'] as String?;
    final legacy = legacyType(json['type'] as String?, toAccount);
    return Txn(
      id: id,
      type: legacy.type,
      amountMinor: readInt(json['amountMinor']),
      accountId: json['accountId'] as String? ?? '',
      toAccountId: legacy.type == TxType.transfer ? toAccount : null,
      profileId: json['profileId'] as String? ?? '',
      categoryId: json['categoryId'] as String? ?? legacy.category,
      paymentMethod: method == null
          ? null
          : readEnum(PaymentMethod.values, method, PaymentMethod.card),
      note: json['note'] as String? ?? '',
      occurredAt: readDate(json['occurredAt']) ?? DateTime(1970),
      createdByUid: json['createdByUid'] as String? ?? '',
      source: readEnum(TxSource.values, json['source'], TxSource.manual),
      recurringPaymentId: json['recurringPaymentId'] as String?,
      needId: json['needId'] as String?,
      refundForCategoryId: json['refundForCategoryId'] as String?,
    );
  }
}
