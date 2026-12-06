import 'dart:math';

import '../../../core/firestore/json.dart';

/// `invites/{code}` (top-level so a non-member can look it up by code).
///
/// Clients can `get` an invite by its code but never list them, so the code
/// acts as the secret. 6 characters from a 31-symbol alphabet ≈ 887M codes,
/// valid for [Invite.validity].
class Invite {
  const Invite({
    required this.code,
    required this.householdId,
    required this.householdName,
    required this.createdByUid,
    required this.expiresAt,
  });

  static const validity = Duration(hours: 48);

  /// No 0/O, 1/I/L, to read it aloud or type it easily.
  static const alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  static const codeLength = 6;

  final String code;
  final String householdId;
  final String householdName;
  final String createdByUid;
  final DateTime expiresAt;

  bool isValidAt(DateTime now) => now.isBefore(expiresAt);

  static String generateCode([Random? random]) {
    final rng = random ?? Random.secure();
    return List.generate(
      codeLength,
      (_) => alphabet[rng.nextInt(alphabet.length)],
    ).join();
  }

  /// Uppercases and strips spaces/dashes; null if it can't be a code.
  static String? normalize(String input) {
    final code = input.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');
    if (code.length != codeLength) return null;
    if (code.split('').any((c) => !alphabet.contains(c))) return null;
    return code;
  }

  Json toJson() => {
    'householdId': householdId,
    'householdName': householdName,
    'createdByUid': createdByUid,
    'expiresAt': writeDate(expiresAt),
  };

  factory Invite.fromJson(String code, Json json) => Invite(
    code: code,
    householdId: json['householdId'] as String? ?? '',
    householdName: json['householdName'] as String? ?? '',
    createdByUid: json['createdByUid'] as String? ?? '',
    expiresAt: readDate(json['expiresAt']) ?? DateTime(1970),
  );
}
