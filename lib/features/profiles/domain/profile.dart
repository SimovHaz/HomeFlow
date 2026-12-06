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

  static const avatarChoices = [
    '🧔',
    '👩',
    '👨',
    '👱‍♀️',
    '🧑',
    '👩‍🦱',
    '👨‍🦱',
    '🧕',
    '🦊',
    '🐻',
    '🐼',
    '🦁',
    '🐨',
    '🐯',
    '🌻',
    '⭐',
  ];

  static const colorChoices = [
    0xFF3D5A80,
    0xFFE07A5F,
    0xFF81B29A,
    0xFFF2CC8F,
    0xFF9C6ADE,
    0xFF4DB6AC,
    0xFFEF6F6C,
    0xFF5C6BC0,
  ];

  Profile copyWith({
    String? name,
    String? avatar,
    int? color,
    int? Function()? pinLength,
  }) => Profile(
    id: id,
    name: name ?? this.name,
    avatar: avatar ?? this.avatar,
    color: color ?? this.color,
    ownerUid: ownerUid,
    pinLength: pinLength != null ? pinLength() : this.pinLength,
  );

  Json toJson() => {
    'name': name,
    'avatar': avatar,
    'color': color,
    'pinLength': pinLength,
    'ownerUid': ownerUid,
  };

  factory Profile.fromJson(String id, Json json) => Profile(
    id: id,
    name: json['name'] as String? ?? '',
    avatar: json['avatar'] as String? ?? '🙂',
    color: readInt(json['color'], 0xFF2E7D6B),
    ownerUid: json['ownerUid'] as String?,
    pinLength: (json['pinLength'] as num?)?.toInt(),
  );
}
