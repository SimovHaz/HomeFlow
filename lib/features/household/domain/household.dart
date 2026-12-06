import '../../../core/firestore/json.dart';

/// `households/{id}`: the shared workspace.
///
/// `memberUids` lists Firebase Auth users allowed in. It's denormalised from
/// the `members` subcollection so we can query by it and check it in rules.
class Household {
  const Household({
    required this.id,
    required this.name,
    required this.currency,
    required this.memberUids,
  });

  final String id;
  final String name;

  /// ISO 4217. One currency per household.
  final String currency;
  final List<String> memberUids;

  Json toJson() => {
    'name': name,
    'currency': currency,
    'memberUids': memberUids,
  };

  factory Household.fromJson(String id, Json json) => Household(
    id: id,
    name: json['name'] as String? ?? '',
    currency: json['currency'] as String? ?? 'EUR',
    memberUids: List<String>.from(json['memberUids'] as List? ?? const []),
  );
}

/// `households/{hid}/members/{uid}`: a signed-in device/user with access.
///
/// Members (Firebase Auth identities) are distinct from profiles (the parents
/// shown in the UI). A shared tablet is one member switching between profiles.
class Member {
  const Member({required this.uid, this.lastProfileId});

  final String uid;

  /// Profile last used on this member's device, for quick resume.
  final String? lastProfileId;

  Json toJson() => {'lastProfileId': lastProfileId};

  factory Member.fromJson(String uid, Json json) =>
      Member(uid: uid, lastProfileId: json['lastProfileId'] as String?);
}
