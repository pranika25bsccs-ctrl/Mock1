import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/profile_controller.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_entrance.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.profileController,
    required this.authController,
  });

  final ProfileController profileController;
  final AuthController authController;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _nameController;
  final TextEditingController _hobbyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.profileController.name,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hobbyController.dispose();
    super.dispose();
  }

  Color _avatarAccent(int index, PastelPalette p) {
    switch (index % 6) {
      case 0:
        return p.butter;
      case 1:
        return p.mint;
      case 2:
        return p.peach;
      case 3:
        return p.rose;
      case 4:
        return p.lavender;
      default:
        return p.sky;
    }
  }

  Color _avatarBg(int index, PastelPalette p) {
    switch (index % 6) {
      case 0:
        return p.butterSoft;
      case 1:
        return p.mintSoft;
      case 2:
        return p.peachSoft;
      case 3:
        return p.roseSoft;
      case 4:
        return p.lavenderSoft;
      default:
        return p.skySoft;
    }
  }

  void _saveName() {
    final trimmed = _nameController.text.trim();
    if (trimmed.isEmpty) return;
    widget.profileController.updateName(trimmed);
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile name updated')),
    );
  }

  void _addHobby() {
    final text = _hobbyController.text.trim();
    if (text.isEmpty) return;
    widget.profileController.addHobby(text);
    _hobbyController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final pastel = context.pastel;
    final theme = Theme.of(context);
    final profile = widget.profileController;
    final avatar = profile.selectedAvatar;
    final avatarAccent = _avatarAccent(avatar.colorIndex, pastel);
    final avatarBg = _avatarBg(avatar.colorIndex, pastel);

    return SafeArea(
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: <Widget>[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverToBoxAdapter(
              child: AnimatedEntrance(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Your profile',
                      style: AppTheme.displayStyle(
                        fontSize: 28,
                        color: pastel.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Personalize your avatar, interests & weekend vibe.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            sliver: SliverToBoxAdapter(
              child: AnimatedEntrance(
                delay: const Duration(milliseconds: 60),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: pastel.cardShadow,
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: avatarBg,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: avatarAccent.withValues(alpha: 0.4),
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              avatar.icon,
                              color: avatarAccent,
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  profile.name,
                                  style: theme.textTheme.titleLarge,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  widget.authController.currentUser?.email ??
                                      'Signed in',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Choose profile picture',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: ProfileController.avatarOptions.map((option) {
                          final selected = option.id == profile.avatarId;
                          final accent =
                              _avatarAccent(option.colorIndex, pastel);
                          final bg = _avatarBg(option.colorIndex, pastel);
                          return GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              profile.selectAvatar(option.id);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: bg,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selected ? accent : Colors.transparent,
                                  width: 2.2,
                                ),
                              ),
                              child: Icon(option.icon, color: accent, size: 22),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TextField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Display name',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          FilledButton(
                            onPressed: _saveName,
                            child: const Text('Save'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Interests', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Pick what lights up your weekends.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          ProfileController.availableInterests.map((interest) {
                        final selected = profile.interests.contains(interest);
                        return FilterChip(
                          label: Text(interest),
                          selected: selected,
                          selectedColor: pastel.lavenderSoft,
                          checkmarkColor: pastel.lavender,
                          onSelected: (_) => profile.toggleInterest(interest),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Hobbies', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: TextField(
                            controller: _hobbyController,
                            textCapitalization: TextCapitalization.sentences,
                            onSubmitted: (_) => _addHobby(),
                            decoration: const InputDecoration(
                              hintText: 'Add a hobby (e.g. Pottery)',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        FilledButton.tonal(
                          onPressed: _addHobby,
                          child: const Text('Add'),
                        ),
                      ],
                    ),
                    if (profile.hobbies.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: profile.hobbies.map((hobby) {
                          return InputChip(
                            label: Text(hobby),
                            backgroundColor: pastel.mintSoft,
                            onDeleted: () => profile.removeHobby(hobby),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 108),
            sliver: SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Weekend preferences',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Text('Preferred pace', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    SegmentedButton<WeekendPace>(
                      showSelectedIcon: false,
                      segments: WeekendPace.values
                          .map(
                            (p) => ButtonSegment<WeekendPace>(
                              value: p,
                              label: Text(p.label),
                            ),
                          )
                          .toList(),
                      selected: <WeekendPace>{profile.pace},
                      onSelectionChanged: (s) => profile.setPace(s.first),
                    ),
                    const SizedBox(height: 16),
                    Text('Social vibe', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    SegmentedButton<SocialVibe>(
                      showSelectedIcon: false,
                      segments: SocialVibe.values
                          .map(
                            (v) => ButtonSegment<SocialVibe>(
                              value: v,
                              label: Text(v.label),
                            ),
                          )
                          .toList(),
                      selected: <SocialVibe>{profile.socialVibe},
                      onSelectionChanged: (s) => profile.setSocialVibe(s.first),
                    ),
                    const SizedBox(height: 14),
                    Material(
                      color: Colors.transparent,
                      child: Column(
                        children: <Widget>[
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Prefer outdoor activities'),
                            value: profile.preferOutdoors,
                            onChanged: profile.setPreferOutdoors,
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Morning person'),
                            value: profile.morningPerson,
                            onChanged: profile.setMorningPerson,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
