import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/validators.dart';
import '../../data/mock/sample_media.dart';
import '../../data/models/opportunity.dart';
import '../../state/app_scope.dart';
import '../../state/app_state.dart';
import '../../widgets/buttons.dart';
import '../../widgets/inputs.dart';
import '../../widgets/labels.dart';
import '../../widgets/media.dart';
import '../../services/media_service.dart';
import '../../widgets/opportunity_cards.dart';

/// 3-step wizard: Role → Requirements → Details (idea 8).
class PostOpportunityScreen extends StatefulWidget {
  const PostOpportunityScreen({super.key});

  @override
  State<PostOpportunityScreen> createState() => _PostOpportunityScreenState();
}

class _PostOpportunityScreenState extends State<PostOpportunityScreen> {
  int _step = 0;
  bool _submitting = false;

  // Step 1 — role
  OpportunityType _type = OpportunityType.audition;
  final _title = TextEditingController();
  final _role = TextEditingController();
  final Set<String> _crafts = {};

  // Step 2 — requirements
  Gender? _gender;
  bool _anyAge = true;
  RangeValues _age = const RangeValues(20, 35);
  final Set<String> _languages = {};
  double _minExp = 0;

  // Step 3 — details
  late final _organiser = TextEditingController(text: '${context.readState.user?.name ?? ''} Films');
  String? _city;
  final _venue = TextEditingController();
  final _pay = TextEditingController();
  final _description = TextEditingController();
  DateTime? _eventDate;
  DateTime? _deadline;
  String _poster = SampleMedia.work('clapper');

  final _forms = [GlobalKey<FormState>(), GlobalKey<FormState>(), GlobalKey<FormState>()];

  @override
  void initState() {
    super.initState();
    _city = context.readState.user?.city;
  }

  @override
  void dispose() {
    for (final c in [_title, _role, _organiser, _venue, _pay, _description]) {
      c.dispose();
    }
    super.dispose();
  }

  Opportunity _draft() {
    final now = DateTime.now();
    return Opportunity(
      id: context.readState.newOpportunityId(),
      type: _type,
      title: _title.text.trim(),
      roleName: _type == OpportunityType.event || _role.text.trim().isEmpty ? null : _role.text.trim(),
      organiser: _organiser.text.trim(),
      postedById: context.readState.user!.id,
      poster: _poster,
      city: _city ?? '',
      venue: _venue.text.trim(),
      description: _description.text.trim(),
      eventDate: _eventDate ?? now.add(const Duration(days: 14)),
      deadline: _deadline ?? now.add(const Duration(days: 7)),
      postedAt: now,
      crafts: _crafts.toList(),
      gender: _gender,
      ageMin: _anyAge ? null : _age.start.round(),
      ageMax: _anyAge ? null : _age.end.round(),
      languages: _languages.toList(),
      minExperience: _minExp.round(),
      compensation: _pay.text.trim(),
    );
  }

