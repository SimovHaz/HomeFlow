import 'package:cloud_firestore/cloud_firestore.dart';

/// A parent (or any adult) who pays for things in the household.
class Member {
  const Member({required this.uid, required this.displayName});

  final String uid;
  final String displayName;

  Map<String, Object?> toJson() => {'displayName': displayName};

  factory Member.fromJson(String uid, Map<String, Object?> json) =>
      Member(uid: uid, displayName: json['displayName'] as String? ?? '');
}

/// Firestore: `households/{id}`.
///
/// `memberIds` is denormalised from `members` so we can query
/// `where('memberIds', arrayContains: uid)` and use it in security rules.
class Household {
  const Household({
    required this.id,
    required this.name,
    required this.currency,
    required this.members,
  });

  final String id;
  final String name;

  /// ISO 4217 code. GUESS: one currency per household (EUR by default).
  final String currency;
  final List<Member> members;

  Member? memberById(String uid) {
    for (final m in members) {
      if (m.uid == uid) return m;
    }
    return null;
  }

  Map<String, Object?> toJson() => {
        'name': name,
        'currency': currency,
        'memberIds': [for (final m in members) m.uid],
        'members': {for (final m in members) m.uid: m.toJson()},
      };

  factory Household.fromJson(String id, Map<String, Object?> json) {
    final rawMembers =
        (json['members'] as Map<String, Object?>?) ?? const <String, Object?>{};
    return Household(
      id: id,
      name: json['name'] as String? ?? '',
      currency: json['currency'] as String? ?? 'EUR',
      members: [
        for (final e in rawMembers.entries)
          Member.fromJson(e.key, (e.value as Map).cast<String, Object?>()),
      ]..sort((a, b) => a.displayName.compareTo(b.displayName)),
    );
  }

  factory Household.fromDoc(DocumentSnapshot<Map<String, Object?>> doc) =>
      Household.fromJson(doc.id, doc.data() ?? const {});
}
