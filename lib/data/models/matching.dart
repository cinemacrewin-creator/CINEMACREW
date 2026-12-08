import 'opportunity.dart';
import 'professional.dart';

/// One requirement line on an opportunity, evaluated against a profile.
class Criterion {
  const Criterion(this.label, this.met, {this.hint});
  final String label;

  /// true = meets, false = doesn't, null = profile is missing this info.
  final bool? met;

  /// What to do when [met] is null (e.g. "Add your playing age").
  final String? hint;
}

class MatchResult {
  const MatchResult(this.criteria);
  final List<Criterion> criteria;

  bool get eligible => criteria.every((c) => c.met == true);
  bool get openToAll => criteria.isEmpty;
  List<Criterion> get unmet => criteria.where((c) => c.met != true).toList();

  /// Short "why you match" line, e.g. "Actor · Female · Telugu".
  String get summary => criteria.where((c) => c.met == true).map((c) => c.label).take(3).join(' · ');
}

/// Pure matching engine — the same rules decide who gets notified, who sees
/// a posting in "For you", and who is allowed to apply.
MatchResult evaluate(Opportunity o, Professional? p, {required String Function(String craftId) craftName}) {
  final out = <Criterion>[];

  if (o.crafts.isNotEmpty) {
    out.add(Criterion(o.crafts.map(craftName).join(' / '), p == null ? false : o.crafts.contains(p.craftId)));
  }
  if (o.gender != null) {
    out.add(Criterion(
      o.gender!.label,
      p?.gender == null ? null : p!.gender == o.gender,
      hint: 'Add your gender to your profile',
    ));
  }
  if (o.ageMin != null || o.ageMax != null) {
    final lo = o.ageMin ?? 0, hi = o.ageMax ?? 99;
    final label = o.ageMin != null && o.ageMax != null
        ? 'Playing age $lo–$hi'
        : o.ageMin != null
            ? 'Playing age $lo+'
            : 'Playing age up to $hi';
    final pMin = p?.playingAgeMin, pMax = p?.playingAgeMax;
    out.add(Criterion(
      label,
      pMin == null || pMax == null ? null : pMin <= hi && pMax >= lo,
      hint: 'Add your playing age to your profile',
    ));
  }
  if (o.languages.isNotEmpty) {
    out.add(Criterion(
      o.languages.length == 1 ? 'Speaks ${o.languages.first}' : 'Speaks ${o.languages.join(' or ')}',
      p == null ? false : p.languages.any(o.languages.contains),
    ));
  }
  if (o.minExperience > 0) {
    out.add(Criterion('${o.minExperience}+ yrs experience', p == null ? false : p.experienceYears >= o.minExperience));
  }
  return MatchResult(out);
}