  bool _validateStep() {
    final ok = _forms[_step].currentState?.validate() ?? true;
    String? err;
    if (_step == 0 && _type != OpportunityType.event && _crafts.isEmpty) err = 'Pick at least one craft you are hiring';
    if (_step == 2) {
      if (_city == null) err = 'Select a city';
      if (_eventDate == null) err ??= 'Pick the ${_type == OpportunityType.event ? 'event' : 'audition / shoot'} date';
      if (_deadline == null) err ??= 'Pick an application deadline';
      if (_eventDate != null && _deadline != null && _deadline!.isAfter(_eventDate!)) {
        err ??= 'The deadline must be before the ${_type == OpportunityType.event ? 'event' : 'shoot'} date';
      }
    }
    if (err != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    return ok && err == null;
  }

  Future<void> _next() async {
    FocusScope.of(context).unfocus();
    if (!_validateStep()) return;
    if (_step < 2) {
      setState(() => _step++);
      return;
    }
    setState(() => _submitting = true);
    final saved = await context.readState.submitOpportunity(_draft());
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.task_alt_rounded, color: AppColors.success, size: 40),
        title: const Text('Submitted for review'),
        content: Text(
          'Once an admin approves “${saved.title}”, it will be delivered directly to '
          '${context.readState.matchingMemberCount(saved)} matching members.\n\n'
          'Demo: log out, then use Admin login on the welcome screen to approve it.',
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Done'))],
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  Future<DateTime?> _pickDate(DateTime? initial, {DateTime? last}) {
    final now = DateTime.now();
    return showDatePicker(
      context: context,
      initialDate: initial ?? now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: last ?? now.add(const Duration(days: 365)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final reach = state.matchingMemberCount(_draft());
    const titles = ['Role', 'Requirements', 'Details'];

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
          title: const Text('Post a casting call'),
        ),
        body: Column(children: [
          // Step indicator
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(children: [
              for (var i = 0; i < 3; i++) ...[
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    AnimatedContainer(
                      duration: Motion.medium,
                      curve: Motion.ease,
                      height: 4,
                      decoration: BoxDecoration(
                        color: i <= _step ? AppColors.brand : AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('${i + 1}. ${titles[i]}',
                        style: AppText.ui(12, weight: i == _step ? FontWeight.w700 : FontWeight.w500,
                            color: i <= _step ? AppColors.ink : AppColors.inkFaint)),
                  ]),
                ),
                if (i < 2) const SizedBox(width: 8),
              ],
            ]),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: Motion.medium,
              switchInCurve: Motion.ease,
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(position: Tween(begin: const Offset(0.04, 0), end: Offset.zero).animate(a), child: child),
              ),
              child: KeyedSubtree(
                key: ValueKey(_step),
                child: switch (_step) {
                  0 => _roleStep(state),
                  1 => _requirementsStep(),
                  _ => _detailsStep(),
                },
              ),
            ),
          ),
        ]),
        bottomNavigationBar: Container(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.paddingOf(context).bottom),
          decoration: const BoxDecoration(color: AppColors.bg, border: Border(top: BorderSide(color: AppColors.border))),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              const Icon(Icons.send_rounded, size: 15, color: AppColors.inkBlue),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _type == OpportunityType.event && _crafts.isEmpty
                      ? 'Open to all members'
                      : 'Will be delivered to $reach matching ${reach == 1 ? 'member' : 'members'}',
                  style: AppText.ui(12.5, weight: FontWeight.w600, color: AppColors.inkBlue),
                ),
              ),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              if (_step > 0) ...[
                Expanded(child: OutlineAction(label: 'Back', onPressed: () => setState(() => _step--))),
                const SizedBox(width: 10),
              ],
              Expanded(
                flex: 2,
                child: GoldButton(
                  label: _step < 2 ? 'Next' : 'Submit for review',
                  icon: _step < 2 ? Icons.arrow_forward_rounded : Icons.send_rounded,
                  loading: _submitting,
                  onPressed: _next,
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _label(String t) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(t.toUpperCase(), style: AppText.tech(10.5)));

  Widget _roleStep(AppState state) => Form(
        key: _forms[0],
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
          _label('What are you posting?'),
          Row(children: [
            for (final t in OpportunityType.values) ...[
              Expanded(child: _TypeCard(type: t, selected: _type == t, onTap: () => setState(() => _type = t))),
              if (t != OpportunityType.values.last) const SizedBox(width: 8),
            ],
          ]),
          const SizedBox(height: 20),
          LabeledField(
            label: 'Title',
            controller: _title,
            hint: _type == OpportunityType.event ? 'e.g. Acting workshop with casting directors' : 'e.g. Lead actress for indie feature',
            maxLength: 70,
            validator: (v) => (v ?? '').trim().length < 8 ? 'Write a clear title (8+ characters)' : null,
          ),
          if (_type != OpportunityType.event) ...[
            const SizedBox(height: 8),
            LabeledField(label: 'Role / character (optional)', controller: _role, hint: 'e.g. Zara, 24 — a headstrong photographer'),
          ],
          const SizedBox(height: 20),
          _label(_type == OpportunityType.event ? 'Who is it for? (optional — leave empty for everyone)' : 'Crafts you need'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final c in state.categories)
              FilterPill(
                label: c.name,
                icon: c.icon,
                selected: _crafts.contains(c.id),
                onTap: () => setState(() => _crafts.contains(c.id) ? _crafts.remove(c.id) : _crafts.add(c.id)),
              ),
          ]),
        ]),
      );

  Widget _requirementsStep() => Form(
        key: _forms[1],
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
          const DemoRibbon(text: 'Only members who meet every requirement are notified. Leave anything open to widen your reach.'),
          const SizedBox(height: 20),
          _label('Gender'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            FilterPill(label: 'Any', selected: _gender == null, onTap: () => setState(() => _gender = null)),
            for (final g in Gender.values) FilterPill(label: g.label, selected: _gender == g, onTap: () => setState(() => _gender = g)),
          ]),
          const SizedBox(height: 24),
          Row(children: [
            Expanded(child: _label('Playing age')),
            Text(_anyAge ? 'Any age' : '${_age.start.round()}–${_age.end.round()} yrs',
                style: AppText.ui(13, weight: FontWeight.w700, color: AppColors.brandText)),
            const SizedBox(width: 8),
            Switch(value: !_anyAge, onChanged: (v) => setState(() => _anyAge = !v)),
          ]),
          AnimatedOpacity(
            duration: Motion.fast,
            opacity: _anyAge ? 0.35 : 1,
            child: RangeSlider(
              values: _age,
              min: 5,
              max: 80,
              divisions: 75,
              labels: RangeLabels('${_age.start.round()}', '${_age.end.round()}'),
              onChanged: _anyAge ? null : (v) => setState(() => _age = v),
            ),
          ),
          const SizedBox(height: 16),
          _label('Languages (any of)'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final l in kLanguages)
              FilterPill(
                label: l,
                selected: _languages.contains(l),
                onTap: () => setState(() => _languages.contains(l) ? _languages.remove(l) : _languages.add(l)),
              ),
          ]),
          const SizedBox(height: 24),
          Row(children: [
            Expanded(child: _label('Minimum experience')),
            Text(_minExp == 0 ? 'Any' : '${_minExp.round()}+ yrs', style: AppText.ui(13, weight: FontWeight.w700, color: AppColors.brandText)),
          ]),
          Slider(value: _minExp, min: 0, max: 15, divisions: 15, onChanged: (v) => setState(() => _minExp = v)),
        ]),
      );

  Widget _detailsStep() {
    Widget dateTile(String label, DateTime? value, VoidCallback onTap) => Pressable(
          onTap: onTap,
          child: Container(
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(children: [
              const Icon(Icons.calendar_today_outlined, size: 18, color: AppColors.inkMuted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(value == null ? label : Fmt.date(value),
                    style: AppText.ui(14.5, color: value == null ? AppColors.inkFaint : AppColors.ink)),
              ),
            ]),
          ),
        );

    return Form(
      key: _forms[2],
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
        _label('Poster image'),
        Pressable(
          onTap: () async {
            final r = await pickPhotos(context, title: 'Poster image', sampleLibrary: SampleMedia.portfolioLibrary);
            if (r != null && r.isNotEmpty) setState(() => _poster = r.first);
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(fit: StackFit.expand, children: [
                CinemaImage(_poster),
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.image_outlined, size: 16),
                      const SizedBox(width: 6),
                      Text('Change', style: AppText.ui(12.5, weight: FontWeight.w700)),
                    ]),
                  ),
                ),
                Positioned(left: 10, top: 10, child: TypeChip(_type, onMedia: true)),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 20),
        LabeledField(
          label: 'Production house / organiser',
          controller: _organiser,
          prefixIcon: Icons.business_outlined,
          validator: (v) => Validators.required(v, 'Organiser'),
        ),
        const SizedBox(height: 18),
        SelectField(
          label: 'City',
          hint: 'Select city',
          value: _city,
          icon: Icons.place_outlined,
          display: (v) => v,
          onChanged: (v) => setState(() => _city = v),
          onPick: () => showOptionSheet(context, title: 'City', options: kIndianCities, selected: _city),
        ),
        const SizedBox(height: 18),
        LabeledField(label: 'Venue', controller: _venue, hint: 'Studio, address or “Remote first round”', prefixIcon: Icons.meeting_room_outlined,
            validator: (v) => Validators.required(v, 'Venue')),
        const SizedBox(height: 18),
        _label(_type == OpportunityType.event ? 'Event date' : 'Audition / shoot date'),
        dateTile('Pick a date', _eventDate, () async {
          final d = await _pickDate(_eventDate);
          if (d != null) setState(() => _eventDate = DateTime(d.year, d.month, d.day, 10));
        }),
        const SizedBox(height: 18),
        _label('Apply by'),
        dateTile('Pick a deadline', _deadline, () async {
          final d = await _pickDate(_deadline, last: _eventDate);
          if (d != null) setState(() => _deadline = DateTime(d.year, d.month, d.day, 23, 59));
        }),
        const SizedBox(height: 18),
        LabeledField(label: 'Compensation', controller: _pay, hint: 'e.g. Paid · ₹5,000 / day, or Free entry', prefixIcon: Icons.payments_outlined),
        const SizedBox(height: 18),
        LabeledField(
          label: 'Description',
          controller: _description,
          hint: 'What should applicants know or prepare?',
          maxLines: 5,
          maxLength: 800,
          validator: (v) => (v ?? '').trim().length < 30 ? 'Add a few more details (30+ characters)' : null,
        ),
      ]),
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({required this.type, required this.selected, required this.onTap});
  final OpportunityType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, tint, ink) = typeStyle(type);
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Motion.medium,
        curve: Motion.ease,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? tint : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? ink : AppColors.border, width: selected ? 1.6 : 1.2),
        ),
        child: Column(children: [
          Icon(icon, color: ink),
          const SizedBox(height: 6),
          Text(type.label, style: AppText.ui(13, weight: FontWeight.w700, color: selected ? ink : AppColors.ink)),
        ]),
      ),
    );
  }
}
