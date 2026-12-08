import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/validators.dart';
import '../../data/mock/sample_media.dart';
import '../../data/models/professional.dart';
import '../../state/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/inputs.dart';
import '../../widgets/labels.dart';
import '../../widgets/media.dart';
import '../../services/media_service.dart';

/// Create Profile (first time) and Edit Profile share this form.
class ProfileFormScreen extends StatefulWidget {
  const ProfileFormScreen({super.key, this.isEdit = false});
  final bool isEdit;

  @override
  State<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name, _headline, _about, _email, _phone;
  String _photo = '';
  String? _city;
  String? _craftId;
  double _exp = 1;
  List<String> _skills = [];
  List<String> _languages = [];
  Gender? _gender;
  bool _hasPlayingAge = false;
  RangeValues _playingAge = const RangeValues(22, 30);
  double? _height;
  bool _dirty = false;
  bool _saving = false;
  Professional? _existing;

  static const _skillSuggestions = [
    'Improvisation', 'Dubbing', 'Storyboarding', 'Screenwriting', 'DaVinci Resolve', 'Premiere Pro', 'ARRI Alexa',
    'Steadicam', 'Lighting', 'Colour grading', 'Classical dance', 'Stage acting', 'Script breakdown', 'Budgeting',
  ];

  @override
  void initState() {
    super.initState();
    final state = context.readState;
    final p = state.myProfile;
    final u = state.user;
    _existing = p;
    _name = TextEditingController(text: p?.name ?? u?.name ?? '');
    _headline = TextEditingController(text: p?.headline ?? '');
    _about = TextEditingController(text: p?.about ?? '');
    _email = TextEditingController(text: p?.email ?? u?.email ?? '');
    _phone = TextEditingController(text: p?.phone ?? u?.phone ?? '');
    _photo = p?.photo ?? '';
    _city = p?.city ?? u?.city;
    _craftId = p?.craftId ?? u?.craftId;
    _exp = (p?.experienceYears ?? 1).toDouble();
    _skills = [...?p?.skills];
    _languages = [...?p?.languages];
    _gender = p?.gender;
    if (p?.playingAgeMin != null && p?.playingAgeMax != null) {
      _hasPlayingAge = true;
      _playingAge = RangeValues(p!.playingAgeMin!.toDouble(), p.playingAgeMax!.toDouble());
    }
    _height = p?.heightCm?.toDouble();
    for (final c in [_name, _headline, _about, _email, _phone]) {
      c.addListener(_markDirty);
    }
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  @override
  void dispose() {
    for (final c in [_name, _headline, _about, _email, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final res = await pickPhotos(context, title: 'Profile photo', sampleLibrary: SampleMedia.portraitLibrary);
    if (res != null && res.isNotEmpty) {
      setState(() {
        _photo = res.first;
        _dirty = true;
      });
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final ok = _form.currentState!.validate();
    String? extra;
    if (_photo.isEmpty) extra = 'Please add a profile photo';
    if (_skills.isEmpty) extra ??= 'Add at least one skill';
    if (_languages.isEmpty) extra ??= 'Add at least one language';
    if (!ok || extra != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(extra ?? 'Please fix the highlighted fields.')));
      return;
    }
    setState(() => _saving = true);
    final state = context.readState;
    final e = _existing;
    final draft = Professional(
      id: e?.id ?? state.newProfileId(),
      name: _name.text.trim(),
      craftId: _craftId!,
      city: _city!,
      experienceYears: _exp.round(),
      headline: _headline.text.trim(),
      about: _about.text.trim(),
      skills: _skills,
      languages: _languages,
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      photo: _photo,
      portfolio: e?.portfolio ?? const [],
      joinedAt: e?.joinedAt ?? DateTime.now(),
      projects: e?.projects ?? const [],
      showreel: e?.showreel,
      // New and previously rejected profiles go (back) to the review queue.
      status: e == null || e.status == ProfileStatus.rejected ? ProfileStatus.pending : e.status,
      isFeatured: e?.isFeatured ?? false,
      isVerified: e?.isVerified ?? false,
      isUserCreated: true,
      gender: _gender,
      playingAgeMin: _hasPlayingAge ? _playingAge.start.round() : null,
      playingAgeMax: _hasPlayingAge ? _playingAge.end.round() : null,
      heightCm: _height?.round(),
    );
    final saved = await state.saveMyProfile(draft);
    if (!mounted) return;
    _dirty = false;
    Navigator.pop(context, saved);
  }

  Future<bool> _confirmDiscard() async {
    if (!_dirty) return true;
    final r = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('You have unsaved changes to your profile.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep editing')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    return r ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final title = widget.isEdit ? 'Edit Profile' : 'Create Profile';

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) {
          _dirty = false;
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: LinkText(_saving ? 'Saving…' : 'Save', onTap: _saving ? null : _save),
            ),
          ],
        ),
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Form(
            key: _form,
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(16, 8, 16, 32 + MediaQuery.paddingOf(context).bottom),
              children: [
                // ---- photo
                Center(
                  child: Pressable(
                    onTap: _pickPhoto,
                    child: Column(children: [
                      Stack(clipBehavior: Clip.none, children: [
                        Container(
                          width: 128,
                          height: 160,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _photo.isEmpty ? AppColors.border : AppColors.brand),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: _photo.isEmpty
                              ? const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  Icon(Icons.add_a_photo_outlined, color: AppColors.brandText, size: 28),
                                  SizedBox(height: 8),
                                  MonoLabel('Add photo'),
                                ])
                              : CinemaImage(_photo, cacheWidth: 128),
                        ),
                        if (_photo.isNotEmpty)
                          Positioned(
                            right: -10,
                            bottom: -10,
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.brandGradient),
                              child: const Icon(Icons.edit, size: 16, color: AppColors.shade),
                            ),
                          ),
                      ]),
                      const SizedBox(height: 12),
                      Text(_photo.isEmpty ? 'Choose a profile photo' : 'Change photo',
                          style: AppText.ui(13, weight: FontWeight.w600, color: AppColors.brandText)),
                    ]),
                  ),
                ),
                const SizedBox(height: 28),
                _Section('Identity'),
                LabeledField(label: 'Full name', controller: _name, prefixIcon: Icons.person_outline, validator: Validators.name),
                const SizedBox(height: 18),
                SelectField(
                  label: 'Craft',
                  hint: 'Select your craft',
                  value: _craftId,
                  icon: Icons.movie_filter_outlined,
                  display: (v) => state.categoryById(v).singular,
                  validator: (_) => _craftId == null ? 'Please select your craft' : null,
                  onChanged: (v) => setState(() {
                    _craftId = v;
                    _dirty = true;
                  }),
                  onPick: () => showOptionSheet(
                    context,
                    title: 'Select your craft',
                    options: state.categories.map((c) => c.id).toList(),
                    label: (id) => state.categoryById(id).name,
                    icon: (id) => state.categoryById(id).icon,
                    selected: _craftId,
                  ),
                ),
                const SizedBox(height: 18),
                SelectField(
                  label: 'City',
                  hint: 'Select your city',
                  value: _city,
                  icon: Icons.place_outlined,
                  display: (v) => v,
                  validator: (_) => _city == null ? 'Please select a city' : null,
                  onChanged: (v) => setState(() {
                    _city = v;
                    _dirty = true;
                  }),
                  onPick: () => showOptionSheet(context, title: 'Select city', options: kIndianCities, selected: _city),
                ),
                const SizedBox(height: 18),
                Row(children: [
                  Text('EXPERIENCE', style: AppText.tech(10.5)),
                  const Spacer(),
                  Text('${_exp.round()} ${_exp.round() == 1 ? 'year' : 'years'}',
                      style: AppText.tech(12, color: AppColors.brandText, weight: FontWeight.w700)),
                ]),
                Slider(
                  value: _exp,
                  min: 0,
                  max: 40,
                  divisions: 40,
                  label: '${_exp.round()} yrs',
                  onChanged: (v) => setState(() {
                    _exp = v;
                    _dirty = true;
                  }),
                ),
                const SizedBox(height: 20),
                _Section('Casting details'),
                Text('Used to match you with auditions. Optional for crew roles.',
                    style: AppText.ui(13, color: AppColors.inkMuted)),
                const SizedBox(height: 14),
                Text('GENDER', style: AppText.tech(10.5)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final g in Gender.values)
                    FilterPill(
                      label: g.label,
                      selected: _gender == g,
                      onTap: () => setState(() {
                        _gender = _gender == g ? null : g;
                        _dirty = true;
                      }),
                    ),
                ]),
                const SizedBox(height: 18),
                Row(children: [
                  Expanded(child: Text('PLAYING AGE', style: AppText.tech(10.5))),
                  if (_hasPlayingAge)
                    Text('${_playingAge.start.round()}–${_playingAge.end.round()} yrs',
                        style: AppText.tech(12, color: AppColors.brandText, weight: FontWeight.w700)),
                  Switch(
                    value: _hasPlayingAge,
                    onChanged: (v) => setState(() {
                      _hasPlayingAge = v;
                      _dirty = true;
                    }),
                  ),
                ]),
                if (_hasPlayingAge)
                  RangeSlider(
                    values: _playingAge,
                    min: 5,
                    max: 80,
                    divisions: 75,
                    labels: RangeLabels('${_playingAge.start.round()}', '${_playingAge.end.round()}'),
                    onChanged: (v) => setState(() {
                      _playingAge = v;
                      _dirty = true;
                    }),
                  ),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: Text('HEIGHT', style: AppText.tech(10.5))),
                  Text(_height == null ? 'Not set' : '${_height!.round()} cm',
                      style: AppText.tech(12, color: AppColors.brandText, weight: FontWeight.w700)),
                  Switch(
                    value: _height != null,
                    onChanged: (v) => setState(() {
                      _height = v ? 170 : null;
                      _dirty = true;
                    }),
                  ),
                ]),
                if (_height != null)
                  Slider(
                    value: _height!,
                    min: 120,
                    max: 210,
                    divisions: 90,
                    label: '${_height!.round()} cm',
                    onChanged: (v) => setState(() {
                      _height = v;
                      _dirty = true;
                    }),
                  ),
                const SizedBox(height: 20),
                _Section('Story'),
                LabeledField(
                  label: 'Short introduction',
                  controller: _headline,
                  hint: 'One line producers will see on your card',
                  maxLength: 90,
                  validator: (v) => Validators.required(v, 'A short introduction'),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: 'About',
                  controller: _about,
                  hint: 'Training, notable work, what you love to make…',
                  maxLines: 5,
                  maxLength: 600,
                  validator: (v) => (v ?? '').trim().length < 20 ? 'Write at least 20 characters' : null,
                ),
                const SizedBox(height: 10),
                ChipEditor(
                  label: 'Skills',
                  values: _skills,
                  hint: 'Add a skill',
                  suggestions: _skillSuggestions,
                  onChanged: (v) => setState(() {
                    _skills = v;
                    _dirty = true;
                  }),
                ),
                const SizedBox(height: 20),
                ChipEditor(
                  label: 'Languages',
                  values: _languages,
                  hint: 'Add a language',
                  suggestions: kLanguages,
                  onChanged: (v) => setState(() {
                    _languages = v;
                    _dirty = true;
                  }),
                ),
                const SizedBox(height: 28),
                _Section('Contact details'),
                LabeledField(
                  label: 'Email',
                  controller: _email,
                  prefixIcon: Icons.alternate_email,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                const SizedBox(height: 18),
                LabeledField(
                  label: 'Phone',
                  controller: _phone,
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: Validators.mobile,
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 28),
                if (!widget.isEdit) ...[
                  const DemoRibbon(text: 'New profiles are reviewed by an admin before they appear in the directory'),
                  const SizedBox(height: 16),
                ],
                GoldButton(label: widget.isEdit ? 'Save Changes' : 'Create Profile', loading: _saving, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(children: [
          Text(text, style: AppText.heading(18)),
          const SizedBox(width: 12),
          const Expanded(child: Divider()),
        ]),
      );
}
