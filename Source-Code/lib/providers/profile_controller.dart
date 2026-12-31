import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum WeekendPace {
  slow('Slow & Cozy'),
  balanced('Balanced'),
  active('Active');

  const WeekendPace(this.label);
  final String label;

  static WeekendPace fromName(String name) => WeekendPace.values.firstWhere(
        (v) => v.name == name,
        orElse: () => WeekendPace.balanced,
      );
}

enum SocialVibe {
  solo('Solo recharge'),
  smallGroup('Small group'),
  either('Either works');

  const SocialVibe(this.label);
  final String label;

  static SocialVibe fromName(String name) => SocialVibe.values.firstWhere(
        (v) => v.name == name,
        orElse: () => SocialVibe.either,
      );
}

class ProfileAvatarOption {
  const ProfileAvatarOption({
    required this.id,
    required this.label,
    required this.icon,
    required this.colorIndex,
  });

  final String id;
  final String label;
  final IconData icon;
  final int colorIndex;
}

class ProfileController extends ChangeNotifier {
  ProfileController({String? initialName})
      : _name = (initialName != null && initialName.trim().isNotEmpty)
            ? initialName.trim()
            : 'Weekend Explorer';

  static const String _profileKey = 'ww_user_profile_v1';

  static const List<ProfileAvatarOption> avatarOptions = <ProfileAvatarOption>[
    ProfileAvatarOption(
      id: 'sun',
      label: 'Sunbeam',
      icon: Icons.wb_sunny_rounded,
      colorIndex: 0,
    ),
    ProfileAvatarOption(
      id: 'leaf',
      label: 'Botanical',
      icon: Icons.eco_rounded,
      colorIndex: 1,
    ),
    ProfileAvatarOption(
      id: 'coffee',
      label: 'Matcha',
      icon: Icons.local_cafe_rounded,
      colorIndex: 2,
    ),
    ProfileAvatarOption(
      id: 'palette',
      label: 'Creative',
      icon: Icons.palette_rounded,
      colorIndex: 3,
    ),
    ProfileAvatarOption(
      id: 'moon',
      label: 'Twilight',
      icon: Icons.nights_stay_rounded,
      colorIndex: 4,
    ),
    ProfileAvatarOption(
      id: 'sparkles',
      label: 'Dreamer',
      icon: Icons.auto_awesome_rounded,
      colorIndex: 5,
    ),
  ];

  static const List<String> availableInterests = <String>[
    'Coffee & Cafés',
    'Nature & Parks',
    'Baking & Food',
    'Art & Journaling',
    'Board Games',
    'Yoga & Mindfulness',
    'Indie Books',
    'Photography',
    'Cycling',
    'Live Music',
  ];

  String _name;
  String _avatarId = 'sun';
  Set<String> _interests = <String>{'Coffee & Cafés', 'Nature & Parks'};
  List<String> _hobbies = <String>['Watercolor sketching', 'Sourdough baking'];
  WeekendPace _pace = WeekendPace.balanced;
  SocialVibe _socialVibe = SocialVibe.either;
  bool _preferOutdoors = true;
  bool _morningPerson = true;

  String get name => _name;
  String get avatarId => _avatarId;
  Set<String> get interests => Set<String>.unmodifiable(_interests);
  List<String> get hobbies => List<String>.unmodifiable(_hobbies);
  WeekendPace get pace => _pace;
  SocialVibe get socialVibe => _socialVibe;
  bool get preferOutdoors => _preferOutdoors;
  bool get morningPerson => _morningPerson;

  ProfileAvatarOption get selectedAvatar => avatarOptions.firstWhere(
        (a) => a.id == _avatarId,
        orElse: () => avatarOptions.first,
      );

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_profileKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      final map = Map<String, dynamic>.from(decoded);
      final storedName = map['name'] as String?;
      if (storedName != null && storedName.trim().isNotEmpty) {
        _name = storedName.trim();
      }
      _avatarId = map['avatarId'] as String? ?? _avatarId;
      final rawInterests = map['interests'];
      if (rawInterests is List) {
        _interests = rawInterests.map((e) => e.toString()).toSet();
      }
      final rawHobbies = map['hobbies'];
      if (rawHobbies is List) {
        _hobbies = rawHobbies.map((e) => e.toString()).toList();
      }
      _pace = WeekendPace.fromName(map['pace'] as String? ?? _pace.name);
      _socialVibe =
          SocialVibe.fromName(map['socialVibe'] as String? ?? _socialVibe.name);
      _preferOutdoors = map['preferOutdoors'] as bool? ?? _preferOutdoors;
      _morningPerson = map['morningPerson'] as bool? ?? _morningPerson;
      notifyListeners();
    } catch (_) {
      // Keep in-memory defaults if storage is unavailable.
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _profileKey,
        jsonEncode(<String, dynamic>{
          'name': _name,
          'avatarId': _avatarId,
          'interests': _interests.toList(),
          'hobbies': _hobbies,
          'pace': _pace.name,
          'socialVibe': _socialVibe.name,
          'preferOutdoors': _preferOutdoors,
          'morningPerson': _morningPerson,
        }),
      );
    } catch (_) {
      // Ignore storage write errors in test environments.
    }
  }

  void updateName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    _name = trimmed;
    notifyListeners();
    _persist();
  }

  void selectAvatar(String id) {
    _avatarId = id;
    notifyListeners();
    _persist();
  }

  void toggleInterest(String interest) {
    if (_interests.contains(interest)) {
      _interests.remove(interest);
    } else {
      _interests.add(interest);
    }
    notifyListeners();
    _persist();
  }

  void addHobby(String hobby) {
    final trimmed = hobby.trim();
    if (trimmed.isEmpty) return;
    if (_hobbies.any((h) => h.toLowerCase() == trimmed.toLowerCase())) return;
    _hobbies.add(trimmed);
    notifyListeners();
    _persist();
  }

  void removeHobby(String hobby) {
    _hobbies.remove(hobby);
    notifyListeners();
    _persist();
  }

  void setPace(WeekendPace pace) {
    _pace = pace;
    notifyListeners();
    _persist();
  }

  void setSocialVibe(SocialVibe vibe) {
    _socialVibe = vibe;
    notifyListeners();
    _persist();
  }

  void setPreferOutdoors(bool value) {
    _preferOutdoors = value;
    notifyListeners();
    _persist();
  }

  void setMorningPerson(bool value) {
    _morningPerson = value;
    notifyListeners();
    _persist();
  }
}
