import 'package:material_ui/material_ui.dart';

import '../../features/accounts/domain/account.dart';
import '../../features/recurring/domain/recurring_payment.dart';
import '../../features/transactions/domain/transaction.dart';
import '../../l10n/gen/app_localizations.dart';

/// User-facing names and icons for enums, in one place.

String txTypeLabel(AppLocalizations l10n, TxType t) => switch (t) {
  TxType.expense => l10n.txExpense,
  TxType.withdrawal => l10n.txWithdrawal,
  TxType.deposit => l10n.txDeposit,
  TxType.transfer => l10n.txTransfer,
  TxType.adjustment => l10n.txAdjustment,
};

IconData txTypeIcon(TxType t) => switch (t) {
  TxType.expense => Icons.shopping_bag_outlined,
  TxType.withdrawal => Icons.payments_outlined,
  TxType.deposit => Icons.south_west,
  TxType.transfer => Icons.swap_horiz,
  TxType.adjustment => Icons.tune,
};

String methodLabel(AppLocalizations l10n, PaymentMethod m) => switch (m) {
  PaymentMethod.cash => l10n.methodCash,
  PaymentMethod.card => l10n.methodCard,
  PaymentMethod.bankTransfer => l10n.methodBankTransfer,
};

IconData methodIcon(PaymentMethod m) => switch (m) {
  PaymentMethod.cash => Icons.payments_outlined,
  PaymentMethod.card => Icons.credit_card,
  PaymentMethod.bankTransfer => Icons.account_balance_outlined,
};

String accountKindLabel(AppLocalizations l10n, AccountKind k) => switch (k) {
  AccountKind.bank => l10n.accountKindBank,
  AccountKind.cash => l10n.accountKindCash,
  AccountKind.savings => l10n.accountKindSavings,
};

IconData accountKindIcon(AccountKind k) => switch (k) {
  AccountKind.bank => Icons.account_balance_outlined,
  AccountKind.cash => Icons.account_balance_wallet_outlined,
  AccountKind.savings => Icons.savings_outlined,
};

String frequencyLabel(AppLocalizations l10n, Frequency f) => switch (f.unit) {
  FrequencyUnit.week =>
    f.interval == 1 ? l10n.freqWeekly : l10n.freqEveryNWeeks(f.interval),
  FrequencyUnit.month =>
    f.interval == 1
        ? l10n.freqMonthly
        : f.interval == 3
        ? l10n.freqQuarterly
        : l10n.freqEveryNMonths(f.interval),
  FrequencyUnit.year => l10n.freqYearly,
};

String recurringStatusLabel(AppLocalizations l10n, RecurringStatus s) =>
    switch (s) {
      RecurringStatus.active => l10n.statusActive,
      RecurringStatus.paused => l10n.statusPaused,
      RecurringStatus.cancelled => l10n.statusCancelled,
      RecurringStatus.ended => l10n.statusEnded,
    };
