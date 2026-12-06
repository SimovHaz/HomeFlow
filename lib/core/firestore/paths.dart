/// Single source of truth for Firestore paths. Everything lives under a
/// household so security rules can scope access with one membership check.
abstract final class FsPaths {
  static const households = 'households';
  static const invites = 'invites';
  static String household(String hid) => '$households/$hid';
  static String members(String hid) => '${household(hid)}/members';
  static String profiles(String hid) => '${household(hid)}/profiles';

  /// Salted PIN hashes, kept apart from profiles so lists never load them.
  static String profileSecrets(String hid) =>
      '${household(hid)}/profileSecrets';
  static String accounts(String hid) => '${household(hid)}/accounts';
  static String transactions(String hid) => '${household(hid)}/transactions';
  static String categories(String hid) => '${household(hid)}/categories';
  static String recurring(String hid) => '${household(hid)}/recurringPayments';
  static String recurringVersions(String hid, String rid) =>
      '${recurring(hid)}/$rid/versions';
  static String needs(String hid) => '${household(hid)}/needs';
}
