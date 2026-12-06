import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../utils/dates.dart';

/// "Today", "Yesterday", "Tomorrow", or e.g. "Mon 3 Dec".
String relativeDayLabel(BuildContext context, DateTime day) {
  final l10n = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context).toLanguageTag();
  final today = Dates.day(DateTime.now());
  final d = Dates.day(day);
  final diff = d.difference(today).inDays;
  if (diff == 0) return l10n.today;
  if (diff == -1) return l10n.yesterday;
  if (diff == 1) return l10n.tomorrow;
  if (d.year == today.year) return DateFormat.MMMEd(locale).format(d);
  return DateFormat.yMMMEd(locale).format(d);
}

String shortDate(BuildContext context, DateTime d) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  if (d.year == DateTime.now().year) return DateFormat.MMMd(locale).format(d);
  return DateFormat.yMMMd(locale).format(d);
}

String monthLabel(BuildContext context, DateTime month) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final s = DateFormat.yMMMM(locale).format(month);
  return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
