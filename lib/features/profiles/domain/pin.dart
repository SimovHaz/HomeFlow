import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

import '../../../core/firestore/json.dart';

/// `households/{hid}/profileSecrets/{pid}`: salted PIN hash.
///
/// There is no server on the Spark plan, so the app verifies the PIN itself.
/// Household members can read this doc. With a 4–6 digit PIN anyone holding
/// the hash could brute-force it offline, so the PIN is a convenience lock
/// against casual switching on someone else's phone, not a security boundary.
/// Real access control is Firebase Auth plus security rules.
class PinSecret {
  const PinSecret({
    required this.salt,
    required this.hash,
    required this.iterations,
  });

  final String salt;
  final String hash;
  final int iterations;

  Json toJson() => {'salt': salt, 'hash': hash, 'iterations': iterations};

  factory PinSecret.fromJson(Json json) => PinSecret(
    salt: json['salt'] as String? ?? '',
    hash: json['hash'] as String? ?? '',
    iterations: readInt(json['iterations'], PinHasher.defaultIterations),
  );
}

abstract final class PinHasher {
  static const defaultIterations = 100000;

  static bool isValidFormat(String pin) =>
      RegExp(r'^(\d{4}|\d{6})$').hasMatch(pin);

  static Future<PinSecret> create(
    String pin, {
    int iterations = defaultIterations,
    Random? random,
  }) async {
    if (!isValidFormat(pin)) {
      throw ArgumentError.value(pin, 'pin', 'must be 4 or 6 digits');
    }
    final rng = random ?? Random.secure();
    final salt = base64Encode(List.generate(16, (_) => rng.nextInt(256)));
    return PinSecret(
      salt: salt,
      hash: await _derive(pin, salt, iterations),
      iterations: iterations,
    );
  }

  static Future<bool> verify(String pin, PinSecret secret) async {
    final candidate = await _derive(pin, secret.salt, secret.iterations);
    // Constant-time compare.
    if (candidate.length != secret.hash.length) return false;
    var diff = 0;
    for (var i = 0; i < candidate.length; i++) {
      diff |= candidate.codeUnitAt(i) ^ secret.hash.codeUnitAt(i);
    }
    return diff == 0;
  }

  static Future<String> _derive(String pin, String salt, int iterations) async {
    final algo = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    final key = await algo.deriveKey(
      secretKey: SecretKey(utf8.encode(pin)),
      nonce: base64Decode(salt),
    );
    return base64Encode(await key.extractBytes());
  }
}

/// Retry limit for PIN entry, tracked on the device.
/// 5 free attempts, then an exponential wait: 30 s, 1 min, 2 min, … max 1 h.
abstract final class PinLockout {
  static const freeAttempts = 5;

  static Duration waitAfter(int failedAttempts) {
    if (failedAttempts < freeAttempts) return Duration.zero;
    final seconds = 30 * pow(2, failedAttempts - freeAttempts).toInt();
    return Duration(seconds: min(seconds, 3600));
  }
}
