import '../../../core/firestore/json.dart';

/// `households/{hid}/profiles/{id}`: a parent.
///
/// The PIN itself is never stored. Its salted hash lives in
/// `profileSecrets/{id}` (see `PinSecret`). The PIN is a UI lock for switching
/// profiles, not an auth mechanism.
class Profile {
  const Profile({
    required this.id,
    required this.name,
    required this.avatar,
    required this.color,
    this.ownerUid,
    this.pinLength,
  });

  final String id;
  final String name;

  /// An emoji for now; could become a Storage URL.
  final String avatar;

  /// ARGB colour value.
  final int color;

  /// The Firebase Auth user who is this parent (each parent signs in on their
  /// own phone). Lets the app open on the right profile by default.
  final String? ownerUid;

  /// 4 or 6 once a PIN is set, null when the profile has no PIN.
  final int? pinLength;

  bool get hasPin => pinLength != null;

  Json toJson() => {
    'name': name,
    'avatar': avatar,
    'color': color,
    'pinLength': pinLength,
  };

  factory Profile.fromJson(String id, Json json) => Profile(
    id: id,
    name: json['name'] as String? ?? '',
    avatar: json['avatar'] as String? ?? '🙂',
    color: readInt(json['color'], 0xFF2E7D6B),
    pinLength: (json['pinLength'] as num?)?.toInt(),
  );
}
