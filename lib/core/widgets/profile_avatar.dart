import 'package:material_ui/material_ui.dart';

import '../../features/profiles/domain/profile.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.profile, this.radius = 20});

  final Profile profile;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: Color(profile.color),
      child: Text(profile.avatar, style: TextStyle(fontSize: radius * 0.95)),
    );
  }
}
